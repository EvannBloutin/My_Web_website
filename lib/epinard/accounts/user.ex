defmodule Epinard.Accounts.User do
  @moduledoc """
  The user schema.
  """
  use TypedEctoSchema
  import Ecto.Changeset
  import Ecto.SoftDelete.Schema
  alias Bcrypt

  @type role() :: :staff | :editor | :viewer

  typed_schema "users" do
    field :email, :string
    field :password, :string, virtual: true
    field :hashed_password, :string
    field :confirmed_at, :utc_datetime
    field :role, Ecto.Enum, values: [:staff, :editor, :viewer]
    field :group, Ecto.Enum, values: [:bde, :lnb, :none], default: :none
    field :name, :string
    field :bde_role, :string
    field :connections_history, :map, default: %{}
    field :avatar_url, :string
    soft_delete_schema()
    timestamps(type: :utc_datetime)
  end

  def preloads do
    []
  end

  @doc """
  Confirms the account by setting `confirmed_at`.
  """
  def confirm_changeset(user) do
    now = DateTime.utc_now(:second)
    change(user, confirmed_at: now)
  end

  @doc """
  A user changeset to administrate them.
  """
  def changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email, :password, :role, :group, :name, :bde_role, :avatar_url])
    |> validate_inclusion(:role, [:staff, :editor, :viewer])
    |> validate_inclusion(:group, [:bde, :lnb, :none])
    |> validate_required([:role, :group])
    |> validate_email(opts)
    |> validate_password(opts)
  end

  defp validate_email(changeset, opts) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must have the @ sign and no spaces")
    |> validate_length(:email, max: 160)
    |> maybe_validate_unique_email(opts)
  end

  defp validate_password(changeset, opts) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 12, max: 72)
    |> validate_format(:password, ~r/[a-z]/, message: "at least one lower case character")
    |> validate_format(:password, ~r/[A-Z]/, message: "at least one upper case character")
    |> validate_format(:password, ~r/[!?@#$%^&*_0-9]/,
      message: "at least one digit or punctuation character"
    )
    |> maybe_hash_password(opts)
  end

  @doc """
  A user changeset for changing the role.
  """
  def role_changeset(user, attrs) do
    user
    |> cast(attrs, [:role])
    |> validate_inclusion(:role, [:staff, :editor, :viewer])
    |> validate_required([:role])
  end

  @doc "A user changeset for changing the bde_role."
  def bde_role_changeset(user, attrs) do
    user
    |> cast(attrs, [:bde_role])
    |> validate_length(:bde_role, max: 100)
  end

  @doc """
  A user changeset for changing the email.

  It requires the email to change otherwise an error is added.
  """
  def email_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email])
    |> validate_email(opts)
    |> case do
      %{changes: %{email: _email}} = changeset ->
        changeset

      %{} = changeset ->
        add_error(changeset, :email, "did not change")
    end
  end

  @doc """
  A user changeset for changing the password.

  ## Options

    * `:hash_password` - Hashes the password so it can be stored securely
      in the database and ensures the password field is cleared to prevent
      leaks in the logs. If password hashing is not needed and clearing the
      password field is not desired (like when using this changeset for
      validations on a LiveView form), this option can be set to `false`.
      Defaults to `true`.
  """
  def password_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:password])
    |> validate_confirmation(:password, message: "does not match password")
    |> validate_password(opts)
  end

  defp maybe_hash_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    password = get_change(changeset, :password)

    if hash_password? && password && changeset.valid? do
      changeset
      # If using Bcrypt, then further validate it is at most 72 bytes long
      |> validate_length(:password, max: 72, count: :bytes)
      # Hashing could be done with `Ecto.Changeset.prepare_changes/2`, but that
      # would keep the database transaction open longer and hurt performance.
      |> put_change(:hashed_password, Bcrypt.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  defp maybe_validate_unique_email(changeset, opts) do
    if Keyword.get(opts, :validate_email, true) do
      changeset
      |> unsafe_validate_unique(:email, SimulImpact.Repo)
      |> unique_constraint(:email)
    else
      changeset
    end
  end

  @doc "Basic registration changeset"
  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password, :role, :group, :name, :avatar_url])
    |> validate_required([:email, :password, :role, :group])
    |> validate_inclusion(:group, [:bde, :lnb, :none])
    |> validate_format(:email, ~r/@/)
    |> validate_length(:password, min: 8)
    |> put_hashed_password()
    |> unique_constraint(:email)
    |> validate_inclusion(:role, [:staff, :editor, :viewer])
  end

  @doc "Changeset for updating user info (excluding password)"
  def update_changeset(user, attrs) do
    user
    |> cast(attrs, [
      :email,
      :role,
      :group,
      :name,
      :bde_role,
      :confirmed_at,
      :connections_history,
      :avatar_url
    ])
    |> validate_required([:email, :role, :group])
    |> validate_inclusion(:group, [:bde, :lnb, :none])
    |> validate_format(:email, ~r/@/)
    |> unique_constraint(:email)
    |> validate_inclusion(:role, [:staff, :editor, :viewer])
  end

  defp put_hashed_password(changeset) do
    if password = get_change(changeset, :password) do
      change(changeset, hashed_password: Bcrypt.hash_pwd_salt(password))
    else
      changeset
    end
  end

  @doc """
  Verifies the password.

  If there is no user or the user doesn't have a password, we call
  `Bcrypt.no_user_verify/0` to avoid timing attacks.
  """
  def valid_password?(%Epinard.Accounts.User{hashed_password: hashed_password}, password)
      when is_binary(hashed_password) and byte_size(password) > 0 do
    Bcrypt.verify_pass(password, hashed_password)
  end

  def valid_password?(_user, _password) do
    Bcrypt.no_user_verify()
    false
  end

  @doc """
  Validates the current password otherwise adds an error to the changeset.
  """
  def validate_current_password(changeset, password) do
    changeset = cast(changeset, %{current_password: password}, [:current_password])

    if valid_password?(changeset.data, password) do
      changeset
    else
      add_error(changeset, :current_password, "is not valid")
    end
  end
end

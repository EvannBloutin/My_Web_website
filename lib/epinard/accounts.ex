defmodule Epinard.Accounts do
  @moduledoc """
  The Accounts context.
  """
  import Ecto.Query, warn: false
  alias Epinard.Repo
  alias Epinard.Accounts.User
  alias Epinard.Accounts.UserToken
  alias Epinard.Scope
  alias Epinard.Policy

  @doc "Create a user with registration changeset"
  def create_user(attrs) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  ## User registration from backoffice

  @doc """
  Registers a user.

  ## Examples

      iex> register_user(scope, %{field: value})
      {:ok, %User{}}

      iex> register_user(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def register_user(%Scope{} = _scope, attrs) do
    # TODO: Check permissions are OK
    now = DateTime.utc_now(:second)

    %User{confirmed_at: now}
    |> User.changeset(attrs)
    |> Repo.insert()
    |> user_preloads()
  end

  ## User registration

  @doc """
  Registers a user.

  ## Examples

      iex> register_user(%{field: value})
      {:ok, %User{}}

      iex> register_user(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def register_user(attrs) do
    now = DateTime.utc_now(:second)

    %User{role: :editor, confirmed_at: now}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
    |> user_preloads()
  end

  ## Settings

  @doc """
  Returns an `%Ecto.Changeset{}` for changing the user email.

  ## Examples

      iex> change_user_email(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user_email(user, attrs \\ %{}) do
    User.email_changeset(user, attrs, validate_email: false)
  end

  @doc """
  Emulates that the email will change without actually changing
  it in the database.

  ## Examples

      iex> apply_user_email(user, "valid password", %{email: ...})
      {:ok, %User{}}

      iex> apply_user_email(user, "invalid password", %{email: ...})
      {:error, %Ecto.Changeset{}}

  """
  def apply_user_email(user, password, attrs) do
    user
    |> User.email_changeset(attrs)
    |> User.validate_current_password(password)
    |> Ecto.Changeset.apply_action(:update)
  end

  @doc """
  Updates a user.

  ## Examples

      iex> update_user(scope, user, %{field: new_value})
      {:ok, %User{}}

      iex> update_user(scope, user, %{field: bad_value})
      {:error, %Ecto.Changeset{}}
  """
  def update_user(%Scope{} = scope, %User{} = user, attrs) do
    if Policy.permits?(__MODULE__, :update_user, scope, user) do
      user
      |> User.update_changeset(attrs)
      |> Repo.update()
      |> user_preloads()
    else
      {:error, :unauthorized}
    end
  end

  @doc "Updates the user's BDE role."
  def update_bde_role(%User{} = user, bde_role) do
    user
    |> User.bde_role_changeset(%{bde_role: bde_role})
    |> Repo.update()
  end

  @doc """
  Updates the user role.
  """
  def update_user_role(user, role) do
    # TODO: Ensure it's permitted. Only higher roles can change lowers.
    user
    |> User.role_changeset(%{role: role})
    |> Repo.update()
  end

  @doc """
  Updates the user email using the given token.

  If the token matches, the user email is updated and the token is deleted.
  The confirmed_at date is also updated to the current time.
  """
  def update_user_email(user, token) do
    context = "change:#{user.email}"

    with {:ok, query} <- UserToken.verify_change_email_token_query(token, context),
         %UserToken{sent_to: email} <- Repo.one(query),
         {:ok, _users} <-
           user
           |> user_email_multi(email, context)
           |> Repo.transaction() do
      :ok
    else
      _error -> :error
    end
  end

  defp user_email_multi(user, email, context) do
    changeset =
      user
      |> User.email_changeset(%{email: email})
      |> User.confirm_changeset()

    Ecto.Multi.new()
    |> Ecto.Multi.update(:user, changeset)
    |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, [context]))
  end

  @doc ~S"""
  Delivers the update email instructions to the given user.

  ## Examples

      iex> deliver_user_update_email_instructions(user, current_email, &url(~p"/users/settings/confirm_email/#{&1}"))
      {:ok, %{to: ..., body: ...}}

  """
  def deliver_user_update_email_instructions(%User{} = user, current_email, update_email_url_fun)
      when is_function(update_email_url_fun, 1) do
    Gettext.put_locale(SimulImpactWeb.Gettext, Gettext.get_locale(SimulImpactWeb.Gettext))
    {_encoded_token, user_token} = UserToken.build_email_token(user, "change:#{current_email}")

    Repo.insert!(user_token)
  end

  @doc "Update a user's password"
  def update_password(%User{} = user, attrs) do
    user
    |> User.password_changeset(attrs)
    |> Repo.update()
  end

  @doc "Soft delete a user"
  def delete_user(%User{} = user) do
    Repo.soft_delete(user)
  end

  @doc """
  Deletes a user.

  ## Examples

      iex> delete_user(user)
      {:ok, %User{}}

      iex> delete_user(user)
      {:error, %Ecto.Changeset{}}

  """
  def delete_user(%Scope{} = scope, %User{} = user) do
    if Policy.permits?(__MODULE__, :delete_user, scope, user) do
      Repo.soft_delete(user)
    else
      {:error, :unauthorized}
    end
  end

  @doc "Get a user by email"
  def get_user_by_email(email) do
    Repo.get_by(User, email: email)
  end

  @doc """
  Gets a user by email and password.

  ## Examples

      iex> get_user_by_email_and_password("foo@example.com", "correct_password")
      %User{}

      iex> get_user_by_email_and_password("foo@example.com", "invalid_password")
      nil

  """
  def get_user_by_email_and_password(email, password)
      when is_binary(email) and is_binary(password) do
    user = Repo.get_by(User, email: email)
    if User.valid_password?(user, password), do: user
  end

  @doc """
  Gets a user from a magic link token.
  """
  def get_user_by_email_token(token, context) do
    with {:ok, query} <- UserToken.verify_email_token_query(token, context),
         %User{} = user <- Repo.one(query) do
      user
    else
      _error -> nil
    end
  end

  @doc "Get a user by id"
  def get_user!(id), do: Repo.get!(User, id)

  @doc "List all users"
  def list_users do
    Repo.all(User)
  end

  @doc """
  List user by group
  """
  def list_users_by_group(group) when group in [:bde, :lnb] do
    from(u in User, where: u.group == ^group)
    |> Repo.all()
  end

  @doc "Restore a soft-deleted user"
  def restore_user(%User{} = user) do
    user
    |> Ecto.Changeset.change(deleted_at: nil)
    |> Repo.update()
  end

  # Relationships to preload for users.
  defp user_preloads(users) when is_list(users) do
    Repo.preload(users, User.preloads())
  end

  defp user_preloads(%User{} = user) do
    Repo.preload(user, User.preloads())
  end

  defp user_preloads({:ok, users}) when is_list(users) do
    {:ok, Repo.preload(users, User.preloads())}
  end

  defp user_preloads({:ok, %User{} = user}) do
    {:ok, Repo.preload(user, User.preloads())}
  end

  defp user_preloads(other_results) do
    other_results
  end

  ## Session

  @doc """
  Generates a session token.
  """
  def generate_user_session_token(user) do
    {token, user_token} = UserToken.build_session_token(user)
    Repo.insert!(user_token)
    token
  end

  @doc """
  Gets the user with the given signed token.
  """
  def get_user_by_session_token(token) do
    {:ok, query} = UserToken.verify_session_token_query(token)

    query
    |> Repo.one()
    |> user_preloads()
  end

  @doc """
  Deletes the signed token with the given context.
  """
  def delete_user_session_token(token) do
    token
    |> UserToken.by_token_and_context_query("session")
    |> Repo.delete_all()

    :ok
  end

  ## Magic Link

  @doc """
  Delivers a magic link for first connection.
  """
  def deliver_magic_link(%User{} = user, _magic_link_url_fun) do
    Gettext.put_locale(EpinardWeb.Gettext, Gettext.get_locale(EpinardWeb.Gettext))
    {_email_token, token} = UserToken.build_email_token(user, "magic_link")
    Repo.insert!(token)
  end

  ## Confirmation

  @doc ~S"""
  Delivers the confirmation email instructions to the given user.

  ## Examples

      iex> deliver_user_confirmation_instructions(user, &url(~p"/users/confirm/#{&1}"))
      {:ok, %{to: ..., body: ...}}

      iex> deliver_user_confirmation_instructions(confirmed_user, &url(~p"/users/confirm/#{&1}"))
      {:error, :already_confirmed}

  """
  def deliver_user_confirmation_instructions(%User{} = user, confirmation_url_fun)
      when is_function(confirmation_url_fun, 1) do
    Gettext.put_locale(SimulImpactWeb.Gettext, Gettext.get_locale(SimulImpactWeb.Gettext))

    if user.confirmed_at do
      {:error, :already_confirmed}
    else
      {_encoded_token, user_token} = UserToken.build_email_token(user, "confirm")
      Repo.insert!(user_token)
    end
  end

  @doc """
  Internal way to confirm users created through the backoffice.
  """
  def confirm_user(%Scope{} = _scope, %User{} = user) do
    # TODO: Ensure it's authorized
    Repo.update(User.confirm_changeset(user))
  end

  @doc """
  Confirms a user by the given token.

  If the token matches, the user account is marked as confirmed
  and the token is deleted.
  """
  def confirm_user(token) do
    with {:ok, query} <- UserToken.verify_email_token_query(token, "confirm"),
         %User{} = user <- Repo.one(query),
         {:ok, %{user: user}} <-
           user
           |> confirm_user_multi()
           |> Repo.transaction() do
      {:ok, user}
    else
      _error -> :error
    end
  end

  defp confirm_user_multi(user) do
    Ecto.Multi.new()
    |> Ecto.Multi.update(:user, User.confirm_changeset(user))
    |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, ["confirm"]))
  end

  ## Reset password

  @doc ~S"""
  Delivers the first reset password email to the given user.

  ## Examples

      iex> deliver_user_first_reset_password_instructions(user, &url(~p"/users/reset_password/#{&1}"))
      {:ok, %{to: ..., body: ...}}

  """
  def deliver_user_first_reset_password_instructions(%User{} = user, reset_password_url_fun)
      when is_function(reset_password_url_fun, 1) do
    Gettext.put_locale(SimulImpactWeb.Gettext, Gettext.get_locale(SimulImpactWeb.Gettext))
    {_encoded_token, user_token} = UserToken.build_email_token(user, "reset_password")
    Repo.insert!(user_token)
  end

  @doc ~S"""
  Delivers the reset password email to the given user.

  ## Examples

      iex> deliver_user_reset_password_instructions(user, &url(~p"/users/reset_password/#{&1}"))
      {:ok, %{to: ..., body: ...}}

  """
  def deliver_user_reset_password_instructions(%User{} = user, reset_password_url_fun)
      when is_function(reset_password_url_fun, 1) do
    Gettext.put_locale(SimulImpactWeb.Gettext, Gettext.get_locale(SimulImpactWeb.Gettext))
    {_encoded_token, user_token} = UserToken.build_email_token(user, "reset_password")
    Repo.insert!(user_token)
  end

  @doc """
  Gets the user by reset password token.

  ## Examples

      iex> get_user_by_reset_password_token("validtoken")
      %User{}

      iex> get_user_by_reset_password_token("invalidtoken")
      nil

  """
  def get_user_by_reset_password_token(token) do
    with {:ok, query} <- UserToken.verify_email_token_query(token, "reset_password"),
         %User{} = user <- Repo.one(query) do
      user
    else
      _error -> nil
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for changing the user password.

  ## Examples

      iex> change_user_password(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user_password(user, attrs \\ %{}) do
    User.password_changeset(user, attrs)
  end

  @doc """
  Updates the user password.

  ## Examples

      iex> update_user_password(user, "valid password", %{password: ...})
      {:ok, %User{}}

      iex> update_user_password(user, "invalid password", %{password: ...})
      {:error, %Ecto.Changeset{}}

  """
  def update_user_password(user, password, attrs) do
    changeset =
      user
      |> User.password_changeset(attrs)
      |> User.validate_current_password(password)

    Ecto.Multi.new()
    |> Ecto.Multi.update(:user, changeset)
    |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, :all))
    |> Repo.transaction()
    |> case do
      {:ok, %{user: user}} ->
        {:ok, user}

      {:error, :user, changeset, _changes_so_far} ->
        {:error, changeset}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs, hash_password: false, validate_email: false)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change_user_registration(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user_registration(%User{} = user, attrs \\ %{}) do
    User.registration_changeset(user, attrs)
  end

  @doc """
  Resets the user password.

  ## Examples

      iex> reset_user_password(user, %{password: "new long password", password_confirmation: "new long password"})
      {:ok, %User{}}

      iex> reset_user_password(user, %{password: "valid", password_confirmation: "not the same"})
      {:error, %Ecto.Changeset{}}

  """
  def reset_user_password(user, attrs) do
    Ecto.Multi.new()
    |> Ecto.Multi.update(:user, User.password_changeset(user, attrs))
    |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, :all))
    |> Repo.transaction()
    |> case do
      {:ok, %{user: user}} -> {:ok, user}
      {:error, :user, changeset, _changes_so_far} -> {:error, changeset}
    end
  end
end

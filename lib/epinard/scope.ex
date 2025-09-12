defmodule Epinard.Scope do
  @moduledoc """
  Defines the scope the caller to be used throughout the app.

  The %Scope{} allows public interfaces to receive information
  about the caller, such as if the call is initiated from an end-user,
  and if so, which user. Additionally, such a scope can carry fields
  such as "super user" or other privileges for use as authorization, or to
  ensure specific code paths can only be access for a given scope. It is useful
  for logging as well as for scoping pubsub subscriptions and broadcasts when a
  caller subscribes to an interface or performs a particular action.

  Feel free to extend the fields on this struct to fit the needs of the
  growing application requirements.
  """

  use TypedStruct

  alias Epinard.Accounts.User

  typedstruct do
    @typedoc "A scope struct"

    field :current_user, User.t()
    field :ip_address, :inet.ip_address()
    field :locale, String.t()
  end

  @doc """
  New Scope for a given user.
  """
  def for_user(nil) do
    %__MODULE__{current_user: nil}
  end

  def for_user(%User{} = user) do
    %__MODULE__{current_user: user}
  end

  @doc """
  Adds user's IP address to the scope.
  """
  @spec add_user_ip_address(t(), :inet.ip_address()) :: t()
  def add_user_ip_address(%__MODULE__{} = scope, ip) do
    %{scope | ip_address: ip}
  end

  @doc "Get the current user ID from Scope."
  def get_current_user_id(%__MODULE__{current_user: nil}) do
    ""
  end

  def get_current_user_id(%__MODULE__{current_user: current_user}) do
    current_user.id
  end

  @doc "Adds the user's locale to the scope"
  @spec add_user_locale(t(), String.t()) :: t()
  def add_user_locale(%__MODULE__{} = scope, locale) do
    %{scope | locale: locale}
  end
end

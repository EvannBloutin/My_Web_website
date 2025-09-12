defmodule Epinard.Accounts.Policy do
  @moduledoc """
  Defines the access policy of any operation in the account context.
  """
  use Epinard.Policy

  alias Epinard.Accounts.User
  alias Epinard.Scope

  @user_actions [:update_user, :delete_user, :get_client, :list_clients]

  @impl Epinard.Policy
  def read_actions, do: @user_actions

  @impl Epinard.Policy
  ## Users with staff role can do any action on users
  def authorized?(action, %Scope{current_user: %User{role: :staff}} = _scope, %User{} = _user)
      when action in @user_actions do
    true
  end

  def authorized?(action, %Scope{current_user: %User{}} = _scope, %User{} = _user)
      when action in @user_actions do
    false
  end
end

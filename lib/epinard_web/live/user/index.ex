defmodule EpinardWeb.UserLive.Index do
  @moduledoc """
  User index LiveView
  """

  use EpinardWeb, :live_view

  alias Epinard.Accounts
  alias Epinard.Accounts.User

  require Logger

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    users = Accounts.list_users()
    form = to_form(Accounts.change_user(%User{}))

    {:ok,
     socket
     |> assign(form: form)
     |> assign(users: users)}
  end

  @impl Phoenix.LiveView
  def handle_event("send_invitation", %{"email" => email}, socket) do
    if user = Accounts.get_user_by_email(email) do
      Accounts.deliver_user_first_reset_password_instructions(
        user,
        &url(~p"/users/new_account/#{&1}")
      )
    end

    {:noreply, put_flash(socket, :info, gettext("Magic link sent"))}
  end

  @impl Phoenix.LiveView
  def handle_event("delete", %{"id" => id}, socket) do
    user = Accounts.get_user!(id)
    {:ok, _user} = Accounts.delete_user(socket.assigns.scope, user)
    {:noreply, stream_delete(socket, :users, user)}
  end

  @impl Phoenix.LiveView
  def handle_info({:user_updated, updated_user}, socket) do
    {:noreply, stream_insert(socket, :users, updated_user)}
  end

  @impl Phoenix.LiveView
  def handle_info({EpinardWeb.UserLive.FormComponent, {:saved, user}}, socket) do
    {:noreply, stream_insert(socket, :users, user)}
  end

  @impl Phoenix.LiveView
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit User")
    |> assign(:user, Accounts.get_user!(id))
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New User")
    |> assign(:user, %User{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing Users")
    |> assign(:user, nil)
  end
end

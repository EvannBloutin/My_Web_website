defmodule EpinardWeb.AdminLive.Users do
  @moduledoc """
  Live view for managing users in the admin dashboard.
  This live view allows admins to list, search, create, edit, and delete users.
  """
  use EpinardWeb, :live_view

  alias Epinard.Accounts
  alias Epinard.Accounts.User
  alias EpinardWeb.AdminLive.User.FormComponent

  @impl Phoenix.LiveView
  def mount(params, _session, socket) do
    users = list_users()
    user = get_user_param(params)
    form = to_form(Accounts.change_user(%User{}))

    {:ok,
     socket
     |> assign(:page_title, "All Users")
     |> assign(:users, users)
     |> assign(:email, "")
     |> assign(:user, user)
     |> assign(:form, form), layout: {EpinardWeb.Layouts, :admin}}
  end

  @impl Phoenix.LiveView
  def handle_event("delete", %{"id" => id}, socket) do
    user = Accounts.get_user!(id)
    {:ok, _user} = Accounts.delete_user(socket.assigns.scope, user)
    {:noreply, stream_delete(socket, :users, user)}
  end

  @impl Phoenix.LiveView
  def handle_event("search", %{"email" => email}, socket) do
    users =
      list_users()
      |> Enum.filter(fn user ->
        String.contains?(String.downcase(user.email || ""), String.downcase(email))
      end)

    {:noreply, socket |> assign(:users, users) |> assign(:email, email)}
  end

  @impl Phoenix.LiveView
  def handle_info({:user_updated, updated_user}, socket) do
    {:noreply, stream_insert(socket, :users, updated_user)}
  end

  @impl Phoenix.LiveView
  def handle_info({FormComponent, {:saved, user}}, socket) do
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

  defp apply_action(socket, :all, _params) do
    socket
    |> assign(:page_title, "Listing Users")
    |> assign(:user, nil)
  end

  defp apply_action(socket, :bde, _params) do
    socket
    |> assign(:page_title, "BDE Members")
    |> assign(:users, list_bde_users())
    |> assign(:user, nil)
  end

  defp apply_action(socket, :lnb, _params) do
    socket
    |> assign(:page_title, "LNB Members")
    |> assign(:users, list_lnb_users())
    |> assign(:user, nil)
  end

  defp get_user_param(%{"edit_id" => id}) do
    Accounts.get_user!(id)
  end

  defp get_user_param(_), do: nil

  defp list_users do
    Accounts.list_users()
  end

  defp list_bde_users do
    Accounts.list_users()
    |> Enum.filter(fn user -> user.group == :bde end)
  end

  defp list_lnb_users do
    Accounts.list_users()
    |> Enum.filter(fn user -> user.group == :lnb end)
  end
end

defmodule EpinardWeb.AdminLive.Index do
  @moduledoc """
  Live view for the admin dashboard.
  """
  use EpinardWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Admin Dashboard"), layout: {EpinardWeb.Layouts, :admin}}
  end

  @impl true
  def handle_event("navigate", %{"page" => "users"}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/admin/users/all")}
  end

  def handle_event("navigate", %{"page" => "events"}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/admin/events")}
  end

  def handle_event("navigate", %{"page" => "partnerships"}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/admin/partnerships")}
  end

  def handle_event("navigate", %{"page" => "finance"}, socket) do
    {:noreply,
     socket
     |> put_flash(:info, "La section Finances sera bientôt disponible !")
     |> push_navigate(to: ~p"/admin/dashboard")}
  end

  def handle_event("navigate", %{"page" => _page}, socket) do
    {:noreply,
     socket
     |> put_flash(:info, "Cette section est en cours de développement.")
     |> push_navigate(to: ~p"/admin/dashboard")}
  end
end

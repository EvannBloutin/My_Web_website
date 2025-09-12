defmodule EpinardWeb.HomeLive.Home do
  @moduledoc """
  Live view for the home page of the Epinard web application.
  This live view renders the home page with a navigation component.
  """

  use EpinardWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, title: "Home")}
  end

  @impl true
  def handle_event("navigate", %{"page" => "team"}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/home/team")}
  end

  def handle_event("navigate", %{"page" => "calendar"}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/home/calendar")}
  end

  def handle_event("navigate", %{"page" => "partners"}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/home/partnerships")}
  end

  def handle_event("navigate", %{"page" => "ranking"}, socket) do
    {:noreply,
     socket
     |> put_flash(:info, "Le classement des maisons sera bientôt disponible !")
     |> push_navigate(to: ~p"/home")}
  end

  def handle_event("navigate", %{"page" => _page}, socket) do
    {:noreply, socket}
  end
end

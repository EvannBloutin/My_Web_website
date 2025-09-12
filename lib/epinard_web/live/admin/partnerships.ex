defmodule EpinardWeb.AdminLive.Partnerships do
  @moduledoc """
  Live view for managing partnerships in the admin dashboard.
  This live view allows admins to list, create, edit, and delete partnerships.
  """
  use EpinardWeb, :live_view

  alias Epinard.Partnerships.Partnership

  @impl true
  def mount(_params, _session, socket) do
    partnerships = list_partnerships()

    {:ok,
     socket
     |> assign(:page_title, "Partenaires")
     |> assign(:partnerships, partnerships)
     |> assign(:partnership, nil), layout: {EpinardWeb.Layouts, :admin}}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  @impl true
  def handle_info({:partnership_updated, _partnership}, socket) do
    partnerships = list_partnerships()

    {:noreply,
     socket
     |> assign(:partnerships, partnerships)
     |> push_patch(to: ~p"/admin/partnerships")}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    partnership = Epinard.Partnerships.get_partnership!(id)
    {:ok, _} = Epinard.Partnerships.delete_partnership(partnership)
    {:noreply, assign(socket, :partnerships, list_partnerships())}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Modifier le partenaire")
    |> assign(:partnership, Epinard.Partnerships.get_partnership!(id))
    |> assign(:partnerships, list_partnerships())
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "Créer un partenaire")
    |> assign(:partnership, %Partnership{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Partenaires")
    |> assign(:partnership, nil)
  end

  defp list_partnerships do
    Epinard.Partnerships.list_partnerships()
  end
end

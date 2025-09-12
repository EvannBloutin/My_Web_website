defmodule EpinardWeb.HomeLive.Partnerships do
  @moduledoc "Live view for displaying partnerships to users."
  use EpinardWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    partnerships = Epinard.Partnerships.list_partnerships()

    {:ok,
     socket
     |> assign(:page_title, "Nos Partenaires")
     |> assign(:partnerships, partnerships)
     |> assign(:expanded_partnership, nil)
     |> assign(:search_type, "")}
  end

  @impl true
  def handle_event("toggle_partnership", %{"id" => id}, socket) do
    partnership_id = String.to_integer(id)

    expanded_partnership =
      if socket.assigns.expanded_partnership == partnership_id do
        nil
      else
        partnership_id
      end

    {:noreply, assign(socket, :expanded_partnership, expanded_partnership)}
  end

  @impl true
  def handle_event("autocomplete_type_search", %{"term" => term}, socket) do
    suggestions = Epinard.Partnerships.search_partnership_types(term)
    {:noreply, push_event(socket, "type_search_suggestions", %{suggestions: suggestions})}
  end

  @impl true
  def handle_event("search_partnerships", %{"type" => type}, socket) do
    partnerships = Epinard.Partnerships.list_partnerships_by_type(type)

    {:noreply,
     socket
     |> assign(:partnerships, partnerships)
     |> assign(:search_type, type)
     |> assign(:expanded_partnership, nil)}
  end

  @impl true
  def handle_event("clear_search", _params, socket) do
    partnerships = Epinard.Partnerships.list_partnerships()

    {:noreply,
     socket
     |> assign(:partnerships, partnerships)
     |> assign(:search_type, "")
     |> assign(:expanded_partnership, nil)
     |> push_event("update_search_input", %{value: ""})}
  end
end

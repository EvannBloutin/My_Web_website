defmodule EpinardWeb.HomeLive.Event do
  @moduledoc """
  Client-facing LiveView for showing a single event in a modern, stylish way.
  """
  use EpinardWeb, :live_view

  alias Epinard.Events

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    event = Events.get_event!(id)
    organizers = Events.list_organizers(event)
    participants = Events.list_participants(event)
    images = event.images || []

    {:ok,
     socket
     |> assign(:event, event)
     |> assign(:organizers, organizers)
     |> assign(:participants, participants)
     |> assign(:images, images)
     |> assign(:page_title, event.name)}
  end
end

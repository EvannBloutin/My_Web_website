defmodule EpinardWeb.AdminLive.Calendar do
  @moduledoc """
  Live view for the admin calendar page of the Epinard web application.
  This live view renders a calendar with events in the admin interface.
  """
  use EpinardWeb, :live_view

  require Logger
  alias Epinard.Events

  @impl true
  def mount(_params, _session, socket) do
    events = Events.list_events()

    filtered_events =
      events
      |> Enum.map(&add_event_color/1)
      |> Enum.sort_by(& &1.starts_at)

    current_date = Date.utc_today()

    {:ok,
     socket
     |> assign(:events, events)
     |> assign(:filtered_events, filtered_events)
     |> assign(:title, "Calendrier Admin")
     |> assign(:search_query, "")
     |> assign(:current_date, current_date)
     |> assign(:view, "month"), layout: {EpinardWeb.Layouts, :admin}}
  end

  defp add_event_color(event) do
    color =
      if event.color && event.color != "" do
        event.color
      else
        "#6B7280"
      end

    Map.put(event, :color, color)
  end

  @impl true
  def handle_info({:calendar_event, :toggle_view, %{view: view}}, socket) do
    {:noreply, assign(socket, :view, view)}
  end

  def handle_info({:calendar_event, :prev_period, %{date: date}}, socket) do
    {:noreply, assign(socket, :current_date, date)}
  end

  def handle_info({:calendar_event, :next_period, %{date: date}}, socket) do
    {:noreply, assign(socket, :current_date, date)}
  end

  def handle_info({:calendar_event, :search_events, %{query: _query}}, socket) do
    {:noreply, socket}
  end
end

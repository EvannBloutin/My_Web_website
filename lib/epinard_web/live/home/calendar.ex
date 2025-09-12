defmodule EpinardWeb.HomeLive.Calendar do
  use EpinardWeb, :live_view

  def mount(_params, _session, socket) do
    events =
      Epinard.Events.list_events()
      |> Enum.filter(&(!&1.hide))

    current_date = Date.utc_today()

    {:ok,
     socket
     |> assign(:title, "Calendrier")
     |> assign(:events, events)
     |> assign(:view, "month")
     |> assign(:current_date, current_date)
     |> assign(:search_query, "")
     |> assign(
       :filtered_events,
       events
       |> Enum.map(&add_event_color/1)
       |> Enum.sort_by(& &1.starts_at)
     )}
  end

  def handle_info({:calendar_event, :toggle_view, %{view: view}}, socket) do
    {:noreply, assign(socket, :view, view)}
  end

  def handle_info({:calendar_event, :prev_period, %{date: date}}, socket) do
    {:noreply, assign(socket, :current_date, date)}
  end

  def handle_info({:calendar_event, :next_period, %{date: date}}, socket) do
    {:noreply, assign(socket, :current_date, date)}
  end

  def handle_info({:calendar_event, :search_events, %{query: query}}, socket) do
    filtered_events =
      if query == "" do
        socket.assigns.events
      else
        Enum.filter(socket.assigns.events, fn event ->
          String.contains?(String.downcase(event.name), String.downcase(query))
        end)
      end
      |> Enum.map(&add_event_color/1)
      |> Enum.sort_by(& &1.starts_at)

    {:noreply,
     socket
     |> assign(:search_query, query)
     |> assign(:filtered_events, filtered_events)}
  end

  def handle_event("goto_event", %{"event-id" => event_id}, socket) do
    event = Enum.find(socket.assigns.events, &(&1.id == String.to_integer(event_id)))

    if event do
      event_date = DateTime.to_date(event.starts_at)
      {:noreply, assign(socket, :current_date, event_date)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("search_events", %{"search_query" => query}, socket) do
    filtered_events =
      if query == "" do
        socket.assigns.events
      else
        Enum.filter(socket.assigns.events, fn event ->
          String.contains?(String.downcase(event.name), String.downcase(query))
        end)
      end
      |> Enum.map(&add_event_color/1)
      |> Enum.sort_by(& &1.starts_at)

    {:noreply,
     socket
     |> assign(:search_query, query)
     |> assign(:filtered_events, filtered_events)}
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
end

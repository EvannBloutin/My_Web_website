defmodule EpinardWeb.CalendarComponent do
  @moduledoc """
  A LiveComponent that renders a calendar with month and week views.
  It supports event searching, navigation between periods, and dynamic event positioning.
  """
  use EpinardWeb, :live_component

  def update(assigns, socket) do
    events = Map.get(assigns, :events, [])
    filtered_events = Map.get(assigns, :filtered_events, events)
    current_date = Map.get(assigns, :current_date, Date.utc_today())
    view = Map.get(assigns, :view, "month")
    search_query = Map.get(assigns, :search_query, "")
    calendar_height = Map.get(assigns, :calendar_height, 900)
    month_cell_height = Map.get(assigns, :month_cell_height, 100)
    hour_interval = Map.get(assigns, :hour_interval, 1)
    cell_height = round(calendar_height / 18)

    {:ok,
     socket
     |> assign(assigns)
     |> assign(:events, events)
     |> assign(:filtered_events, filtered_events)
     |> assign(:view, view)
     |> assign(:current_date, current_date)
     |> assign(:search_query, search_query)
     |> assign(:calendar_height, calendar_height)
     |> assign(:cell_height, cell_height)
     |> assign(:month_cell_height, month_cell_height)
     |> assign(:hour_interval, hour_interval)
     |> prepare_calendar_data()}
  end

  def handle_event("toggle_view", %{"view" => view}, socket) do
    send(self(), {:calendar_event, :toggle_view, %{view: view}})
    {:noreply, socket |> assign(:view, view) |> prepare_calendar_data()}
  end

  def handle_event("prev_period", _params, socket) do
    new_date =
      case socket.assigns.view do
        "month" -> Date.add(socket.assigns.current_date, -30)
        "week" -> Date.add(socket.assigns.current_date, -7)
      end

    send(self(), {:calendar_event, :prev_period, %{date: new_date}})
    {:noreply, socket |> assign(:current_date, new_date) |> prepare_calendar_data()}
  end

  def handle_event("next_period", _params, socket) do
    new_date =
      case socket.assigns.view do
        "month" -> Date.add(socket.assigns.current_date, 30)
        "week" -> Date.add(socket.assigns.current_date, 7)
      end

    send(self(), {:calendar_event, :next_period, %{date: new_date}})
    {:noreply, socket |> assign(:current_date, new_date) |> prepare_calendar_data()}
  end

  def handle_event("search_events", %{"search_query" => query}, socket) do
    send(self(), {:calendar_event, :search_events, %{query: query}})

    socket =
      socket
      |> assign(:search_query, query)
      |> filter_events()

    socket =
      case socket.assigns.view do
        "month" -> prepare_month_data(socket)
        "week" -> prepare_week_data(socket)
      end

    {:noreply, socket}
  end

  defp prepare_calendar_data(socket) do
    socket =
      case socket.assigns.view do
        "month" -> prepare_month_data(socket)
        "week" -> prepare_week_data(socket)
      end

    filter_events(socket)
  end

  defp prepare_month_data(socket) do
    current_date = socket.assigns.current_date
    start_of_month = Date.beginning_of_month(current_date)
    end_of_month = Date.end_of_month(current_date)
    start_date = Date.add(start_of_month, -(Date.day_of_week(start_of_month) - 1))
    end_date = Date.add(end_of_month, 7 - Date.day_of_week(end_of_month))

    events_to_use = Map.get(socket.assigns, :filtered_events, socket.assigns.events)

    month_days =
      for date <- Date.range(start_date, end_date) do
        events_for_date = get_events_for_date(events_to_use, date)

        %{
          day: date.day,
          date: date,
          current_month: date.month == current_date.month,
          events: events_for_date
        }
      end

    current_period = Calendar.strftime(current_date, "%B %Y")

    socket
    |> assign(:month_days, month_days)
    |> assign(:current_period, current_period)
  end

  defp prepare_week_data(socket) do
    current_date = socket.assigns.current_date
    start_of_week = Date.add(current_date, -(Date.day_of_week(current_date) - 1))
    end_of_week = Date.add(start_of_week, 6)
    events_to_use = Map.get(socket.assigns, :filtered_events, socket.assigns.events)
    cell_height = socket.assigns.cell_height

    week_days =
      for date <- Date.range(start_of_week, end_of_week) do
        events_for_date = get_events_for_date(events_to_use, date)

        events_with_cell_height =
          Enum.map(events_for_date, &Map.put(&1, :cell_height, cell_height))

        events_with_position = position_events_absolutely(events_with_cell_height)

        %{
          name: Calendar.strftime(date, "%a"),
          date: Calendar.strftime(date, "%d/%m"),
          full_date: date,
          events: events_with_position
        }
      end

    hours = for hour <- 6..23, do: "#{String.pad_leading(to_string(hour), 2, "0")}:00"
    hours = hours ++ ["00:00"]

    current_period =
      "#{Calendar.strftime(start_of_week, "%d/%m")} - #{Calendar.strftime(end_of_week, "%d/%m/%Y")}"

    socket
    |> assign(:week_days, week_days)
    |> assign(:hours, hours)
    |> assign(:current_period, current_period)
  end

  defp get_events_for_date(events, date) do
    events
    |> Enum.filter(fn event ->
      start_date = DateTime.to_date(event.starts_at)
      end_date = DateTime.to_date(event.ends_at)
      Date.compare(date, start_date) != :lt and Date.compare(date, end_date) != :gt
    end)
    |> Enum.map(fn event ->
      start_date = DateTime.to_date(event.starts_at)
      end_date = DateTime.to_date(event.ends_at)

      {day_start_time, day_end_time} =
        cond do
          Date.compare(date, start_date) == :eq and Date.compare(date, end_date) == :eq ->
            {event.starts_at, event.ends_at}

          Date.compare(date, start_date) == :eq ->
            end_of_day =
              DateTime.new!(date, ~T[00:00:00], event.starts_at.time_zone)
              |> DateTime.add(1, :day)

            {event.starts_at, end_of_day}

          Date.compare(date, end_date) == :eq ->
            start_of_day = DateTime.new!(date, ~T[06:00:00], event.ends_at.time_zone)
            {start_of_day, event.ends_at}

          true ->
            start_of_day = DateTime.new!(date, ~T[06:00:00], event.starts_at.time_zone)

            end_of_day =
              DateTime.new!(date, ~T[00:00:00], event.starts_at.time_zone)
              |> DateTime.add(1, :day)

            {start_of_day, end_of_day}
        end

      event
      |> add_event_color()
      |> Map.merge(%{
        starts_at: day_start_time,
        ends_at: day_end_time
      })
    end)
  end

  defp position_events_absolutely(events) do
    events
    |> Enum.map(fn event ->
      start_hour = event.starts_at.hour
      start_minute = event.starts_at.minute
      end_hour = event.ends_at.hour
      end_minute = event.ends_at.minute

      cell_height = Map.get(event, :cell_height, 50)
      start_position = (start_hour - 6) * cell_height + round(start_minute * cell_height / 60.0)

      total_height =
        cond do
          end_hour == 0 and end_minute == 0 ->
            (24 - start_hour) * cell_height - round(start_minute * cell_height / 60.0)

          end_hour > start_hour ->
            (end_hour - start_hour) * cell_height + round(end_minute * cell_height / 60.0) -
              round(start_minute * cell_height / 60.0)

          true ->
            cell_height
        end

      event
      |> add_event_color()
      |> Map.merge(%{
        top: start_position,
        height: total_height
      })
    end)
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

  defp filter_events(socket) do
    query = String.downcase(socket.assigns.search_query)

    filtered_events =
      if query == "" do
        socket.assigns.events
      else
        Enum.filter(socket.assigns.events, fn event ->
          String.contains?(String.downcase(event.name), query)
        end)
      end
      |> Enum.map(&add_event_color/1)
      |> Enum.sort_by(& &1.starts_at)

    assign(socket, :filtered_events, filtered_events)
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign_new(:container_class, fn -> "bg-white rounded-lg shadow p-6" end)
      |> assign_new(:show_search, fn -> false end)

    ~H"""
    <div class={@container_class}>
      <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-bold">Calendrier</h1>

        <div class="flex gap-4">
          <div class="form-control">
            <label class="label cursor-pointer gap-2">
              <span class="label-text">Mois</span>
              <input
                type="radio"
                name={"view-toggle-#{@id}"}
                class="radio radio-primary"
                checked={@view == "month"}
                phx-click="toggle_view"
                phx-value-view="month"
                phx-target={@myself}
              />
            </label>
          </div>
          <div class="form-control">
            <label class="label cursor-pointer gap-2">
              <span class="label-text">Semaine</span>
              <input
                type="radio"
                name={"view-toggle-#{@id}"}
                class="radio radio-primary"
                checked={@view == "week"}
                phx-click="toggle_view"
                phx-value-view="week"
                phx-target={@myself}
              />
            </label>
          </div>
        </div>
      </div>

      <div class="flex justify-between items-center mb-4">
        <button class="btn btn-outline" phx-click="prev_period" phx-target={@myself}>←</button>
        <h2 class="text-xl font-semibold">{@current_period}</h2>
        <button class="btn btn-outline" phx-click="next_period" phx-target={@myself}>→</button>
      </div>

      <%= if @show_search do %>
        <div class="mb-4">
          <form phx-change="search_events" phx-target={@myself}>
            <input
              type="text"
              name="search_query"
              placeholder="Rechercher un événement..."
              class="mt-2 block w-full rounded-lg border border-gray-300 py-[7px] px-[11px] text-zinc-900 focus:border-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500/20 sm:text-sm sm:leading-6"
              value={@search_query}
            />
          </form>
        </div>
      <% end %>

      <%= if @view == "month" do %>
        <div class="grid grid-cols-7 gap-1">
          <%= for day <- ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"] do %>
            <div class="p-2 text-center font-semibold bg-gray-100">{day}</div>
          <% end %>

          <%= for day_info <- @month_days do %>
            <div
              class={"p-2 border #{if day_info.current_month, do: "bg-white", else: "bg-gray-50"}"}
              style={"min-height: #{@month_cell_height}px;"}
            >
              <div class="font-semibold text-sm mb-1">{day_info.day}</div>
              <%= for event <- day_info.events do %>
                <div
                  class="text-xs p-1 mb-1 rounded text-white truncate"
                  style={"background-color: #{event.color}"}
                >
                  {event.name}
                </div>
              <% end %>
            </div>
          <% end %>
        </div>
      <% end %>

      <%= if @view == "week" do %>
        <div class="relative">
          <div class="grid grid-cols-8 gap-1 mb-2">
            <div class="p-2"></div>
            <%= for day_info <- @week_days do %>
              <div class="p-2 text-center font-semibold bg-gray-100 rounded">
                <div>{day_info.name}</div>
                <div class="text-sm">{day_info.date}</div>
              </div>
            <% end %>
          </div>

          <div class="grid grid-cols-8 gap-1 relative" style={"height: #{@calendar_height}px;"}>
            <div class="relative">
              <%= for {hour, index} <- Enum.with_index(@hours) do %>
                <% hour_num =
                  if hour == "00:00", do: 0, else: String.to_integer(String.slice(hour, 0, 2))

                should_display =
                  case @hour_interval do
                    1 -> true
                    2 -> rem(hour_num, 2) == 0 or hour == "00:00"
                    _ -> true
                  end %>
                <%= if should_display do %>
                  <div
                    class="absolute pr-2 text-right text-sm font-semibold text-gray-600"
                    style={"top: #{index * @cell_height - (@cell_height / 2.5)}px; height: #{@cell_height}px; line-height: #{@cell_height}px; width: 100%;"}
                  >
                    {hour}
                  </div>
                <% end %>
              <% end %>
            </div>

            <%= for {day_info, day_index} <- Enum.with_index(@week_days) do %>
              <div class="relative border-l border-gray-200">
                <%= for {_hour, hour_index} <- Enum.with_index(@hours) do %>
                  <div
                    class="absolute w-full border-t border-gray-100"
                    style={"top: #{hour_index * @cell_height}px; height: #{@cell_height}px;"}
                  >
                  </div>
                <% end %>

                <%= for event <- day_info.events do %>
                  <div
                    class="absolute left-1 right-1 text-xs p-1 rounded text-white overflow-hidden w-full h-full flex flex-col justify-start items-start"
                    style={"background-color: #{event.color}; top: #{event.top}px; height: #{event.height}px; z-index: 10;"}
                  >
                    <span class="w-full whitespace-normal break-words text-left">{event.name}</span>
                    <span class="text-[10px] opacity-80 truncate w-full mt-auto">
                      {Calendar.strftime(event.starts_at, "%H:%M")}
                    </span>
                  </div>
                <% end %>
              </div>
            <% end %>
          </div>
        </div>
      <% end %>
    </div>
    """
  end
end

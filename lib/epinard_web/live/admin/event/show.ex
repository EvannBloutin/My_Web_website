defmodule EpinardWeb.AdminLive.Event.Show do
  @moduledoc """
  LiveView for showing event details in the admin panel.
  """
  use EpinardWeb, :live_view

  alias Epinard.Events

  @impl true
  def mount(params, _session, socket) do
    event = get_event_param(params)

    {:ok,
     socket
     |> assign(:page_title, "Détails de l'événement")
     |> assign(:event, event), layout: {EpinardWeb.Layouts, :admin}}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Modifier l'événement")
    |> assign(:event, Events.get_event!(id))
  end

  defp apply_action(socket, :show, %{"id" => id}) do
    socket
    |> assign(:page_title, "Détails de l'événement")
    |> assign(:event, Events.get_event!(id))
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    event = Events.get_event!(id)
    {:ok, _} = Events.delete_event(event)

    {:noreply,
     socket
     |> put_flash(:info, "Événement supprimé")
     |> push_navigate(to: "/admin/events")}
  end

  @impl true
  def handle_event("toggle_hide", %{"id" => id}, socket) do
    event = Events.get_event!(id)
    new_hide = !event.hide
    {:ok, updated_event} = Events.update_event(event, %{hide: new_hide})

    {:noreply,
     socket
     |> assign(:event, updated_event)
     |> put_flash(:info, if(new_hide, do: "Événement caché", else: "Événement rendu public"))}
  end

  defp get_event_param(%{"id" => id}) do
    Events.get_event!(id)
  end

  defp get_event_param(_), do: nil
end

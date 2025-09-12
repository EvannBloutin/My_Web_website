defmodule EpinardWeb.AdminLive.Events do
  @moduledoc """
  Live view for managing events in the admin dashboard.
  This live view allows admins to list, create, edit, and delete events.
  """
  use EpinardWeb, :live_view

  require Logger
  alias Epinard.Events
  alias Epinard.Events.Event
  alias Epinard.Events.Notifier
  alias Epinard.Accounts

  @impl true
  def mount(_params, _session, socket) do
    events = list_events()
    bde_members = Accounts.list_users_by_group(:bde)
    lnb_members = Accounts.list_users_by_group(:lnb)
    all_members = bde_members ++ lnb_members

    {:ok,
     socket
     |> assign(:page_title, "Tous les événements")
     |> assign(:events, events)
     |> assign(:event, nil)
     |> assign(:all_members, all_members)
     |> assign(:show_notifier_modal, false)
     |> assign(:selected_event, nil), layout: {EpinardWeb.Layouts, :admin}}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  @impl true
  def handle_info({:event_updated, _event}, socket) do
    events = list_events()

    {:noreply,
     socket
     |> assign(:events, events)
     |> push_patch(to: "/admin/events")}
  end

  @impl true
  def handle_event("remove_image", %{"img" => img}, socket) do
    event = socket.assigns.event

    images =
      event.images
      |> List.delete(img)

    img_file = String.replace_prefix(img, "/uploads/", "")
    file_path = Path.join(["priv/static/uploads", img_file])
    if File.exists?(file_path), do: File.rm(file_path)

    case Epinard.Events.update_event(event, %{images: images}) do
      {:ok, updated_event} ->
        {:noreply,
         socket
         |> assign(:event, updated_event)
         |> put_flash(:info, "Image supprimée")}

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def handle_event("notify_event", %{"id" => id}, socket) do
    event = Events.get_event!(id)
    users = Accounts.list_users()
    group = event.creator_group

    Enum.each(users, fn user ->
      if group == :lnb do
        Notifier.send_event_notification_lnb(user, event)
      else
        Notifier.send_event_notification(user, event)
      end
    end)

    {:noreply,
     socket
     |> put_flash(:info, "Notification envoyée à tous les utilisateurs.")}
  end

  @impl true
  def handle_event("open_custom_notifier", %{"id" => id}, socket) do
    event = Events.get_event!(id)

    {:noreply,
     socket
     |> assign(:show_notifier_modal, true)
     |> assign(:selected_event, event)}
  end

  @impl true
  def handle_event("close_custom_notifier", _params, socket) do
    {:noreply,
     socket
     |> assign(:show_notifier_modal, false)
     |> assign(:selected_event, nil)}
  end

  @impl true
  def handle_event("close-notifier", _params, socket) do
    {:noreply,
     socket
     |> assign(:show_notifier_modal, false)
     |> assign(:selected_event, nil)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    bde_members = Accounts.list_users_by_group(:bde)
    lnb_members = Accounts.list_users_by_group(:lnb)
    all_members = bde_members ++ lnb_members

    socket
    |> assign(:page_title, "Modifier l'événement")
    |> assign(:event, Events.get_event!(id))
    |> assign(:events, list_events())
    |> assign(:all_members, all_members)
  end

  defp apply_action(socket, :new, _params) do
    bde_members = Accounts.list_users_by_group(:bde)
    lnb_members = Accounts.list_users_by_group(:lnb)
    all_members = bde_members ++ lnb_members

    socket
    |> assign(:page_title, "Créer un événement")
    |> assign(:event, %Event{})
    |> assign(:all_members, all_members)
  end

  defp apply_action(socket, :all, _params) do
    socket
    |> assign(:page_title, "Tous les événements")
    |> assign(:event, nil)
  end

  defp list_events do
    Events.list_events()
  end
end

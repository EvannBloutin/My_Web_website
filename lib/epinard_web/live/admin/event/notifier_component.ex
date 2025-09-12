defmodule EpinardWeb.AdminLive.Event.NotifierComponent do
  @moduledoc """
  LiveComponent for sending a custom event notification email to all users (BDE or LNB).
  Allows rich text formatting and variable insertion.
  """
  use EpinardWeb, :live_component

  require Logger
  alias Epinard.Events.Notifier
  alias Epinard.Accounts

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <.modal id="custom-notifier-modal" show={@show_modal} on_cancel={@on_cancel}>
        <div class="p-6">
          <h2 class="text-2xl font-bold mb-4">Envoyer un mail personnalisé</h2>
          <form phx-submit="send_custom_notification" phx-target={@myself}>
            <div class="mb-4">
              <label class="block font-semibold mb-2">Sujet du mail</label>
              <input type="text" name="subject" class="input input-bordered w-full" required />
            </div>
            <div class="mb-4">
              <label class="block font-semibold mb-2">Message</label>
              <.rich_text name="body" event={@event} />
            </div>
            <div class="mb-4">
              <label class="block font-semibold mb-2">De:</label>
              <select name="group" class="select select-bordered w-full">
                <option value="bde">BDE</option>
                <option value="lnb">LNB</option>
              </select>
            </div>
            <div class="flex gap-4 mt-6">
              <button type="submit" class="btn btn-primary">Envoyer</button>
              <button type="button" class="btn btn-ghost" phx-click={@on_cancel}>Annuler</button>
            </div>
          </form>
        </div>
      </.modal>
    </div>
    """
  end

  @impl true
  def update(assigns, socket) do
    Logger.debug("NotifierComponent update - show_modal: #{assigns[:show_modal]}")
    {:ok, assign(socket, assigns)}
  end

  @impl true
  def handle_event(
        "send_custom_notification",
        %{"subject" => subject, "body" => body, "group" => group},
        socket
      ) do
    if String.trim(body) == "" do
      {:noreply,
       socket
       |> put_flash(:error, "Le message ne peut pas être vide")
       |> push_event("close-notifier", %{})}
    else
      event = socket.assigns.event
      users = Accounts.list_users_by_group(String.to_atom(group))
      body_html = replace_vars(body, event)

      try do
        results =
          Enum.map(users, fn user ->
            Notifier.send_custom_event_notification(user, subject, body_html, event, group)
          end)

        failed_count =
          Enum.count(results, fn result ->
            case result do
              {:ok, _} -> false
              _ -> true
            end
          end)

        if failed_count == 0 do
          {:noreply,
           socket
           |> put_flash(
             :info,
             "Notification personnalisée envoyée à tous les utilisateurs du groupe #{String.upcase(group)} (#{length(users)} emails)."
           )
           |> push_event("close-notifier", %{})}
        else
          success_count = length(users) - failed_count

          {:noreply,
           socket
           |> put_flash(
             :error,
             "#{success_count}/#{length(users)} emails envoyés. #{failed_count} emails ont échoué."
           )
           |> push_event("close-notifier", %{})}
        end
      rescue
        e ->
          Logger.error("Error sending notification: #{inspect(e)}")

          {:noreply,
           socket
           |> put_flash(
             :error,
             "Erreur lors de l'envoi de la notification : #{Exception.message(e)}"
           )
           |> push_event("close-notifier", %{})}
      end
    end
  end

  defp replace_vars(body, event) do
    body =
      body
      |> String.replace("{@event.name}", event.name)
      |> String.replace(
        "{@event.starts_at}",
        Calendar.strftime(event.starts_at, "%d/%m/%Y à %H:%M")
      )
      |> String.replace("{@event.ends_at}", Calendar.strftime(event.ends_at, "%d/%m/%Y à %H:%M"))
      |> String.replace("{@event.location}", event.location)
      |> String.replace("{@event.paid}", if(event.paid, do: "Payant", else: "Gratuit"))
      |> String.replace("{@event.budget}", to_string(event.budget || "Non défini"))

    if event.images && length(event.images) > 0 do
      event.images
      |> Enum.with_index(1)
      |> Enum.reduce(body, fn {image_url, index}, acc ->
        String.replace(
          acc,
          "{@event.image_#{index}}",
          "<img src=\"#{image_url}\" alt=\"Image #{index}\" style=\"max-width: 100%; height: auto; border-radius: 8px; margin: 10px 0;\">"
        )
      end)
    else
      body
    end
  end
end

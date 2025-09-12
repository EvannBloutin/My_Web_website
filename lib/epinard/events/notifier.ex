defmodule Epinard.Events.Notifier do
  @moduledoc """
  The Notifier module is responsible for sending notifications related to events in the Epinard application.
  It uses the Swoosh library to handle email delivery.
  """

  use Phoenix.Swoosh,
    view: EpinardWeb.Emails,
    layout: {EpinardWeb.Emails, :layout}

  alias Epinard.Mailer

  def send_custom_event_notification(user, subject, body, event, group) do
    email =
      new()
      |> to(user.email)

    email =
      if group == "lnb" || group == :lnb do
        email
        |> from({"LNB", "no-reply@lnb.com"})
        |> subject(subject)
        |> render_body("custom_event_notification_lnb.html", body: body, event: event)
        |> Mailer.premail()
      else
        email
        |> from({"Epinard BDE", "no-reply@epinard.com"})
        |> subject(subject)
        |> render_body("custom_event_notification.html", body: body, event: event)
        |> Mailer.premail()
      end

    with {:ok, _metadata} <- Mailer.deliver(email) do
      {:ok, email}
    end
  end

  @doc """
  Send event notification email to the given recipient.
  """
  def send_event_notification(user, event) do
    email =
      new()
      |> to(user.email)
      |> from({"Epinard BDE", "<no-reply@epinard.com>"})
      |> subject("Notification d'événement")
      |> render_body("event_notification.html", event: event)
      |> Mailer.premail()

    with {:ok, _metadata} <- Mailer.deliver(email) do
      {:ok, email}
    end
  end

  @doc """
  Send event notification email to the given recipient for LNB events.
  """
  def send_event_notification_lnb(user, event) do
    email =
      new()
      |> to(user.email)
      |> from({"LNB", "<no-reply@lnb.com>"})
      |> subject("Notification d'événement")
      |> render_body("event_notification_lnb.html", event: event)
      |> Mailer.premail()

    with {:ok, _metadata} <- Mailer.deliver(email) do
      {:ok, email}
    end
  end
end

defmodule Epinard.Mailer do
  @moduledoc """
  The Mailer module is responsible for sending emails in the Epinard application.
  It uses the Swoosh library to handle email delivery.
  """
  use Swoosh.Mailer, otp_app: :epinard

  @doc """
  Add inline CSS and a plain text version to the email.
  """
  def premail(email) do
    html = Premailex.to_inline_css(email.html_body)
    text = Premailex.to_text(email.html_body)

    email
    |> Swoosh.Email.html_body(html)
    |> Swoosh.Email.text_body(text)
  end
end

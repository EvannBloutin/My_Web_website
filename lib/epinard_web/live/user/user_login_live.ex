defmodule EpinardWeb.UserLoginLive do
  @moduledoc """
  User login LiveView.
  """

  use EpinardWeb, :live_view

  require Logger

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <main class="mx-auto max-w-sm mt-[120px]">
      <.header class="text-center">
        {gettext("Log in to account")}
        <:subtitle>
          {gettext("Don't have an account?")}
          <.link navigate={~p"/users/register"} class="font-semibold text-brand hover:underline">
            {gettext("Sign up")}
          </.link>
          {gettext("for an account now.")}
        </:subtitle>
      </.header>

      <.simple_form
        for={@form}
        id="login_form"
        action={~p"/users/log_in"}
        class="bg-white p-6 rounded-lg shadow"
      >
        <.input field={@form[:email]} type="email" label="Email" class="pr-10" required />
        <div class="mb-4">
          <label for="password-input" class="block text-sm font-medium mb-1">
            {gettext("Password")}
          </label>
          <div class="relative">
            <input
              id="password-input"
              name="user[password]"
              type="password"
              required
              autocomplete="current-password"
              class="input input-bordered w-full pr-12"
            />
            <button
              type="button"
              id="toggle-password-button"
              phx-hook="PasswordToggle"
              class="absolute inset-y-0 right-3 flex items-center text-gray-600 bg-transparent focus:outline-none cursor-pointer hover:text-blue-500 transition z-9999"
              tabindex="-1"
              aria-label="Afficher ou cacher le mot de passe"
            >
              <.icon name="hero-eye" class="h-5 w-5 password-eye-icon block" />
              <.icon name="hero-eye-slash" class="h-5 w-5 password-slash-eye-icon hidden" />
            </button>
          </div>
        </div>
        <div class="flex items-center justify-between mb-4">
          <label class="flex items-center gap-2 cursor-pointer">
            <input type="checkbox" name="user[remember_me]" class="checkbox checkbox-sm" />
            <span class="text-sm">{gettext("Keep me logged in")}</span>
          </label>
          <.link href={~p"/users/reset_password"} class="text-sm font-semibold">
            {gettext("Forgot your password?")}
          </.link>
        </div>
        <.button phx-disable-with="Logging in..." class="w-full mb-2">
          {gettext("Log in")} <span aria-hidden="true">→</span>
        </.button>
        <a
          href="/auth/microsoft"
          class="w-full flex items-center justify-center gap-2 bg-blue-600 hover:bg-blue-700 text-white font-semibold py-2 px-4 rounded-lg shadow transition"
        >
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="22" height="22">
            <rect width="14" height="14" x="2" y="2" fill="#F25022" /><rect
              width="14"
              height="14"
              x="16"
              y="2"
              fill="#7FBA00"
            /><rect width="14" height="14" x="2" y="16" fill="#00A4EF" /><rect
              width="14"
              height="14"
              x="16"
              y="16"
              fill="#FFB900"
            />
          </svg>
          Se connecter avec Microsoft
        </a>
      </.simple_form>
    </main>
    """
  end

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    email = Phoenix.Flash.get(socket.assigns.flash, :email)
    form = to_form(%{"email" => email}, as: "user")

    socket =
      socket
      |> assign(form: form)
      |> assign(show_password: false)

    {:ok, socket, temporary_assigns: [form: form]}
  end
end

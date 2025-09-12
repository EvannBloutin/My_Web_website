defmodule EpinardWeb.UserLive.FormComponent do
  @moduledoc """
  User form component LiveView
  """

  use EpinardWeb, :live_component

  alias Epinard.Accounts

  require Logger

  @impl Phoenix.LiveComponent
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        {@title}
      </.header>

      <.simple_form
        for={@form}
        id="client-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="save"
      >
        <.input field={@form[:email]} type="text" label="email" class="input" />
        <.input
          :if={@action == :new}
          field={@form[:password]}
          type="password"
          label={gettext("Password")}
          required
          autocomplete="new-password"
        />

        <.input
          field={@form[:role]}
          type="select"
          options={[Staff: :staff, Editor: :editor, Viewer: :viewer]}
          label="role"
        />

        <.input field={@form[:client_id]} type="select" options={@client_options} label="client" />
        <:actions>
          <.button phx-disable-with={gettext("Saving...")}>{gettext("Save User")}</.button>
        </:actions>
      </.simple_form>
    </div>
    """
  end

  @impl Phoenix.LiveComponent
  def update(%{user: user} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn ->
       to_form(Accounts.change_user(user))
     end)}
  end

  @impl Phoenix.LiveComponent
  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user(socket.assigns.user, user_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"user" => user_params}, socket) do
    save_user(socket, socket.assigns.action, user_params)
  end

  defp save_user(socket, :new, user_params) do
    with {:ok, user} <- Accounts.register_user(socket.assigns.scope, user_params),
         {:ok, user} <- Accounts.confirm_user(socket.assigns.scope, user) do
      notify_parent({:saved, user})

      {:noreply,
       socket
       |> put_flash(:info, gettext("Client created successfully"))
       |> push_patch(to: socket.assigns.patch)}
    else
      {:error, %Ecto.Changeset{} = changeset} ->
        Logger.error("Error registering user: #{inspect(changeset)}")

        {:noreply,
         socket
         |> assign(form: to_form(changeset))
         |> put_flash(:error, gettext("Error creating user"))}
    end
  end

  defp save_user(socket, :edit, user_params) do
    case Accounts.update_user(socket.assigns.scope, socket.assigns.user, user_params) do
      {:ok, user} ->
        notify_parent({:saved, user})

        {:noreply,
         socket
         |> put_flash(:info, gettext("User updated successfully"))
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        Logger.error("Errors updating users: #{inspect(changeset)}")

        {:noreply,
         socket
         |> assign(form: to_form(changeset))
         |> put_flash(:info, gettext("Erroror updating successfully"))}
    end
  end

  defp notify_parent(msg) do
    send(self(), {__MODULE__, msg})
  end
end

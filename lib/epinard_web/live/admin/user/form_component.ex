defmodule EpinardWeb.AdminLive.User.FormComponent do
  @moduledoc """
  Form component for creating and editing users.
  """
  use EpinardWeb, :live_component

  alias Epinard.Accounts
  alias Epinard.Accounts.User
  require Logger

  @impl Phoenix.LiveComponent
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        {(@action == :new && "Créer un utilisateur") || "Modifier l'utilisateur"}
      </.header>
      <.simple_form
        for={@form}
        id="user-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="save"
      >
        <.input field={@form[:email]} type="text" label="Email" class="input input-bordered w-full" />
        <.input
          :if={@action == :new}
          field={@form[:password]}
          type="password"
          label="Mot de passe"
          required
          autocomplete="new-password"
        />
        <.input field={@form[:name]} type="text" label="Nom" class="input input-bordered w-full" />
        <.input
          field={@form[:role]}
          type="select"
          options={[Staff: :staff, Editor: :editor, Viewer: :viewer]}
          label="Role"
        />
        <.input
          field={@form[:group]}
          type="select"
          options={[BDE: :bde, LNB: :lnb, Aucun: :none]}
          label="Group"
        />
        <.input
          field={@form[:bde_role]}
          type="text"
          label="BDE Role"
          class="input input-bordered w-full"
        />
        <:actions>
          <.button phx-disable-with="Enregistrement...">
            {(@action == :new && "Créer") || "Enregistrer"}
          </.button>
          <a href="/admin/users/all" class="btn btn-ghost">Annuler</a>
        </:actions>
      </.simple_form>
    </div>
    """
  end

  @impl Phoenix.LiveComponent
  def update(assigns, socket) do
    changeset =
      case assigns.action do
        :new -> Accounts.change_user(%User{})
        :edit -> Accounts.change_user(assigns.user)
      end

    {:ok,
     socket
     |> assign(assigns)
     |> assign(:form, to_form(changeset))}
  end

  @impl Phoenix.LiveComponent
  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user(socket.assigns.user, user_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl Phoenix.LiveComponent
  def handle_event("save", %{"user" => user_params}, socket) do
    case socket.assigns.action do
      :new ->
        case Accounts.register_user(user_params) do
          {:ok, user} ->
            send(self(), {:user_updated, user})

            {:noreply,
             socket
             |> put_flash(:info, "Utilisateur créé !")
             |> push_patch(to: "/admin/users/all")}

          {:error, changeset} ->
            {:noreply, assign(socket, form: to_form(changeset))}
        end

      :edit ->
        case Accounts.update_user(socket.assigns.scope, socket.assigns.user, user_params) do
          {:ok, user} ->
            send(self(), {:user_updated, user})

            {:noreply,
             socket
             |> put_flash(:info, "Utilisateur modifié !")
             |> push_patch(to: "/admin/users/all")}

          {:error, changeset} ->
            {:noreply, assign(socket, form: to_form(changeset))}
        end
    end
  end
end

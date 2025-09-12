defmodule EpinardWeb.AdminLive.Event.FormComponent do
  @moduledoc """
  Form component for creating and editing events.
  """
  use EpinardWeb, :live_component

  alias Epinard.Events
  alias Epinard.Events.Event
  require Logger

  @impl Phoenix.LiveComponent
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        {(@action == :new && "Créer un événement") || "Modifier l'événement"}
      </.header>
      <.simple_form
        for={@form}
        id="event-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="save"
      >
        <.input field={@form[:name]} type="text" label="Nom" class="input input-bordered w-full" />
        <.input
          field={@form[:description]}
          type="textarea"
          label="Description"
          class="textarea textarea-bordered w-full"
        />
        <.input field={@form[:location]} type="text" label="Lieu" class="input input-bordered w-full" />
        <.input field={@form[:starts_at]} type="datetime-local" label="Date début" />
        <.input field={@form[:ends_at]} type="datetime-local" label="Date fin" />
        <div class="mb-4">
          <label class="block font-semibold mb-2">Images (drag et drop ou selection)</label>
          <.live_file_input upload={@uploads.images} />
          <div class="flex gap-2 mt-2">
            <%= for entry <- @uploads.images.entries do %>
              <span class="badge badge-info">{entry.client_name}</span>
            <% end %>
          </div>
          <div class="flex gap-2 mt-2">
            <%= if @action == :edit and @event.images do %>
              <%= for img <- @event.images do %>
                <div class="relative inline-block">
                  <img src={img} alt="Image existante" class="w-20 h-20 rounded shadow" />
                  <button
                    type="button"
                    phx-click="remove_image"
                    phx-value-img={img}
                    class="absolute top-0 right-0 bg-red-600 text-white rounded-full w-6 h-6 flex items-center justify-center text-xs"
                  >
                    ×
                  </button>
                </div>
              <% end %>
            <% end %>
          </div>
        </div>
        <.input
          field={@form[:creator_group]}
          type="select"
          options={[BDE: :bde, LNB: :lnb]}
          label="Createur"
        />
        <div class="mb-4">
          <label class="block font-semibold mb-2">Couleur de l'événement</label>
          <div class="flex items-center gap-4">
            <.input
              field={@form[:color]}
              type="color"
              class="w-16 h-16 border-2 border-gray-300 rounded-xl cursor-pointer shadow-sm hover:shadow-md transition-shadow appearance-none"
              style={"background-color: #{@form[:color].value || "#FF5733"}"}
            />
          </div>
          <p class="text-xs text-gray-500 mt-1">Cliquez sur le carré pour changer la couleur</p>
        </div>
        <.input
          field={@form[:hide]}
          type="checkbox"
          label="Cacher l'événement (admin only)"
          value={@form[:hide].value}
        />
        <.input field={@form[:paid]} type="checkbox" label="Payant ?" value={@form[:paid].value} />
        <%= if @form[:paid].value in [true, "true", 1, "1"] do %>
          <.input field={@form[:budget]} type="number" label="Budget (€)" />
        <% end %>
        <:actions>
          <.button phx-disable-with="Enregistrement...">
            {(@action == :new && "Créer") || "Enregistrer"}
          </.button>
          <a href="/admin/events" class="btn btn-ghost">Annuler</a>
        </:actions>
      </.simple_form>
    </div>
    """
  end

  @impl Phoenix.LiveComponent
  def update(assigns, socket) do
    changeset =
      case assigns.action do
        :new ->
          random_color = generate_random_color()
          Events.change_event(%Event{}, %{"color" => random_color})

        :edit ->
          Events.change_event(assigns.event)
      end

    socket =
      allow_upload(socket, :images,
        accept: ~w(.jpg .jpeg .png .gif .webp),
        max_entries: 10,
        max_file_size: 3_000_000
      )

    {:ok,
     socket
     |> assign(assigns)
     |> assign(:form, to_form(changeset))}
  end

  defp generate_random_color do
    colors = [
      "#FF5733",
      "#33FF57",
      "#3357FF",
      "#FF33F1",
      "#F1FF33",
      "#33FFF1",
      "#FF8C33",
      "#8C33FF",
      "#33FF8C",
      "#FF3333",
      "#33FF33",
      "#3333FF",
      "#FF6B6B",
      "#4ECDC4",
      "#45B7D1",
      "#96CEB4",
      "#FFEAA7",
      "#DDA0DD",
      "#98D8C8",
      "#F7DC6F",
      "#BB8FCE",
      "#85C1E9",
      "#F8C471",
      "#82E0AA"
    ]

    Enum.random(colors)
  end

  @impl Phoenix.LiveComponent
  def handle_event("validate", %{"event" => event_params}, socket) do
    changeset = Events.change_event(socket.assigns.event, event_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl Phoenix.LiveComponent
  def handle_event("save", %{"event" => event_params}, socket) do
    case socket.assigns.action do
      :new ->
        uploaded_files =
          consume_uploaded_entries(socket, :images, fn %{path: path}, _entry ->
            dest = Path.join(["priv/static/uploads", Path.basename(path)])
            File.cp!(path, dest)
            {:ok, "/uploads/#{Path.basename(dest)}"}
          end)

        event_params = Map.put(event_params, "images", uploaded_files)

        case Events.create_event(event_params) do
          {:ok, event} ->
            send(self(), {:event_updated, event})

            {:noreply,
             socket
             |> put_flash(:info, "Événement créé !")
             |> push_patch(to: "/admin/events")}

          {:error, changeset} ->
            {:noreply, assign(socket, form: to_form(changeset))}
        end

      :edit ->
        uploaded_files =
          consume_uploaded_entries(socket, :images, fn %{path: path}, _entry ->
            dest = Path.join(["priv/static/uploads", Path.basename(path)])
            File.cp!(path, dest)
            {:ok, "/uploads/#{Path.basename(dest)}"}
          end)

        event_params = Map.put(event_params, "images", uploaded_files)

        case Events.update_event(socket.assigns.event, event_params) do
          {:ok, event} ->
            send(self(), {:event_updated, event})

            {:noreply,
             socket
             |> put_flash(:info, "Événement modifié !")
             |> push_patch(to: "/admin/events")}

          {:error, changeset} ->
            {:noreply, assign(socket, form: to_form(changeset))}
        end
    end
  end
end

defmodule EpinardWeb.AdminLive.Partnerships.FormComponent do
  @moduledoc "Form component for creating and editing partnerships."
  use EpinardWeb, :live_component

  @impl true
  def update(%{partnership: partnership} = assigns, socket) do
    changeset = Epinard.Partnerships.change_partnership(partnership)

    {:ok,
     socket
     |> assign(assigns)
     |> assign_form(changeset)}
  end

  @impl true
  def handle_event("validate", %{"partnership" => partnership_params}, socket) do
    changeset =
      socket.assigns.partnership
      |> Epinard.Partnerships.change_partnership(partnership_params)
      |> Map.put(:action, :validate)

    {:noreply, assign_form(socket, changeset)}
  end

  def handle_event("save", %{"partnership" => partnership_params}, socket) do
    save_partnership(socket, socket.assigns.action, partnership_params)
  end

  def handle_event("autocomplete_partnership_type", %{"term" => term}, socket) do
    suggestions = Epinard.Partnerships.search_partnership_types(term)
    {:noreply, push_event(socket, "partnership_type_suggestions", %{suggestions: suggestions})}
  end

  defp save_partnership(socket, :edit, partnership_params) do
    case Epinard.Partnerships.update_partnership(socket.assigns.partnership, partnership_params) do
      {:ok, partnership} ->
        notify_parent({:partnership_updated, partnership})

        {:noreply,
         socket
         |> put_flash(:info, "Partenaire modifié avec succès")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  defp save_partnership(socket, :new, partnership_params) do
    case Epinard.Partnerships.create_partnership(partnership_params) do
      {:ok, partnership} ->
        notify_parent({:partnership_updated, partnership})

        {:noreply,
         socket
         |> put_flash(:info, "Partenaire créé avec succès")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    assign(socket, :form, to_form(changeset))
  end

  defp notify_parent(msg), do: send(self(), msg)

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        {(@action == :new && "Ajouter un partenaire") || "Modifier le partenaire"}
      </.header>
      <.simple_form
        for={@form}
        id="partnership_type-form"
        phx-target={@myself}
        phx-change="validate"
        phx-debounce="blur"
        phx-submit="save"
      >
        <.input field={@form[:name]} type="text" label="Nom" />
        <.input
          field={@form[:description]}
          type="textarea"
          label="Description"
        />
        <.input
          field={@form[:website_url]}
          type="text"
          label="Site web"
        />
        <.input
          field={@form[:logo_url]}
          type="text"
          label="Logo (URL)"
        />
        <.input
          field={@form[:promo_code]}
          type="text"
          label="Code promo / Avantage"
        />

        <div class="space-y-2">
          <label class="block text-sm font-semibold leading-6 text-zinc-800">
            Type de partenaire
          </label>
          <div class="relative" id="autocomplete-container" phx-update="ignore">
            <input
              type="text"
              id="partnership_type"
              name="partnership[type]"
              value={Phoenix.HTML.Form.input_value(@form, :type)}
              placeholder="Tapez pour voir les suggestions ou créer un nouveau type..."
              class="mt-2 block w-full rounded-lg py-[7px] px-[11px] text-zinc-900 focus:outline-none focus:ring-4 sm:text-sm sm:leading-6 border-zinc-300 focus:border-zinc-400 focus:ring-zinc-800/5"
              phx-hook="Inputfield_Autocomplete"
            />
            <ul
              id="partnership_type-suggestions"
              class="absolute z-10 w-full bg-white border border-gray-300 rounded-lg shadow-lg max-h-48 overflow-y-auto hidden"
            >
            </ul>
          </div>
          <%= if @form[:type].errors != [] do %>
            <div class="mt-2 flex gap-3 text-sm leading-6 text-rose-600 phx-no-feedback:hidden">
              <.icon name="hero-exclamation-circle-mini" class="mt-0.5 h-5 w-5 flex-none" />
              {Phoenix.Naming.humanize(hd(@form[:type].errors))}
            </div>
          <% end %>
        </div>

        <:actions>
          <.button phx-disable-with="Enregistrement...">
            {(@action == :new && "Créer") || "Enregistrer"}
          </.button>
        </:actions>
      </.simple_form>
    </div>
    """
  end
end

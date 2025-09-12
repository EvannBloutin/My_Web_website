defmodule EpinardWeb.PartnershipsCarousel do
  @moduledoc """
  Composant carousel vertical pour afficher les partenariats.
  Défilement automatique vertical avec affichage du logo, titre et description.
  """
  use EpinardWeb, :live_component

  @impl true
  def mount(socket) do
    {:ok, socket}
  end

  @impl true
  def update(assigns, socket) do
    limited_partnerships =
      assigns.partnerships
      |> Enum.take(-3)
      |> Enum.reverse()

    {:ok, assign(socket, Map.put(assigns, :partnerships, limited_partnerships))}
  end

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign_new(:height, fn -> "400px" end)
      |> assign_new(:width, fn -> "100%" end)
      |> assign_new(:interval, fn -> 4000 end)
      |> assign_new(:partnerships, fn -> [] end)
      |> assign_new(:class, fn -> "" end)

    ~H"""
    <div
      id={"partnerships-carousel-#{@id}"}
      phx-hook="PartnershipsCarousel"
      data-interval={@interval}
      class={[
        "partnerships-carousel-container overflow-hidden relative rounded-lg shadow-lg bg-white",
        @class
      ]}
      style={"height: #{@height}; width: #{@width};"}
    >
      <%= if @partnerships != [] do %>
        <div
          id={"partnerships-track-#{@id}"}
          class="partnerships-track transition-transform duration-500 ease-in-out"
        >
          <%= for {partnership, index} <- Enum.with_index(@partnerships) do %>
            <div
              class="partnership-slide flex flex-row items-center p-6 gap-6"
              style={"height: #{@height};"}
              data-index={index}
            >
              <div class="flex-shrink-0">
                <%= if partnership.logo_url do %>
                  <img
                    src={partnership.logo_url}
                    alt={"Logo #{partnership.name}"}
                    class="w-20 h-20 sm:w-24 sm:h-24 md:w-28 md:h-28 object-contain rounded-lg shadow-sm bg-white p-2"
                  />
                <% else %>
                  <div class="w-20 h-20 sm:w-24 sm:h-24 md:w-28 md:h-28 bg-gray-100 rounded-lg flex items-center justify-center shadow-sm">
                    <.icon name="hero-photo" class="h-8 w-8 sm:h-10 sm:w-10 text-gray-400" />
                  </div>
                <% end %>
              </div>

              <div class="flex-1 flex flex-col justify-center text-left">
                <h3 class="text-lg sm:text-xl md:text-2xl font-bold text-gray-900 mb-2 sm:mb-3 leading-tight">
                  {partnership.name}
                </h3>

                <div class="flex-1 flex items-start">
                  <p class="text-sm sm:text-base text-gray-600 leading-relaxed line-clamp-6 md:line-clamp-8">
                    {partnership.description}
                  </p>
                </div>

                <%= if partnership.promo_code do %>
                  <div class="mt-3 sm:mt-4">
                    <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-blue-100 text-blue-800 border border-blue-200">
                      <.icon name="hero-tag" class="w-3 h-3 mr-1" />
                      {partnership.promo_code}
                    </span>
                  </div>
                <% end %>
              </div>
            </div>
          <% end %>
        </div>

        <div class="absolute bottom-4 left-1/2 transform -translate-x-1/2 flex items-center space-x-2">
          <%= for {_partnership, index} <- Enum.with_index(@partnerships) do %>
            <button
              type="button"
              class={[
                "indicator-dot w-3 h-3 rounded-full transition-all duration-300 cursor-pointer hover:scale-110 transform-gpu",
                if(index == 0,
                  do: "bg-blue-500 scale-125",
                  else: "bg-gray-300 scale-100 hover:bg-gray-400"
                )
              ]}
              id={"indicator-#{@id}-#{index}"}
              data-slide-index={index}
            >
            </button>
          <% end %>
        </div>
      <% else %>
        <div class="flex flex-col items-center justify-center h-full text-gray-500">
          <.icon name="hero-building-office-2" class="h-12 w-12 mb-4" />
          <p class="text-lg font-medium">Aucun partenariat disponible</p>
          <p class="text-sm">Les partenariats apparaîtront ici une fois ajoutés.</p>
        </div>
      <% end %>
    </div>
    """
  end
end

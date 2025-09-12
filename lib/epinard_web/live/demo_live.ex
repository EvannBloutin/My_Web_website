defmodule EpinardWeb.AdminLive.DemoLive do
  @moduledoc "Page de démonstration pour le composant PartnershipsCarousel"
  use EpinardWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    partnerships = Epinard.Partnerships.list_partnerships()

    {:ok,
     socket
     |> assign(:page_title, "Démonstration Carousel Partenariats")
     |> assign(:partnerships, partnerships)}
  end

  @impl true
  def handle_params(_params, _uri, socket) do
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 py-12">
      <div class="container mx-auto px-4">
        <div class="text-center mb-12"></div>

        <div class="space-y-16">
          <div class="bg-white rounded-2xl shadow-lg overflow-hidden">
            <div class="bg-gradient-to-r from-purple-500 to-purple-600 text-white p-6">
              <h2 class="text-2xl font-bold mb-2">Version Compacte</h2>
              <div class="mt-3 bg-purple-700 bg-opacity-50 rounded-lg p-3">
                <code class="text-sm">height="300px" | interval={2000}</code>
              </div>
            </div>
            <div class="p-8">
              <div class="max-w-md mx-auto">
                <.live_component
                  module={EpinardWeb.PartnershipsCarousel}
                  id="carousel-compact"
                  partnerships={@partnerships}
                  height="300px"
                  width="100%"
                  interval={2000}
                  class="border-2 border-purple-200 shadow-lg"
                />
              </div>
            </div>
          </div>

          <div class="bg-white rounded-2xl shadow-lg overflow-hidden">
            <div class="bg-gradient-to-r from-blue-500 to-blue-600 text-white p-6">
              <h2 class="text-2xl font-bold mb-2">Version Standard</h2>
              <div class="mt-3 bg-blue-700 bg-opacity-50 rounded-lg p-3">
                <code class="text-sm">height="500px" | interval={4000}</code>
              </div>
            </div>
            <div class="p-8">
              <div class="max-w-lg mx-auto">
                <.live_component
                  module={EpinardWeb.PartnershipsCarousel}
                  id="carousel-standard"
                  partnerships={@partnerships}
                  height="500px"
                  width="100%"
                  interval={4000}
                  class="shadow-xl"
                />
              </div>
            </div>
          </div>

          <div class="bg-white rounded-2xl shadow-lg overflow-hidden">
            <div class="bg-gradient-to-r from-green-500 to-green-600 text-white p-6">
              <h2 class="text-2xl font-bold mb-2">Version Large</h2>
              <div class="mt-3 bg-green-700 bg-opacity-50 rounded-lg p-3">
                <code class="text-sm">height="600px" | interval={5000}</code>
              </div>
            </div>
            <div class="p-8">
              <div class="max-w-2xl mx-auto">
                <.live_component
                  module={EpinardWeb.PartnershipsCarousel}
                  id="carousel-large"
                  partnerships={@partnerships}
                  height="600px"
                  width="100%"
                  interval={5000}
                  class="shadow-2xl border border-green-200"
                />
              </div>
            </div>
          </div>

          <div class="bg-white rounded-2xl shadow-lg overflow-hidden">
            <div class="bg-gradient-to-r from-orange-500 to-red-500 text-white p-6">
              <h2 class="text-2xl font-bold mb-2">Carousels Multiples</h2>
              <div class="mt-3 bg-red-700 bg-opacity-50 rounded-lg p-3">
                <code class="text-sm">interval={3500} & interval={4500}</code>
              </div>
            </div>
            <div class="p-8">
              <div class="grid grid-cols-1 md:grid-cols-2 gap-8 max-w-4xl mx-auto">
                <div class="space-y-4">
                  <h3 class="text-lg font-semibold text-center text-gray-700">Carousel Rapide</h3>
                  <.live_component
                    module={EpinardWeb.PartnershipsCarousel}
                    id="carousel-left"
                    partnerships={@partnerships}
                    height="400px"
                    width="100%"
                    interval={3500}
                    class="shadow-lg border-2 border-orange-200"
                  />
                </div>
                <div class="space-y-4">
                  <h3 class="text-lg font-semibold text-center text-gray-700">Carousel Lent</h3>
                  <.live_component
                    module={EpinardWeb.PartnershipsCarousel}
                    id="carousel-right"
                    partnerships={@partnerships}
                    height="400px"
                    width="100%"
                    interval={4500}
                    class="shadow-lg border-2 border-red-200"
                  />
                </div>
              </div>
            </div>
          </div>

          <div class="bg-white rounded-2xl shadow-lg overflow-hidden">
            <div class="bg-gradient-to-r from-gray-500 to-gray-600 text-white p-6">
              <h2 class="text-2xl font-bold mb-2">État Vide</h2>
              <div class="mt-3 bg-gray-700 bg-opacity-50 rounded-lg p-3">
                <code class="text-sm">partnerships={[]}</code>
              </div>
            </div>
            <div class="p-8">
              <div class="max-w-md mx-auto">
                <.live_component
                  module={EpinardWeb.PartnershipsCarousel}
                  id="carousel-empty"
                  partnerships={[]}
                  height="400px"
                  width="100%"
                  interval={4000}
                  class="border-2 border-gray-300"
                />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end
end

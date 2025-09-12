defmodule EpinardWeb.UserPersonalDataLive do
  use EpinardWeb, :live_view

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok, assign(socket, user: socket.assigns.current_user)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="min-h-[calc(100vh-4rem)] flex items-center justify-center pt-8 pb-8">
      <div class="max-w-xl w-full p-8 bg-base-200 rounded-xl shadow-lg flex flex-col items-center gap-6">
        <div class="avatar mb-4">
          <div class="w-32 rounded-full ring ring-primary ring-offset-base-100 ring-offset-2">
            <img src={@user.avatar_url || "/images/avatar_base.png"} alt="Avatar" />
          </div>
        </div>
        <h1 class="text-2xl font-bold text-primary mb-2">Données personnelles</h1>
        <div class="w-full flex flex-col gap-2">
          <div class="flex items-center gap-2">
            <span class="font-semibold">Nom :</span>
            <span>{@user.name}</span>
          </div>
          <div class="flex items-center gap-2">
            <span class="font-semibold">Email :</span>
            <span>{@user.email}</span>
          </div>
          <div class="flex items-center gap-2">
            <span class="font-semibold">Rôle :</span>
            <span>{@user.role}</span>
          </div>
          <div class="flex items-center gap-2">
            <span class="font-semibold">Groupe :</span>
            <span>{@user.group}</span>
          </div>
          <div class="flex items-center gap-2">
            <span class="font-semibold">Date de création :</span>
            <span>{@user.inserted_at |> Timex.format!("%d/%m/%Y %H:%M", :strftime)}</span>
          </div>
        </div>
      </div>
    </div>
    """
  end
end

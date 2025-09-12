defmodule EpinardWeb.HomeLive.Team do
  @moduledoc """
  Live view for the team page of the Epinard web application.
  This live view renders the team page with a navigation component.
  """

  use EpinardWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    users = Epinard.Accounts.list_users()
    bde = Enum.filter(users, &(&1.group == :bde))
    lnb = Enum.filter(users, &(&1.group == :lnb))

    {:ok,
     assign(socket,
       title: "Équipe",
       bde: bde,
       lnb: lnb,
       avatar_base: "/images/avatar_base.png"
     )}
  end
end

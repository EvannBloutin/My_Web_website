defmodule EpinardWeb.NavComponent do
  @moduledoc """
  A navigation component for the Epinard web application.
  This component renders links to the home, about, and contact pages.
  """

  use EpinardWeb, :component

  @doc """
  Renders the navigation component with links to home, about, and contact pages.
  """

  attr :conn, :map
  attr :current_user, :map

  def nav(assigns) do
    ~H"""
    <nav class="fixed top-0 left-0 right-0 h-[60px] shadow-sm backdrop-blur-md z-50 bg-[#0094D6]">
      <div class="h-full px-8 flex items-center justify-between">
        <div class="flex items-center gap-4">
          <a href="/" aria-label="BDE Epinard" class="flex items-center">
            <img
              src={~p"/images/logo.png"}
              width="36"
              height="36"
              alt="BDE Epinard"
              class="flex items-center"
            />
          </a>
        </div>
        <ul class="relative z-10 flex items-center gap-4 px-4 sm:px-6 lg:px-8 justify-end">
          <%= if @current_user do %>
            <.links_authenticated current_user={@current_user} />
          <% else %>
            <.links_unauthenticated />
          <% end %>
        </ul>
      </div>
    </nav>
    """
  end

  attr :current_user, :map

  def admin_nav(assigns) do
    ~H"""
    <nav class="fixed top-0 left-0 right-0 z-50 h-16 bg-[#0094D6] shadow-lg border-b border-[#0094D6] flex items-center justify-between px-6 backdrop-blur-md bg-opacity-95 supports-backdrop-blur:backdrop-blur-md">
      <div class="h-full px-8 flex items-center justify-between">
        <div class="flex items-center gap-3 min-w-0">
          <a href="/" aria-label="EPINARD" class="flex items-center gap-3 select-none group">
            <img
              src={~p"/images/logo.png"}
              width="50"
              height="50"
              alt="EPINARD logo"
              class="rounded bg-white p-1 mr-1 drop-shadow"
              draggable="false"
            />
            <span class="text-xl font-semibold tracking-tight text-white group-hover:text-gray-200 transition-colors">
            </span>
          </a>
          <span class="px-2 py-1 rounded bg-[#0c1222] text-2xl font-bold text-[#e3eafc] tracking-widest border border-[#192648]">
            ADMINISTRATION
          </span>
        </div>
        <div class="hidden md:flex items-center gap-2">
          <ul class="menu menu-horizontal bg-transparent text-[#e3eafc] rounded-box">
            <li><.link navigate={~p"/admin"}>{"ADMIN"}</.link></li>
            <li tabindex="0">
              <details>
                <summary class="focus:bg-[#192648] hover:bg-[#25356b]">{"Users"}</summary>
                <ul class="p-2 bg-[#192648] text-[#e3eafc] border border-[#192648] rounded-box w-52">
                  <li><.link navigate={~p"/admin/users/bde"}>{"BDE Members"}</.link></li>
                  <li><.link navigate={~p"/admin/users/lnb"}>{"LNB Members"}</.link></li>
                  <li><.link navigate={~p"/admin/users/all"}>{"All Users"}</.link></li>
                </ul>
              </details>
            </li>
            <li><.link navigate={~p"/admin/events"}>{"Events"}</.link></li>
            <li><.link navigate={~p"/admin/partnerships"}>{"Partnerships"}</.link></li>
            <li><.link navigate={~p"/admin/calendar"}>{"Calendar"}</.link></li>
          </ul>
        </div>
      </div>
      <ul class="relative z-10 flex items-center gap-4 px-4 sm:px-6 lg:px-8 justify-end">
        <%= if @current_user do %>
          <.links_authenticated current_user={@current_user} />
        <% else %>
          <.links_unauthenticated />
        <% end %>
      </ul>
    </nav>
    """
  end

  attr :current_user, :map

  def nav_live(assigns) do
    ~H"""
    <div class="navbar bg-[#0094D6] shadow-sm fixed top-0 left-0 right-0 z-50">
      <div class="navbar-start">
        <div class="dropdown">
          <div tabindex="0" role="button" class="btn btn-ghost lg:hidden">
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-5 w-5"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M4 6h16M4 12h8m-8 6h16"
              />
            </svg>
          </div>
          <ul
            tabindex="0"
            class="menu menu-sm dropdown-content bg-base-100 rounded-box z-1 mt-3 w-52 p-2 shadow"
          >
            <li><.link navigate={~p"/admin"}>Panel Admin</.link></li>
          </ul>
        </div>
        <a href="/" class="btn btn-ghost text-xl text-white flex items-center gap-3">
          <img
            src={~p"/images/logo.png"}
            width="40"
            height="40"
            alt="EPINARD logo"
            class="drop-shadow"
            draggable="false"
          /> BDE Épinard
        </a>
      </div>
      <div :if={@current_user} class="navbar-center hidden lg:flex">
        <ul class="menu menu-horizontal px-1 text-white">
          <li :if={@current_user && @current_user.role == :staff}>
            <.link navigate={~p"/admin"}>ADMIN</.link>
          </li>
        </ul>
        <ul class="menu menu-horizontal px-1 text-white">
          <li><.link navigate={~p"/home/team"}>Équipe</.link></li>
        </ul>
        <ul class="menu menu-horizontal px-1 text-white">
          <li><.link navigate={~p"/home/calendar"}>Calendrier</.link></li>
        </ul>
        <ul class="menu menu-horizontal px-1 text-white">
          <li><.link navigate={~p"/home"}>Classement</.link></li>
        </ul>
        <ul class="menu menu-horizontal px-1 text-white">
          <li><.link navigate={~p"/home/partnerships"}>Partenaires</.link></li>
        </ul>
      </div>
      <div class="navbar-end">
        <div class="dropdown dropdown-end">
          <div :if={@current_user} tabindex="0" role="button" class="btn btn-ghost btn-circle avatar">
            <div class="w-10 rounded-full">
              <img
                alt="User avatar"
                src={(@current_user && @current_user.avatar_url) || "/images/avatar_base.png"}
              />
            </div>
          </div>
          <ul
            tabindex="0"
            class="menu menu-sm dropdown-content bg-base-100 rounded-box z-1 mt-3 w-52 p-2 shadow"
          >
            <li>
              <a href="/users/profile" class="justify-between">
                Profile <span class="badge">New</span>
              </a>
            </li>
            <li><a href="/users/settings">Settings</a></li>
            <li>
              <.link
                href={~p"/users/log_out"}
                method="delete"
              >
                {"Log out"}
              </.link>
            </li>
          </ul>
        </div>
      </div>
    </div>
    """
  end

  defp links_authenticated(assigns) do
    ~H"""
    <li class="text-[0.8125rem] leading-6 text-white">
      {@current_user.email}
    </li>
    <li>
      <.link
        href={~p"/users/settings"}
        class="text-[0.8125rem] leading-6 text-white font-semibold hover:text-gray-200"
      >
        {"Settings"}
      </.link>
    </li>
    <li>
      <.link
        href={~p"/users/log_out"}
        method="delete"
        class="text-[0.8125rem] leading-6 text-white font-semibold hover:text-gray-200"
      >
        {"Log out"}
      </.link>
    </li>
    """
  end

  defp links_unauthenticated(assigns) do
    ~H"""
    <li>
      <.link
        href={~p"/users/register"}
        class="text-[0.8125rem] leading-6 text-white font-semibold hover:text-gray-200"
      >
        {"Register"}
      </.link>
    </li>
    <li>
      <.link
        href={~p"/users/log_in"}
        class="text-[0.8125rem] leading-6 text-white font-semibold hover:text-gray-200"
      >
        {"Log in"}
      </.link>
    </li>
    """
  end
end

defmodule EpinardWeb.PageController do
  @moduledoc """
  The PageController handles the main landing page and redirects users
  based on their authentication status.
  """
  use EpinardWeb, :controller

  @doc "Redirect to projects page if connected"
  def redirect_to_homepage(conn, _params) do
    if conn.assigns.current_user do
      redirect(conn, to: ~p"/home")
    else
      redirect(conn, to: ~p"/users/log_in")
    end
  end
end

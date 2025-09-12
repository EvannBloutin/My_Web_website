defmodule EpinardWeb.AdminController do
  @moduledoc """
  The admin controller handles the admin dashboard and related actions.
  """

  use EpinardWeb, :controller

  @doc "Redirect to admin dashboard"
  def redirect_to_dashboard(conn, _params) do
    conn
    |> redirect(to: ~p"/admin/dashboard")
  end
end

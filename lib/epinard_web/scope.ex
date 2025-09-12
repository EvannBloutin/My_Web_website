defmodule EpinardWeb.Scope do
  @moduledoc """
  OnMount module used in the router to inject the Scope in the assigns.
  """

  @doc "LiveView on_mount callback"
  def on_mount(:default, _params, _session, socket) do
    scope =
      socket.assigns[:current_user]
      |> Epinard.Scope.for_user()
      |> Epinard.Scope.add_user_ip_address(get_ip_address(socket))

    Sentry.Context.set_user_context(%{id: Epinard.Scope.get_current_user_id(scope)})

    {:cont, Phoenix.Component.assign(socket, :scope, scope)}
  end

  defp get_ip_address(socket) do
    x_headers = Phoenix.LiveView.get_connect_info(socket, :x_headers)
    ip_from_headers = if x_headers != nil, do: RemoteIp.from(x_headers), else: nil

    case ip_from_headers do
      nil ->
        peer_data = Phoenix.LiveView.get_connect_info(socket, :peer_data)

        if peer_data != nil and Map.has_key?(peer_data, :address) do
          peer_data.address
        else
          "127.0.0.1"
        end

      ip_address ->
        ip_address
    end
  end
end

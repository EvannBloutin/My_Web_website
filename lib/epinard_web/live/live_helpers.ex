defmodule EpinardWeb.LiveHelpers do
  @moduledoc """
    A collection of helper for values.
  """

  @doc false
  def on_mount(:default, _params, _session, socket) do
    {:cont,
     Phoenix.Component.assign_new(socket, :current_path, fn ->
       case Phoenix.LiveView.get_connect_info(socket, :uri) do
         %URI{path: path} when is_binary(path) ->
           path

         _nil ->
           # Fallback to a default or existing path
           socket.assigns[:path] || "/"
       end
     end)}
  end
end

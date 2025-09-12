defmodule Epinard.Repo do
  @moduledoc """
  The Epinard.Repo module is the main repository module for the Epinard application
  """
  use Ecto.Repo,
    otp_app: :epinard,
    adapter: Ecto.Adapters.SQLite3

  use Ecto.SoftDelete.Repo
end

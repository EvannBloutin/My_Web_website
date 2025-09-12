defmodule Epinard.Seeds do
  @moduledoc """
  This module is responsible for seeding the database with initial data.
  """

  @doc """
  Seed the database with an initial admin user.
  """
  @spec run() :: nil
  def run do
    {:ok, _user} =
      Epinard.Accounts.create_user(%{
        email: "admin@example.com",
        name: "Admin User",
        password: "password",
        group: :bde,
        role: :staff
      })
  end
end

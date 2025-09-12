defmodule Epinard.Partnerships do
  @moduledoc "The Partnerships context."
  import Ecto.Query, warn: false

  alias Epinard.Partnerships.Partnership
  alias Epinard.Repo

  @doc "Creates a new partnership."
  def create_partnership(attrs) do
    %Partnership{}
    |> Partnership.changeset(attrs)
    |> Repo.insert()
  end

  @doc "Updates an existing partnership in the database."
  def update_partnership(partnership, attrs) do
    partnership
    |> Partnership.changeset(attrs)
    |> Repo.update()
  end

  @doc "Returns a changeset for a partnership (for forms)."
  def change_partnership(partnership, attrs \\ %{}) do
    Partnership.changeset(partnership, attrs)
  end

  @doc "Gets a single partnership by ID."
  def get_partnership!(id), do: Repo.get!(Partnership, id)

  @doc "Lists all partnerships."
  def list_partnerships, do: Repo.all(Partnership)

  @doc "Lists partnerships filtered by type."
  def list_partnerships_by_type(nil), do: list_partnerships()
  def list_partnerships_by_type(""), do: list_partnerships()

  def list_partnerships_by_type(type) do
    Partnership
    |> where([p], like(fragment("LOWER(?)", p.type), ^"%#{String.downcase(type)}%"))
    |> Repo.all()
  end

  @doc "Gets all unique partnership types for autocomplete."
  def list_partnership_types do
    Partnership
    |> select([p], p.type)
    |> where([p], not is_nil(p.type) and p.type != "")
    |> distinct(true)
    |> Repo.all()
    |> Enum.sort()
  end

  @doc "Search partnership types for autocomplete."
  def search_partnership_types(term) when is_binary(term) do
    Partnership
    |> select([p], p.type)
    |> where([p], not is_nil(p.type) and p.type != "")
    |> where([p], like(fragment("LOWER(?)", p.type), ^"%#{String.downcase(term)}%"))
    |> distinct(true)
    |> Repo.all()
    |> Enum.sort()
  end

  @doc "Deletes a partnership."
  def delete_partnership(%Partnership{} = partnership) do
    Repo.delete(partnership)
  end
end

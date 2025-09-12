defmodule Epinard.Partners do
  @moduledoc """
  The Partners context.
  """
  alias Epinard.Repo
  alias Epinard.Partnerships.Partnership

  @doc """
  Returns the list of partnerships.
  """
  def list_partnerships do
    Repo.all(Partnership)
  end

  @doc """
  Gets a single partnership.
  """
  def get_partnership!(id) do
    Repo.get!(Partnership, id)
  end

  @doc """
  Creates a partnership.
  """
  def create_partnership(attrs \\ %{}) do
    %Partnership{}
    |> Partnership.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a partnership.
  """
  def update_partnership(%Partnership{} = partnership, attrs) do
    partnership
    |> Partnership.changeset(attrs)
    |> Repo.update()
  end

  @doc "Returns an `%Ecto.Changeset{}` for tracking partnership changes."
  def change_partnership(%Partnership{} = partnership, attrs \\ %{}) do
    Partnership.changeset(partnership, attrs)
  end

  @doc """
  Deletes all images associated with a partnership.
  """

  def delete_partnership_images(%Partnership{logo_url: nil}), do: :ok

  def delete_partnership_images(%Partnership{logo_url: logo_url}) do
    img_file = String.replace_prefix(logo_url, "/uploads/", "")
    file_path = Path.join(["priv/static/uploads", img_file])
    if File.exists?(file_path), do: File.rm(file_path)
    :ok
  end

  @doc """
  Deletes a partnership.
  """
  def delete_partnership(%Partnership{} = partnership) do
    delete_partnership_images(partnership)
    Repo.delete(partnership)
  end
end

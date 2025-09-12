defmodule Epinard.Partnerships.Partnership do
  @moduledoc """
  The Partnership schema.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @doc "The Partnership schema."
  schema "partnerships" do
    field :name, :string
    field :description, :string
    field :website_url, :string
    field :logo_url, :string
    field :promo_code, :string
    field :type, :string

    timestamps()
  end

  @doc "Changeset for partnership creation."
  def changeset(partnership, attrs) do
    partnership
    |> cast(attrs, [:name, :description, :website_url, :logo_url, :promo_code, :type])
    |> validate_required([:name, :description, :website_url])
    |> validate_format(:website_url, ~r/^https?:\/\/[^\s]+$/)
    |> validate_length(:type, min: 1, max: 50)
    |> validate_length(:name, min: 3, max: 100)
    |> validate_length(:description, min: 10)
  end
end

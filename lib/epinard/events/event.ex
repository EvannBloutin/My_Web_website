defmodule Epinard.Events.Event do
  @moduledoc """
  The Event schema.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @doc "Changeset for event creation."
  schema "events" do
    field :name, :string
    field :description, :string
    field :location, :string
    field :starts_at, :utc_datetime
    field :ends_at, :utc_datetime
    field :images, {:array, :string}, default: []
    field :paid, :boolean, default: false
    field :budget, :integer
    field :color, :string
    field :hide, :boolean, default: false

    field :creator_group, Ecto.Enum, values: [:bde, :lnb]
    many_to_many :organizers, Epinard.Accounts.User, join_through: "events_organizers"
    many_to_many :participants, Epinard.Accounts.User, join_through: "events_participants"

    timestamps()
  end

  @doc "Changeset for event creation."
  def changeset(event, attrs) do
    event
    |> cast(attrs, [
      :name,
      :description,
      :location,
      :starts_at,
      :ends_at,
      :images,
      :paid,
      :budget,
      :color,
      :creator_group,
      :hide
    ])
    |> update_change(:paid, &(&1 in [true, "true", 1, "1"]))
    |> validate_required([:name, :description, :location, :starts_at, :ends_at, :creator_group])
    |> validate_inclusion(:creator_group, [:bde, :lnb])
    |> validate_length(:name, min: 3, max: 100)
    |> validate_length(:description, min: 10)
    |> validate_length(:location, min: 3)
    |> validate_change(:images, fn :images, images ->
      if is_list(images), do: [], else: [images: "must be a list of image URLs"]
    end)
    |> validate_number(:budget, greater_than_or_equal_to: 0)
    |> validate_color()
    |> validate_start_end_dates()
  end

  defp validate_start_end_dates(changeset) do
    start_date = get_field(changeset, :starts_at)
    end_date = get_field(changeset, :ends_at)

    cond do
      is_nil(start_date) or is_nil(end_date) ->
        changeset

      DateTime.compare(start_date, end_date) != :lt ->
        add_error(changeset, :ends_at, "must be after the start date")

      true ->
        changeset
    end
  end

  defp validate_color(changeset) do
    color = get_field(changeset, :color)

    if is_nil(color) or color == "" do
      changeset
    else
      if Regex.match?(~r/^#[0-9A-Fa-f]{6}$/, color) do
        changeset
      else
        add_error(changeset, :color, "must be a valid hex color (e.g., #FF5733)")
      end
    end
  end
end

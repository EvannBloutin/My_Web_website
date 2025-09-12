defmodule Epinard.Events do
  @moduledoc """
  The Events context.
  """
  import Ecto.Query, warn: false

  alias Epinard.Events.Event
  alias Epinard.Repo

  @doc """
  Creates a new event.
  """
  def create_event(attrs) do
    %Event{}
    |> Event.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an existing event in the database.
  """
  def update_event(event, attrs) do
    event
    |> Event.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Returns a changeset for an event (for forms).
  """
  def change_event(event, attrs \\ %{}) do
    attrs =
      if Map.get(event, :id) == nil and not Map.has_key?(attrs, "color") and
           not Map.has_key?(attrs, :color) do
        Map.put(attrs, :color, generate_random_color())
      else
        attrs
      end

    Event.changeset(event, attrs)
  end

  defp generate_random_color do
    colors = [
      "#FF5733",
      "#33FF57",
      "#3357FF",
      "#FF33F1",
      "#F1FF33",
      "#33FFF1",
      "#FF8C33",
      "#8C33FF",
      "#33FF8C",
      "#FF3333",
      "#33FF33",
      "#3333FF",
      "#FF6B6B",
      "#4ECDC4",
      "#45B7D1",
      "#96CEB4",
      "#FFEAA7",
      "#DDA0DD",
      "#98D8C8",
      "#F7DC6F",
      "#BB8FCE",
      "#85C1E9",
      "#F8C471",
      "#82E0AA"
    ]

    Enum.random(colors)
  end

  @doc """
  Gets a single event by ID.
  """
  def get_event!(id), do: Repo.get!(Event, id)

  @doc """
  Returns the list of image filenames for an event (array of strings).
  """
  def event_images(%Event{images: images}) when is_list(images), do: images
  def event_images(_), do: []

  @doc """
  Lists all events.
  """
  def list_events, do: Repo.all(Event)

  @doc """
  Delete all images associated with an event.
  """
  def delete_event_images(%Event{images: images}) do
    Enum.each(images, fn img ->
      img_file = String.replace_prefix(img, "/uploads/", "")
      file_path = Path.join(["priv/static/uploads", img_file])
      if File.exists?(file_path), do: File.rm(file_path)
    end)
  end

  @doc """
  Deletes an event.
  """
  def delete_event(%Event{} = event) do
    delete_event_images(event)
    Repo.delete(event)
  end

  @doc """
  Lists events created by a specific group.
  """

  def list_events_by_group(group) when group in [:bde, :lnb] do
    Repo.all(from e in Event, where: e.creator_group == ^group)
  end

  @doc """
  Adds an organizer to an event.
  """
  def add_organizer(event, user) do
    event
    |> Repo.preload(:organizers)
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:organizers, [user | event.organizers])
    |> Repo.update()
  end

  @doc """
  Removes an organizer from an event.
  """
  def remove_organizer(event, user) do
    event
    |> Repo.preload(:organizers)
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:organizers, List.delete(event.organizers, user))
    |> Repo.update()
  end

  @doc """
  Lists organizers of an event.
  """
  def list_organizers(event) do
    event
    |> Repo.preload(:organizers)
    |> Map.get(:organizers)
  end

  @doc """
  Lists participants of an event.
  """
  def list_participants(event) do
    event
    |> Repo.preload(:participants)
    |> Map.get(:participants) || []
  end

  @doc """
  Adds a participant to an event.
  """
  def add_participant(event, user) do
    event
    |> Repo.preload(:participants)
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:participants, [user | event.participants])
    |> Repo.update()
  end

  @doc """
  Removes a participant from an event.
  """
  def remove_participant(event, user) do
    event
    |> Repo.preload(:participants)
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:participants, List.delete(event.participants, user))
    |> Repo.update()
  end

  @doc """
  Ends an event (soft delete).
  """
  def end_event(event) do
    event
    |> Repo.soft_delete()
  end
end

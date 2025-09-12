defmodule Epinard.Repo.Migrations.CreateEvents do
  use Ecto.Migration

  def change do
    create table(:events) do
      add :name, :string, null: false
      add :description, :text, null: false
      add :location, :string, null: false
      add :starts_at, :utc_datetime, null: false
      add :ends_at, :utc_datetime, null: false
      add :images, {:array, :string}, default: []
      add :paid, :boolean, default: false, null: false
      add :budget, :integer
      add :color, :string
      add :hide, :boolean, default: true, null: true
      add :creator_group, :string, null: false
      timestamps()
    end

    create table(:events_organizers) do
      add :event_id, references(:events, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false
    end

    create unique_index(:events_organizers, [:event_id, :user_id])

    create table(:events_participants) do
      add :event_id, references(:events, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false
    end

    create unique_index(:events_participants, [:event_id, :user_id])
  end
end

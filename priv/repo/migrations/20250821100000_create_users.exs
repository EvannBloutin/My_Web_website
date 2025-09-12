defmodule Epinard.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :email, :string, null: false
      add :hashed_password, :string, null: false
      add :confirmed_at, :utc_datetime
      add :role, :string, null: false
      add :group, :string, null: false, default: "none"
      add :name, :string
      add :bde_role, :string
      add :connections_history, :map, default: "[]"
      add :avatar_url, :string
      add :deleted_at, :utc_datetime
      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])
    create index(:users, [:role])
    create index(:users, [:group])
  end
end

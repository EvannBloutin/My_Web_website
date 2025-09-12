defmodule Epinard.Repo.Migrations.AddTypeToPartnerships do
  use Ecto.Migration

  def change do
    alter table(:partnerships) do
      add :type, :string, null: false
    end
  end
end

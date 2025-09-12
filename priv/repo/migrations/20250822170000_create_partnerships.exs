defmodule Epinard.Repo.Migrations.CreatePartnerships do
  use Ecto.Migration

  def change do
    create table(:partnerships) do
      add :name, :string, null: false
      add :description, :text, null: false
      add :website_url, :string, null: false
      add :logo_url, :string

      timestamps()
    end
  end
end

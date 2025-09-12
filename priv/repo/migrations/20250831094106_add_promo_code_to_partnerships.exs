defmodule Epinard.Repo.Migrations.AddPromoCodeToPartnerships do
  use Ecto.Migration

  def change do
    alter table(:partnerships) do
      add :promo_code, :string
    end
  end
end

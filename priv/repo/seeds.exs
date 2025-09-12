# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Epinard.Repo.insert!(%Epinard.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.
if Mix.env() in [:dev] do
  Epinard.Seeds.run()
  IO.puts("Development seed data created successfully!")
end

defmodule Epinard do
  @moduledoc """
  Epinard keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  @doc "Email address domains allowed to access restricted parts of the application"
  @spec allowed_domains() :: list(String.t())
  def allowed_domains do
    ["epinard.io", "epinard.fr", "epinard.com", "epinard.org", "epinard.dev", "localhost"]
  end
end

defmodule EpinardWeb.Emails do
  @moduledoc false

  use Phoenix.View,
    root: "lib/epinard_web",
    namespace: EpinardWeb

  use Phoenix.Component
  use Gettext, backend: EpinardWeb.Gettext

  use Phoenix.VerifiedRoutes,
    endpoint: EpinardWeb.Endpoint,
    router: EpinardWeb.Router,
    statics: EpinardWeb.static_paths()
end

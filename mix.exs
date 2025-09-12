defmodule Epinard.MixProject do
  use Mix.Project

  def project do
    [
      app: :epinard,
      version: "0.1.0",
      elixir: "~> 1.14",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Epinard.Application, []},
      extra_applications: [:logger, :runtime_tools, :finch]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, "~> 1.8.1"},

      # DATABASE
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.10"},
      {:ecto_sqlite3, ">= 0.0.0"},
      {:postgrex, ">= 0.0.0"},
      {:typed_ecto_schema, "~> 0.4.1"},
      {:ecto_soft_delete, "~> 2.0"},

      # Struct Typing
      {:typed_struct, "~> 0.3.0"},

      # Sentry
      {:sentry, "~> 11.0"},

      # Authentication
      {:oauth2, "~> 2.0"},
      {:ueberauth, "~> 0.7"},
      {:guardian, "~> 2.3"},
      {:ueberauth_microsoft, "~> 0.24.0"},
      {:microsoft_graph, "~> 0.2.0"},
      {:bcrypt_elixir, "~> 3.0"},
      {:phoenix_html, "~> 4.1"},
      {:remote_ip, "~> 1.2"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.0"},
      {:phoenix_live_dashboard, "~> 0.8.3"},
      {:esbuild, "~> 0.8", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.2.0", runtime: Mix.env() == :dev},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},

      # HTML parser
      {:floki, ">= 0.30.0"},
      {:lazy_html, ">= 0.0.0", only: :test},
      {:premailex, "~> 0.3.19"},
      {:phoenix_swoosh, "~> 1.2"},
      {:swoosh, "~> 1.5"},
      {:finch, "~> 0.13"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.26"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.2.0"},
      {:bandit, "~> 1.5"},
      {:req, "~> 0.5.6"},
      {:hackney, "~> 1.18"},
      {:timex, "~> 3.7"},

      # Tests and checks
      {:ex_check, "~> 0.16.0", only: [:dev], runtime: false},
      {:credo, ">= 0.0.0", only: [:dev], runtime: false},
      {:dialyxir, ">= 0.0.0", only: [:dev], runtime: false},
      {:doctor, ">= 0.0.0", only: [:dev], runtime: false},
      {:ex_doc, ">= 0.0.0", only: [:dev], runtime: false},
      {:sobelow, ">= 0.0.0", only: [:dev], runtime: false},
      {:mix_audit, ">= 0.0.0", only: [:dev], runtime: false},
      {:a11y_audit, "~> 0.2.2", only: :test},
      {:stream_data, "~> 1.1", only: [:dev, :test]},
      {:propcheck, "~> 1.4", only: [:dev, :test]},
      {:styler, "~> 1.4", only: [:dev, :test], runtime: false}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup", "assets.setup", "assets.build"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"],
      "assets.setup": [
        "cmd npm install --prefix assets",
        "tailwind.install --if-missing",
        "esbuild.install --if-missing"
      ],
      "assets.build": ["tailwind epinard", "esbuild epinard"],
      "assets.deploy": [
        "tailwind epinard --minify",
        "tailwind storybook --minify",
        "esbuild epinard --minify",
        "phx.digest"
      ],
      seeds: ["run priv/repo/seeds.exs"],
      docs: ["docs"],
      i18n: ["gettext.extract --merge"]
    ]
  end
end

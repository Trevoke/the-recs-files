defmodule RecsDb.MixProject do
  use Mix.Project

  def project do
    [
      app: :recs_db,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      escript: [main_module: RecsDb.Main, name: "recs-db"],
      releases: [recs_db: [include_executables_for: []]],
      deps: []
    ]
  end

  def application do
    [extra_applications: [:logger, :inets, :ssl]]
  end
end

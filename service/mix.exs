defmodule RecsService.MixProject do
  use Mix.Project

  def project do
    [
      app: :recs_service,
      version: "0.1.0",
      elixir: "~> 1.19",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      releases: [recs_service: [include_executables_for: []]],
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :inets, :ssl],
      mod: {RecsService.Application, []}
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:boltx, "~> 0.0.6"},
      {:bandit, "~> 1.6"},
      {:plug, "~> 1.16"}
    ]
  end
end

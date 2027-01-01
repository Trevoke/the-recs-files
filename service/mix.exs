defmodule RecsService.MixProject do
  use Mix.Project

  # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: With nvcc on the PATH
  System.put_env(%{"XLA_TARGET" => "cpu", "EXLA_CPU_ONLY" => "1"})

  # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
  Application.put_env(:recs_service, :had_tmp, File.exists?("tmp"))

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
      {:db_connection, "~> 2.10", override: true},
      {:bandit, "~> 1.6"},
      {:plug, "~> 1.16"},
      {:bumblebee, "0.8.0"},
      {:exla, "1.1.0", only: [:dev, :prod]},
      {:xla, "0.12.0", only: [:dev, :prod], runtime: false, override: true}
    ]
  end
end

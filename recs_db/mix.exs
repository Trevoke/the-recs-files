defmodule RecsDb.MixProject do
  use Mix.Project

  def project do
    [
      app: :recs_db,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      # docs/knowledge-base/the-main-function-an-escript-of-mixs-calls-cannot-take-an-argument-that-is-not-utf-8-unless-the-projects-language-is-erlang.org: The main function an escript of Mix's calls cannot take an argument that is not UTF-8, unless the project's language is :erlang
      language: :erlang,
      escript: [main_module: RecsDb.Main, name: "recs-db", embed_elixir: true],
      deps: []
    ]
  end

  def application do
    [extra_applications: [:logger, :inets, :ssl]]
  end
end

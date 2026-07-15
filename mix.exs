defmodule Hailotracking.MixProject do
  use Mix.Project

  def project do
    [
      app: :hailotracking,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:nx_hailo, github: "vittoriabitton/nx_hailo"},
      {:req, "~> 0.5.0"},
      {:http_cookie, "~> 0.9.1"},
      {:plug, "~> 1.0"},
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}
    ]
  end
end

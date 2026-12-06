defmodule FormalLanguage.MixProject do
  use Mix.Project

  def project do
    [
      app: :formal_language,
      version: "0.1.0",
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      # library in lib/, chapters in src/ (one folder per question)
      elixirc_paths: elixirc_paths(Mix.env()),
      # each question's test sits next to its solution
      test_paths: ["test", "src"],
      test_ignore_filters: [&String.ends_with?(&1, [".ex", ".md"])],
      deps: deps()
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "src", "test/support"]
  defp elixirc_paths(_), do: ["lib", "src"]

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}
    ]
  end
end

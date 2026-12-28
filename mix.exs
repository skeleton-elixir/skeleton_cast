defmodule SkeletonCast.MixProject do
  use Mix.Project

  @version "1.0.0"
  @url "https://github.com/skeleton-elixir/skeleton_cast"
  @maintainers [
    "Diego Nogueira",
    "Jhonathas Matos"
  ]

  def project do
    [
      name: "SkeletonCast",
      app: :skeleton_cast,
      version: @version,
      elixir: "~> 1.10",
      elixirc_paths: elixirc_paths(Mix.env()),
      package: package(),
      source_url: @url,
      maintainers: @maintainers,
      description: "Elixir structure",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      docs: docs()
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
      {:ecto, "~> 3.0"},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false}
    ]
  end

  # ExDoc configuration (`mix docs`).
  defp docs do
    [
      main: "readme",
      extras: [
        "README.md",
        "CHANGELOG.md",
        {"README.pt-BR.md", title: "SkeletonCast (Português)"},
        {"CHANGELOG.pt-BR.md", title: "Changelog (Português)"}
      ],
      source_ref: "master"
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp package do
    [
      maintainers: @maintainers,
      licenses: ["MIT"],
      links: %{github: @url},
      files:
        ~w(lib skills) ++
          ~w(CHANGELOG.md CHANGELOG.pt-BR.md LICENSE mix.exs README.md README.pt-BR.md)
    ]
  end
end

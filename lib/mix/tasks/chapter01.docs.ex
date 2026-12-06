defmodule Mix.Tasks.Chapter01.Docs do
  @shortdoc "Refreshes the generated parts of the src/chapter01 READMEs"
  @moduledoc """
  Refreshes the generated sections of the Chapter 1 READMEs.

  Every README has a hand-written part and, below the marker line
  `#{Chapter01.Question.marker()}`, a generated part. This task rewrites only
  the generated part:

    * `src/chapter01/questionNN/README.md` — Mermaid state diagrams for every
      machine in the module's `diagrams/0`, and links to the code and tests;
    * `src/chapter01/README.md` — the table of questions.

      mix chapter01.docs
  """
  use Mix.Task

  @impl Mix.Task
  def run(_args) do
    Mix.Task.run("compile")

    rows =
      for mod <- Chapter01.questions() do
        Code.ensure_loaded!(mod)
        dir = Chapter01.dir(mod)
        readme = Path.join(dir, "README.md")
        hand = hand_written(readme)
        write(readme, hand, generated(mod, dir))
        {Path.basename(dir), title(hand)}
      end

    index = "src/chapter01/README.md"
    write(index, hand_written(index), table(rows))
    Mix.shell().info("Refreshed #{length(rows) + 1} READMEs under src/chapter01/")
  end

  defp write(path, hand, generated),
    do:
      File.write!(path, Enum.join([hand, Chapter01.Question.marker(), generated], "\n\n") <> "\n")

  defp hand_written(path) do
    path
    |> File.read!()
    |> String.split(Chapter01.Question.marker())
    |> hd()
    |> String.trim_trailing()
  end

  defp generated(mod, dir) do
    name = Path.basename(dir)

    diagrams =
      for {caption, machine} <- mod.diagrams() do
        "#### #{caption}\n\n" <> FormalLanguage.Diagram.markdown(machine)
      end

    files =
      "**Code:** [`#{name}.ex`](#{name}.ex) · **Tests:** [`#{name}_test.exs`](#{name}_test.exs)" <>
        " · [↑ Chapter 1](../README.md)"

    case diagrams do
      [] -> files
      _ -> "## State diagrams\n\n" <> Enum.join(diagrams, "\n\n") <> "\n\n" <> files
    end
  end

  # "# Exercise 1.N — topic" → {"Exercise 1.N", "topic"}
  defp title(doc) do
    [number, topic] =
      doc
      |> String.split("\n")
      |> hd()
      |> String.trim_leading("# ")
      |> String.split(" — ", parts: 2)

    {number, topic}
  end

  defp table(rows) do
    lines =
      for {folder, {number, topic}} <- rows,
          do:
            "| [#{number}](#{folder}/README.md) | #{String.replace(topic, "|", "\\|")} | [`#{folder}/`](#{folder}/) |"

    Enum.join(
      ["## Questions", "", "| exercise | topic | folder |", "|---|---|---|" | lines],
      "\n"
    )
  end
end

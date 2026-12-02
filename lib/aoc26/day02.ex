defmodule Aoc26.Day02 do
  @moduledoc "https://adventofcode.com/2026/day/2"

  require Aoc

  @path String.codepoints("oygbvr")
  @full_path @path |> List.duplicate(10_000) |> List.flatten()

  @order @path
         |> Enum.with_index()
         |> Map.new()

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day02.part1("input.txt")
    3963
  """
  def part1(file_path) do
    file_path
    |> Aoc.get_input()
    |> String.codepoints()
    |> program()
  end

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day02.part2("input.txt")
    6427
  """
  def part2(file_path) do
    file_path
    |> Aoc.get_input()
    |> String.codepoints()
    |> Enum.sort_by(&Map.get(@order, &1), :desc)
    |> program()
  end

  defp program(instructions, [color | colors] \\ @full_path, cnt \\ 0) do
    cond do
      Enum.empty?(instructions) -> cnt
      color == hd(instructions) -> instructions |> tl() |> program(colors, cnt + 1)
      :else -> program(instructions, colors, cnt + 1)
    end
  end
end

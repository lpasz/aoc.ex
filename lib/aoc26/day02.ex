defmodule Aoc26.Day02 do
  @moduledoc "https://adventofcode.com/2026/day/2"

  require Aoc

  @colors "oygbvr" |> String.codepoints() |> Enum.with_index()
  @path Map.new(@colors, fn {k, v} -> {v, k} end)
  @order Map.new(@colors)

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day02.part1("input.txt")
    3963
  """
  def part1(file_path) do
    file_path |> Aoc.get_input() |> String.codepoints() |> program()
  end

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day02.part2("input.txt")
    6427
  """
  def part2(file_path) do
    file_path |> Aoc.get_input() |> String.codepoints() |> Enum.sort_by(&Map.fetch!(@order, &1), :desc) |> program()
  end

  defp color(n) do
    Map.fetch!(@path, rem(n, 6))
  end

  defp program(instructions, cnt \\ 0) do
    cond do
      Enum.empty?(instructions) -> cnt
      color(cnt) == hd(instructions) -> instructions |> tl() |> program(cnt + 1)
      :else -> program(instructions, cnt + 1)
    end
  end
end

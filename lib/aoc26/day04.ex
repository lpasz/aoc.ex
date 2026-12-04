defmodule Aoc26.Day04 do
  @moduledoc "https://adventofcode.com/2026/day/4"

  require Aoc

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day04.part1("example.txt")
    16
    iex> Aoc26.Day04.part1("input.txt")
    7862
  """
  def part1(file_path) do
    file_path
    |> Aoc.get_input()
    |> String.split("\n", trim: true)
    |> Enum.map(&smallest_instruction/1)
    |> Enum.sum()
  end

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day04.part2("example2.txt")
    16
    iex> Aoc26.Day04.part2("input.txt")
    1749
  """
  def part2(file_path) do
    file_path
    |> Aoc.get_input()
    |> String.split("\n", trim: true)
    |> Enum.join()
    |> smallest_instruction()
  end

  defp known(line) do
    line
    |> String.codepoints()
    |> Enum.with_index(fn color, pos -> {pos, color} end)
    |> Enum.reject(fn {_pos, color} -> color == "?" end)
  end

  defp fit?(known, n) do
    known
    |> Enum.group_by(fn {pos, _color} -> rem(pos, n) end, fn {_pos, color} -> color end)
    |> Enum.all?(fn {_idx, colors} -> colors |> Enum.uniq() |> Aoc.one?() end)
  end

  defp smallest_instruction(line) do
    known = known(line)

    Enum.find(1..String.length(line), &fit?(known, &1))
  end
end

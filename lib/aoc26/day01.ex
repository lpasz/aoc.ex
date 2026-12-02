defmodule Aoc26.Day01 do
  @moduledoc "https://adventofcode.com/2026/day/1"

  require Aoc

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day01.part1("example.txt")
    186276
    iex> Aoc26.Day01.part1("input.txt")
    112105312
  """
  def part1(file_path) do
    file_path
    |> Aoc.get_input()
    |> Aoc.extract_numbers()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_k, v} -> v end, :desc)
    |> Enum.take(3)
    |> Enum.map(fn {k, _v} -> k end)
    |> Enum.product()
  end

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day01.part2("example.txt")
    193050
    iex> Aoc26.Day01.part2("input.txt")
    142554384
  """
  def part2(file_path) do
    file_path
    |> Aoc.get_input()
    |> Aoc.extract_numbers()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_k, v} -> v end, :asc)
    |> Enum.take(3)
    |> Enum.map(fn {k, _v} -> k end)
    |> Enum.product()
  end
end

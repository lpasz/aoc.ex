defmodule Aoc26.Day03 do
  @moduledoc "https://adventofcode.com/2026/day/3"

  require Aoc

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day03.part1("input.txt")
    359
  """
  def part1(file_path) do
    file_path
    |> Aoc.get_input()
    |> Aoc.parse_matrix_map()
    |> Enum.filter(fn {_, v} -> v == "#" end)
    |> MapSet.new(fn {k, _} -> k end)
    |> squares(fn {x1, _}, {x2, _} -> x1 == x2 end)
    |> MapSet.new()
    |> Enum.count()
  end

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day03.part2("input.txt")
    1945
  """
  def part2(file_path) do
    file_path
    |> Aoc.get_input()
    |> Aoc.parse_matrix_map()
    |> Enum.filter(fn {_, v} -> v == "#" end)
    |> MapSet.new(fn {k, _} -> k end)
    |> squares()
    |> MapSet.new()
    |> Enum.count()
  end

  defp find_missing_points(p, q) do
    vector = p |> Aoc.delta(q) |> Aoc.rotate_90()

    [Aoc.sum(p, vector), Aoc.sum(q, vector)]
  end

  def squares(points, pred \\ fn _, _ -> true end) do
    for p <- points,
        q <- points,
        p != q,
        pred.(p, q),
        [r, s] = find_missing_points(p, q),
        r in points,
        s in points,
        do: MapSet.new([p, q, r, s])
  end
end

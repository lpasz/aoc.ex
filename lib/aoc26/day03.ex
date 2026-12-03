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
    |> parse()
    |> squares(fn {x1, _}, {x2, _} -> x1 == x2 end)
    |> MapSet.size()
  end

  @doc ~S"""
  ## Examples
    iex> Aoc26.Day03.part2("input.txt")
    1945
  """
  def part2(file_path) do
    file_path
    |> parse()
    |> squares(fn _, _ -> true end)
    |> MapSet.size()
  end

  defp parse(file_path) do
    file_path
    |> Aoc.get_input()
    |> Aoc.parse_matrix_map()
    |> Enum.filter(fn {_, v} -> v == "#" end)
    |> MapSet.new(fn {k, _} -> k end)
  end

  defp find_missing_points(p, q) do
    vector = Aoc.vector(p, q)
    rotate = Aoc.rotate_90(vector)

    [Aoc.sum(p, rotate), Aoc.sum(q, rotate)]
  end

  def squares(points, pred) do
    for p <- points,
        q <- points,
        p != q,
        pred.(p, q),
        [r, s] = find_missing_points(p, q),
        r in points,
        s in points,
        into: MapSet.new(),
        do: MapSet.new([p, q, r, s])
  end
end

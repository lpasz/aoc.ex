defmodule Aoc do
  @moduledoc false

  import Bitwise

  def two_parts_input(file_path) do
    [a, b] =
      file_path
      |> File.read!()
      |> String.trim()
      |> String.split("\n\n")

    {a, b}
  end

  def keep(list, fun) do
    Enum.flat_map(list, fn itm ->
      case fun.(itm) do
        false -> []
        nil -> []
        other -> [other]
      end
    end)
  end

  def print_matrix(mtx) do
    {xmax, ymax} =
      mtx
      |> Map.keys()
      |> Enum.reduce({0, 0}, fn {x, y}, {mx, my} -> {max(mx, x), max(my, y)} end)

    for_result =
      for y <- 0..ymax do
        for_result =
          for x <- 0..xmax do
            Map.fetch!(mtx, {x, y})
          end

        Enum.join(for_result, "")
      end

    IO.puts("\n----------------------------\n")
    IO.puts(Enum.join(for_result, "\n"))
    IO.puts("\n----------------------------\n")
  end

  def extract_positive_numbers(input) do
    ~r"\d+"
    |> Regex.scan(input)
    |> List.flatten()
    |> Enum.map(&String.to_integer/1)
  end

  def extract_numbers(input) do
    ~r"[-]?\d+"
    |> Regex.scan(input)
    |> List.flatten()
    |> Enum.map(&String.to_integer/1)
  end

  @doc """
  We are using the polygon version.
  See more: https://en.wikipedia.org/wiki/Shoelace_formula
  """
  def shoelace(polygon_points) do
    polygon_points
    |> Enum.chunk_every(2, 1, :dicard)
    |> Enum.map(fn [[x1, y1], [x2, y2]] -> (y1 + y2) * (x1 - x2) end)
    |> Enum.sum()
    |> div(2)
    |> abs()
  end

  @doc """
  Normaly used to find the area, since we found the area with shoelace, we are using it to get the number of internal points.
  See more: https://en.wikipedia.org/wiki/Pick%27s_theorem
  """
  def pick_theorem_internal_points(area, polygon_points_count) do
    area - (div(polygon_points_count, 2) - 1)
  end

  def line_intersection(line1, line2) do
    div = line2.slope - line1.slope

    if div == 0 do
      nil
    else
      x = (line1.offset - line2.offset) / div
      y = line1.slope * x + line1.offset
      {x, y}
    end
  end

  def compute_line({x1, y1}, {x2, y2}) do
    if not (x2 - x1 == 0) do
      m = (y2 - y1) / (x2 - x1)

      %{slope: m, offset: y1 - m * x1}
    end
  end

  def compute_point_for_x({x1, y1}, slope, x) do
    {x, slope * (x - x1) * y1}
  end

  def numbers_per_line(string) do
    string
    |> String.split("\n")
    |> Enum.map(&Regex.scan(~r/\d+/, &1))
    |> Enum.map(&List.flatten/1)
    |> Enum.map(&to_int/1)
  end

  def parse_matrix(text, fun \\ & &1) do
    text
    |> String.trim()
    |> String.split("\n")
    |> Enum.map(&String.split/1)
    |> Enum.map(&Enum.map(&1, fun))
  end

  def parse_matrix_map(
        text,
        splitter \\ &String.codepoints/1,
        fun \\ &Function.identity/1,
        reject_values? \\ fn _ -> false end
      ) do
    text
    |> String.split("\n")
    |> Enum.map(splitter)
    |> Enum.with_index()
    |> Enum.flat_map(fn {values, y} ->
      values
      |> Enum.with_index()
      |> Enum.map(fn {value, x} -> {{x, y}, fun.(value)} end)
    end)
    |> Enum.reject(fn {_, value} -> reject_values?.(value) end)
    |> Map.new()
  end

  def max_matrix(mtx) do
    [x, y] =
      mtx
      |> Map.keys()
      |> Enum.reduce(fn [x, y], acc ->
        if acc == nil do
          [xx, yy] = acc
          [max(x, xx), max(y, yy)]
        else
          [x, y]
        end
      end)

    {x, y}
  end

  defmacro left ~> right do
    Macro.pipe(left, right, 1)
  end

  defmacro left ~>> right do
    Macro.pipe(left, right, 2)
  end

  def to_int(string) when is_binary(string) do
    String.to_integer(string)
  end

  def to_int(list) when is_list(list) do
    Enum.map(list, &String.to_integer/1)
  end

  def alphabet do
    String.codepoints("abcdefghijklmnopqrstuvwxyz")
  end

  def around(point) do
    [
      up(point),
      down(point),
      left(point),
      right(point),
      point |> up() |> left(),
      point |> up() |> right(),
      point |> down() |> left(),
      point |> down() |> right()
    ]
  end

  def up({x, y}, n \\ 1), do: {x, y - n}
  def down({x, y}, n \\ 1), do: {x, y + n}
  def left({x, y}, n \\ 1), do: {x - n, y}
  def right({x, y}, n \\ 1), do: {x + n, y}

  @directions ~w|^ v < >|a

  def move(point, move, n \\ 1) do
    case move do
      :^ -> up(point, n)
      :v -> down(point, n)
      :< -> left(point, n)
      :> -> up(point, n)
    end
  end

  def up_down_left_right(point) do
    Enum.map(@directions, &move(point, &1))
  end

  def cross(point, n) when n >= 1 do
    range = Range.new(1, n)

    [
      Enum.map(range, &up(point, &1)),
      Enum.map(range, &down(point, &1)),
      Enum.map(range, &left(point, &1)),
      Enum.map(range, &right(point, &1))
    ]
  end

  def diagonals(point) do
    [
      point |> up() |> left(),
      point |> up() |> right(),
      point |> down() |> left(),
      point |> down() |> right()
    ]
  end

  def x(point, n) when n >= 1 do
    range = Range.new(1, n)

    [
      Enum.map(range, &(point |> up(&1) |> left(&1))),
      Enum.map(range, &(point |> up(&1) |> right(&1))),
      Enum.map(range, &(point |> down(&1) |> left(&1))),
      Enum.map(range, &(point |> down(&1) |> right(&1)))
    ]
  end

  def transpose(list) do
    Enum.zip_with(list, & &1)
  end

  def euclidean_distance({x1, y1}, {x2, y2}) do
    abs(x2 - x1) + abs(y2 - y1)
  end

  def euclidean_distance({x1, y1, z1}, {x2, y2, z2}) do
    x = x1 - x2
    y = y1 - y2
    z = z1 - z2

    :math.sqrt(x ** 2 + y ** 2 + z ** 2)
  end

  @type vector :: {number(), number()}

  @spec vector(point(), point()) :: vector()
  def vector({px, py}, {qx, qy}) do
    {qx - px, qy - py}
  end

  @spec rotate_90(vector()) :: vector()
  def rotate_90({x, y}) do
    {-y, x}
  end

  @spec sum(point(), vector()) :: point()
  def sum({px, py}, {qx, qy}) do
    {px + qx, py + qy}
  end

  def digits_to_number(digits) do
    Enum.reduce(digits, 0, fn d, acc -> acc * 10 + d end)
  end

  def flatten_once(list) do
    Enum.flat_map(list, &Function.identity/1)
  end

  @doc """
  Constructs the full, absolute path to an asset file based on the calling module's name.

  ## Examples
      # If called from Aoc25.Day01
      Aoc.input_path("input.txt")
      # => "assets/aoc25/day01/input.txt"
  """
  defmacro get_input(file) do
    module = __CALLER__.module

    quote do
      # Get the calling module's name (e.g., Aoc25.Day01)

      # Extract the year suffix (YY) and day (DD) from the module name
      # Elixir.Aoc25.Day01 -> ["Aoc", "25", "Day", "01"]
      parts =
        unquote(module)
        |> Atom.to_string()
        |> String.split(["Elixir", "Aoc", ".", "Day"], trim: true)

      case parts do
        [y_suffix, d_pad] ->
          # Construct the asset directory path: "assets/aocYY/dayDD"
          dir = Path.join(["assets", "aoc#{y_suffix}", "day#{d_pad}"])
          path = Path.join(dir, unquote(file))
          File.read!(path)

        _ ->
          raise "Aoc.input_path/1 must be called from a module with name pattern AocYY.DayDD, got: #{unquote(module)}"
      end
    end
  end

  @doc """
  Stores example input for an Advent of Code day file.

  This macro captures the file path and line number from the call site
  using __CALLER__, which is only safe to access inside the defmacro body.
  """
  defmacro put_example(example_input, file_name \\ "example.txt") do
    # Capture __CALLER__ data (like file and line) immediately in the macro body.
    module = __CALLER__.module

    # Get the calling module's name (e.g., Aoc25.Day01)

    # Extract the year suffix (YY) and day (DD) from the module name
    # Elixir.Aoc25.Day01 -> ["Aoc", "25", "Day", "01"]
    parts =
      module
      |> Atom.to_string()
      |> String.split(["Elixir", "Aoc", ".", "Day"], trim: true)

    case parts do
      [y_suffix, d_pad] ->
        # Construct the asset directory path: "assets/aocYY/dayDD"
        dir = Path.join(["assets", "aoc#{y_suffix}", "day#{d_pad}"])
        path = Path.join(dir, file_name)
        inputs_dir = Path.dirname(dir)
        File.mkdir_p!(inputs_dir)
        File.write!(path, String.trim(example_input))

      _ ->
        raise "Aoc.put_example/1 must be called from a module with name pattern AocYY.DayDD, got: #{module}"
    end

    quote do
      IO.puts("example file created!")
      :ok
    end
  end

  @type point :: {float(), float()}
  @type line_segment :: {point(), point()}
  @doc """
  Given two line segments, checks if they cross or touch each other.

  Parallel
   A-------B
   C-------D

  Cross (proper intersection):


   A       B
    \     /
     \   /
      \ /
       X
      / \
     /   \
    C     D


  Touch (intersect at the start/end only):

        A
       /
      /
   (B/D)---C

  No intersection

        A
       /
      /
     B      D-----C

  """
  @spec intersect_at_point(line_segment(), line_segment()) ::
          {:touch, point()}
          | {:cross, point()}
          | :parallel
          | :no_intersection
  def intersect_at_point({{x1, y1}, {x2, y2}}, {{x3, y3}, {x4, y4}}) do
    dx1 = x2 - x1
    dy1 = y2 - y1
    dx2 = x4 - x3
    dy2 = y4 - y3

    den = dx1 * dy2 - dy1 * dx2

    if den == 0 do
      :parallel
    else
      t = ((x3 - x1) * dy2 - (y3 - y1) * dx2) / den
      u = ((x3 - x1) * dy1 - (y3 - y1) * dx1) / den

      cond do
        t > 0 and t < 1 and u > 0 and u < 1 ->
          {:cross, {x1 + t * dx1, y1 + t * dy1}}

        (t == 0 or t == 1 or u == 0 or u == 1) and (t >= 0 and t <= 1 and u >= 0 and u <= 1) ->
          {:touch, {x1 + t * dx1, y1 + t * dy1}}

        :else ->
          :no_intersection
      end
    end
  end

  @doc """
  In a Non-Cyclic Graph, its a fast way to count the number of paths.

  I do not fully understand why this is so fast.
  """
  def count_paths(graph, from, to) do
    {count, _} = find_path(graph, %{}, from, to)
    count
  end

  defp find_path(outputs, paths, from, to) do
    cond do
      from == to ->
        {1, paths}

      count = Map.get(paths, from) ->
        {count, paths}

      :else ->
        {count, new_paths} =
          outputs
          |> Map.get(from, [])
          |> Enum.reduce({0, paths}, fn next, {acc_count, acc_paths} ->
            {n_count, updated_paths} = find_path(outputs, acc_paths, next, to)
            {acc_count + n_count, updated_paths}
          end)

        {count, Map.put(new_paths, from, count)}
    end
  end

  def to_mask(<<>>, _on), do: 0

  def to_mask(<<c, rest::binary>>, on) do
    to_mask(rest, on) <<< 1 ||| if c in on, do: 1, else: 0
  end

  def masks_to_matrix(rows, w) do
    for row <- rows do
      for i <- (w - 1)..0 do
        row >>> i &&& 1
      end
    end
  end

  def matrix_to_masks(matrix) do
    for row <- matrix do
      Enum.reduce(row, 0, fn bit, acc -> acc <<< 1 ||| bit end)
    end
  end

  def one?(coll), do: Enum.count(coll) == 1
end

defmodule Practice do
  def square(n) do
    n*n
  end

  def maximum(a, b) do
    if (a > b) do
      a
    else
      b
    end
  end

  def divisible?(a,b) do
    if (rem(a,b) == 0) do
      true
    else
      false
    end
  end

  def calculate(op, a, b) do
    cond do
      op == :add -> a+b
      op == :sub -> a-b
      op == :mul -> a * b
      op == :div -> a / b
    end
  end

  def swap(pair) do
    {elem(pair, 1), elem(pair, 0)}
  end

  def distance_squared(point) do
    elem(point, 0) * elem(point, 0) + elem(point, 1) * elem(point, 1)
  end

  def list_length(list) do
    if list == [] do
      0
    else
      (1 + list_length(tl(list)))
    end
  end

  def list_sum(list) do
    if list ==[] do
      0
    else
      (hd(list) + list_sum(tl(list)))
    end
  end

  def list_double(list) do
    Enum.map(list, fn x -> x * 2 end)
  end

  def product(list) do
    Enum.reduce(list, fn x, acc -> acc * x end)
  end

  def sum_even_squares(list) do
    Enum.reduce(list, 0, fn x, acc ->
      if rem(x,2) == 0 do
        acc + (x * x)
      else
        acc
      end
    end)
  end

  def get_age(person) do
    (person.age)
  end

  def birthday(person) do
    %{person | age: person.age + 1}
  end
end

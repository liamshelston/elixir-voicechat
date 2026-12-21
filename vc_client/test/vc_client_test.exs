defmodule VcClientTest do
  use ExUnit.Case
  doctest VcClient

  test "greets the world" do
    assert VcClient.hello() == :world
  end
end

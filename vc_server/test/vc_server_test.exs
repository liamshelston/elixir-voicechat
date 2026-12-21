defmodule VcServerTest do
  use ExUnit.Case
  doctest VcServer

  test "greets the world" do
    assert VcServer.hello() == :world
  end
end

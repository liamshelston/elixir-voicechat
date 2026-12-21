defmodule VcServer.Application do
  use Application

  @impl true
  def start(_type, _args) do
    Task.start(fn ->
      Server.start()
      # Shut down the release cleanly when Server closes
      System.stop(0)
    end)
  end
end

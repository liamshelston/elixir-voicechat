defmodule VcClient.Application do
  use Application

  @impl true
  def start(_type, _args) do
    Task.start(fn ->
      Main.start()
      # Shut down the release cleanly when VoiceSender finishes
      System.stop(0)
    end)
  end
end

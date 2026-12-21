defmodule Receiver do
  def start(socket) do
    player = Port.open(
      {:spawn_executable, System.find_executable("ffplay")},
        [
          :binary,
          args: [
            "-nodisp",
            "-loglevel", "info",
            "-f", "s16le",
            "-sample_rate", "16000",
            "-ch_layout", "mono",
            "-i", "pipe:0",
            "-nostats"
          ]
        ]
    )
    IO.puts("Listening on port 5000")
    listen(socket, player)
  end

  def listen(socket, player) do
    {:ok, {_ip, _port, audio}} = :gen_udp.recv(socket, 0)

    samples = for <<sample::signed-little-16 <- audio>>, do: abs(sample)

    IO.inspect(Enum.max(samples), label: "Peak amplitude")

    Port.command(player, audio)

    listen(socket, player)

  end
end

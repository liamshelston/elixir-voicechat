defmodule Receiver do
  def start(socket) do
    player = Port.open(
      {:spawn_executable, System.find_executable("ffplay")},
        [
          :binary,
          args: [
            "-nodisp",
            "-loglevel", "error",
            "-f", "s16le",
            "-sample_rate", "16000",
            "-ch_layout", "mono",
            "-i", "pipe:0"
          ]
        ]
    )
    IO.puts("Listening on port 5000")
    listen(socket, player)
  end

  def listen(socket) do
    {:ok, {ip, _, data}} = :gen_udp.recv(socket, 0)

    IO.puts("\nFrom #{:inet.ntoa(ip)}: #{data}")
    IO.write("> ")

    Port.command(player, audio)

    listen(socket)
  end
end

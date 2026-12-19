defmodule Receiver do
  def start(socket) do
    IO.puts("Listening on port 5000")
    listen(socket)
  end

  def listen(socket) do
    {:ok, {ip, _, data}} = :gen_udp.recv(socket, 0)

    IO.puts("\nFrom #{:inet.ntoa(ip)}: #{data}")
    IO.write("> ")

    listen(socket)
  end
end

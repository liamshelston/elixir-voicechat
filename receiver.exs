defmodule Receiver do
  def start do
    {:ok, socket} = :gen_udp.open(5000, [:binary, active: false])

    IO.puts("Listening on port 5000")

    listen(socket)
  end

  def listen(socket) do
    {:ok, {ip, port, data}} = :gen_udp.recv(socket, 0)

    IO.puts("From #{:inet.ntoa(ip)}: #{data}")

    listen(socket)
  end
end

Receiver.start()

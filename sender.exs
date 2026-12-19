defmodule Sender do
  def start do
    {:ok, socket} = :gen_udp.open(0, [:binary])

    {:ok, ip} = :inet.parse_address(~c"192.168.1.215")

    sendMsg(socket, ip)
  end

  def sendMsg(socket, ip) do
    message = IO.gets("Enter message: ")
    |> String.trim()

    :gen_udp.send(socket, ip, 5000, message)

    sendMsg(socket, ip)
  end
end

Sender.start()

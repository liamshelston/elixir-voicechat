defmodule Sender do
  def sendMsg(socket, ip, port) do
    message = IO.gets("Enter message: ")
    |> String.trim()

    :gen_udp.send(socket, ip, 5000, message)

    sendMsg(socket, ip, port)
  end
end

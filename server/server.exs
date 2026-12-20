defmodule Server do
  def start do
    [port] = System.argv()
    port = String.to_integer(port)

    {:ok, socket} = :gen_udp.open(port, [:binary, active: false])

    clients = MapSet.new()
    spawn(fn -> listen(socket, clients) end)
  end

  def listen(socket, clients) do
    {ip, port, data} =
      {:ok, {ip, port, data}} = :gen_udp.recv(socket, 0)
      {ip, port, data}
      case data do
        <<0>> ->
          clients = MapSet.put(clients, {ip, port})
          IO.puts("Registering Client at IP: #{ip}")
        <<1>> ->
          :gen_udp.send(socket, ip, port, "ACK")
          IO.puts("Sending handshake to client")
        <<2, audio::binary>> -> # RECEIVED AUDIO BYTES, DISTRIBUTE TO CLIENTS
          distributeVoice(socket, clients, data)
          IO.puts("AUDIO: Audio packet received from #{ip}")
        <<3>> -> clients = MapSet.delete(clients, {ip, port})
        <<4>> -> IO.puts("Connection from: #{ip} MAINTAINING")
        _ -> IO.puts("unknown packet type from: #{ip}")
      end
      listen(socket, clients)
  end

  def distributeVoice(socket, clients, data) do
    Enum.each(clients, fn ip, port ->
      :gen_udp.send(socket, ip, port, data)
    end)
  end
end

defmodule Server do
  def start do
    [port] = System.argv()
    port = String.to_integer(port)

    {:ok, socket} = :gen_udp.open(port, [:binary, active: false])

    clients = MapSet.new()
    listen(socket, clients)
  end

  def listen(socket, clients) do
      {:ok, {ip, port, data}} = :gen_udp.recv(socket, 0)
      clients =
        case data do
          <<0>> ->
            clients = MapSet.put(clients, {ip, port})
            IO.puts("Registering Client at IP: #{:inet.ntoa(ip)}")
            :gen_udp.send(socket, ip, port, <<1>>)
          <<1>> ->
            IO.puts("Sending handshake to client")
            clients
          <<2, audio::binary>> -> # RECEIVED AUDIO BYTES, DISTRIBUTE TO CLIENTS
            distributeVoice(socket, clients, audio)
            IO.puts("AUDIO: Audio packet received from #{:inet.ntoa(ip)}")
            clients
          <<3>> ->
            clients = MapSet.delete(clients, {ip, port})
          <<4>> ->
            IO.puts("Connection from: #{:inet.ntoa(ip)} MAINTAINING")
            clients
          _ ->
            clients
        end
      IO.inspect(clients, label: "Connected clients")
      listen(socket, clients)
  end

  def distributeVoice(socket, clients, data) do
    Enum.each(clients, fn {ip, port} ->
      :gen_udp.send(socket, ip, port, data)
    end)
  end
end

Server.start()

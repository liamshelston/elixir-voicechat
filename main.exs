Code.require_file("sender.exs", __DIR__)
Code.require_file("receiver.exs", __DIR__)

{:ok, socket} = :gen_udp.open(5000, [:binary, active: false]) # receive

input = IO.gets("Enter IP address (blank to wait): ") |> String.trim()

{peer_ip, peer_port} =
  if input == "" do
    # No IP provided, wait for wait for HELLO, send ACK
    {:ok, {peer_ip, peer_port, "HELLO"}} = :gen_udp.recv(socket, 0)

    :gen_udp.send(socket, peer_ip, peer_port, "ACK")

    {peer_ip, peer_port}
  else  # IP provided, parse ip and send HELLO handshake and wait for ACK
    {:ok, ip} = :inet.parse_address(String.to_charlist(input))

    :gen_udp.send(socket, ip, 5000, "HELLO")

    {:ok, {peer_ip, peer_port, "ACK"}} = :gen_udp.recv(socket, 0)

    {peer_ip, peer_port}
  end

{:ok, ip} = :inet.parse_address(String.to_charlist(input)) # parse ip later

spawn(fn -> Receiver.start(socket) end)

Sender.sendMsg(socket, peer_ip, peer_port)

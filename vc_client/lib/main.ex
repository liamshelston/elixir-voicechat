#Code.require_file("voicesender.exs", __DIR__)
#Code.require_file("receiver.exs", __DIR__)

defmodule Main do
    def start do
        {:ok, socket} = :gen_udp.open(5000, [:binary, active: false]) # receive

        input = IO.gets("Enter Server IP address: ") |> String.trim()

        {_server_ip, _server_port} =
            {:ok, ip} = :inet.parse_address(String.to_charlist(input))

            :gen_udp.send(socket, ip, 5000, <<0>>)

            {:ok, {server_ip, server_port, <<1>>}} = :gen_udp.recv(socket, 0)

            {server_ip, server_port}

        spawn(fn -> Receiver.start(socket) end)
        VoiceSender.start(socket, server_ip, server_port)
    end
end

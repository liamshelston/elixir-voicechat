{:ok, socket} = :gen_udp.open(5000, [:binary, active: false])

IO.puts("Listening on port 5000")

{:ok, {ip, port, data}} = :gen_udp.recv(socket, 0)

IO.inspect({ip, port, data})

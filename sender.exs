{:ok, socket} = :gen_udp.open(0, [:binary])

:gen_udp.send(socket, {127, 0, 0, 1}, 5000, "Hello!")

:gen_udp.close(socket)

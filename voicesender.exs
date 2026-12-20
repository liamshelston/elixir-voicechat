defmodule VoiceSender do
  def capture_args do
    case :os.type() do
      {:unix, :darwin} ->
        ["-f", "avfoundation", "-i", ":0"]

      {:win32, _} ->
        ["-f", "dshow", "-i", "audio=Microphone (BlackShark V3 Xbox - Chat)"]
    end
  end

  def start(socket, ip, peer_port) do
    ffmpeg = System.find_executable("ffmpeg")

    port = Port.open({:spawn_executable, ffmpeg}, [
      :binary,
      :exit_status,
      args: capture_args() ++ [
        "-ac", "1",
        "-ar", "16000",
        "-f", "s16le",
        "-flush_packets", "1",
        "pipe:1"
      ]
    ])

    capture(port, socket, ip, peer_port, <<>>)
  end

  def capture(port, socket, ip, peer_port, buffer) do
    receive do
      (^port, {:data, audio}) ->
        remaining = send_frames(
          buffer <> audio, socket, ip, peer_port
        )

        capture(port, socket, ip, peer_port, remaining)

        {^port, {:exit_status, status}} ->
          IO.puts("FFmpeg exited with status #{status}")
    end
  end

  defp send_frames(
    <<frame::binary-size(640), rest::binary>>,
    socket, ip, peer_port
  ) do
    :gen_udp.send(socket, ip, peer_port, frame)

    send_frames(rest, socket, ip, peer_port)
  end

  defp send_frames(buffer, _, _, _) do
    buffer
  end
end

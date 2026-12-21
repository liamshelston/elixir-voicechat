defmodule VoiceSender do
  def default_microphone do
    command = ~S"""
    $id = [Windows.Media.Devices.MediaDevice, Windows.Media.Devices, ContentType=WindowsRuntime]::GetDefaultAudioCaptureId('Default')
    $endpoint = ($id -split '#')[2]
    (Get-PnpDevice -InstanceId "SWD\MMDEVAPI\$endpoint").FriendlyName
    """

    {name, 0} = System.cmd("powershell.exe", [
      "-NoProfile", "-Command", command
    ])

    String.trim(name)
  end

  def capture_args do
    case :os.type() do
      {:unix, :darwin} ->
        ["-f", "avfoundation", "-i", ":default"]

      {:win32, _} ->
        microphone = default_microphone()
        IO.inspect(microphone, label: "Using microphone")
        ["-f", "openal", "-i", microphone]

      {:unix, :linux} ->
        ["-f", "pulse", "-i", "default"]
    end
  end

  def start(socket, ip, server_port) do
    ffmpeg = System.find_executable("ffmpeg")

    args = capture_args() ++ [
      "-ac", "1",
      "-ar", "16000",
      "-f", "s16le",
      "-flush_packets", "1",
      "pipe:1",
      "-nostats"
    ]

    IO.inspect(args, label: "FFmpeg arguments")

    port = Port.open({:spawn_executable, ffmpeg}, [
      :binary,
      :exit_status,
      args: args
    ])

    capture(port, socket, ip, server_port, <<>>)
  end

  def capture(port, socket, ip, server_port, buffer) do
    receive do
      {^port, {:data, audio}} ->
        remaining = send_frames(
          buffer <> audio, socket, ip, server_port
        )
        capture(port, socket, ip, server_port, remaining)

        {^port, {:exit_status, status}} ->
          IO.puts("FFmpeg exited with status #{status}")
    end
  end

  defp send_frames(
    <<frame::binary-size(640), rest::binary>>,
    socket, ip, server_port
  ) do

    samples = for <<sample::signed-little-16 <- frame>>, do: abs(sample)

    IO.inspect(Enum.max(samples), label: "Sending amplitude")

    :gen_udp.send(socket, ip, server_port, <<2, frame::binary>>)

    send_frames(rest, socket, ip, server_port)
  end

  defp send_frames(buffer, _, _, _) do
    buffer
  end
end

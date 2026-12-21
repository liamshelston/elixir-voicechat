# Elixir Voice Chat

A client-server voice chat application written in Elixir. Each client sends microphone audio to a central UDP server, which forwards it to the other connected clients. Everyone joins with the same server address.

## Download

Choose a build from [Releases](https://github.com/liamshelston/elixir-voicechat/releases). Each ZIP includes a launch script. You can run the packaged builds without cloning the repository or compiling Elixir.

| Role | Platform | Download · v0.0.1 | Launcher |
| --- | --- | --- | --- |
| Server | macOS · Apple Silicon (ARM64) | [vc_server_macos_arm64.zip](https://github.com/liamshelston/elixir-voicechat/releases/download/v0.0.1/vc_server_macos_arm64.zip) | `bash start.sh` |
| Client | macOS · Apple Silicon (ARM64) | [vc_client_macos_arm64.zip](https://github.com/liamshelston/elixir-voicechat/releases/download/v0.0.1/vc_client_macos_arm64.zip) | `bash run.sh` |
| Client | Windows · x86-64 | [vc_client_win64x86.zip](https://github.com/liamshelston/elixir-voicechat/releases/download/v0.0.1/vc_client_win64x86.zip) | Run the included Windows launch script |

Extract the entire ZIP. Keep the script alongside the folders it came with and run it **from the directory containing the script**. The launchers use relative paths.

## Start a call

For a two-person call, use one server and two client machines on a ***trusted private network***. Each client needs a microphone, an audio output device, and access to `ffmpeg` and `ffplay` on its `PATH`.

> [!WARNING]
> The microphone starts streaming as soon as the server acknowledges the connection. The current protocol has no authentication or encryption. Keep the server on a trusted network.

### 1. Start the server

On the server device, open a Terminal in the extracted folder and run the launcher.

MacOS/Linux
```sh
bash start.sh
```
Windows
```bat
start.bat
```

Leave the terminal open. The server listens on **UDP port 5000**. Give both participants the server's private IPv4 address, for example `192.168.1.50`.

### 2. Launch each client

- **macOS** — Open Terminal in the folder containing `run.sh` and run `bash run.sh`.
- **Windows** — Open the extracted Windows client folder and run its bundled launch script.

When prompted, enter the server's IPv4 address without the port.

```text
Enter Server IP address: 192.168.1.50
```

Both clients should use the same address. Allow microphone access if prompted.

| Client A | Server | Client B |
| --- | --- | --- |
| `Sending amplitude` rises | `AUDIO: Audio packet received` appears | `Peak amplitude` rises |

## How it works

The client runs capture and playback in separate BEAM processes that share a UDP socket. [VoiceSender](vc_client/lib/voicesender.ex) reads from FFmpeg through an Elixir port. It splits the incoming bytes into complete 20 ms frames.

The [server](vc_server/lib/server.ex) stores registered IP and port pairs in a `MapSet` when a user connects. It removes the audio tag and forwards each frame to clients at other IP addresses. The [receiver](vc_client/lib/receiver.ex) pipes audio bytes directly into FFplay.

## Development

The [client](vc_client/) and [server](vc_server/) are separate Mix projects. To run either from source, use Elixir `~> 1.20` with compatible Erlang/OTP and run `mix run --no-halt` inside the corresponding project directory. Alternatively, the non-compiled script files are also provided under `client_scripts` and `server_scripts`. These can be run with `elixir filename.exs`

## License

[MIT](LICENSE) © 2026 FieldFlash

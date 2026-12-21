# Elixir Voice Chat

A client-server voice chat application written in Elixir. Each client sends microphone audio to a central UDP server, which forwards it to the other connected clients. Everyone joins with the same server address.

**Client A → Server → Client B** &nbsp; · &nbsp; **Client B → Server → Client A**

## Download

Choose a build from [GitHub Releases](https://github.com/liamshelston/elixir-voicechat/releases). Each ZIP includes a launch script. You can run the packaged builds without cloning the repository or compiling Elixir.

| Role | Platform | Download · v0.0.1 | Launcher |
| --- | --- | --- | --- |
| Server | macOS · Apple Silicon (ARM64) | [vc_server_macos_arm64.zip](https://github.com/liamshelston/elixir-voicechat/releases/download/v0.0.1/vc_server_macos_arm64.zip) | `bash start.sh` |
| Client | macOS · Apple Silicon (ARM64) | [vc_client_macos_arm64.zip](https://github.com/liamshelston/elixir-voicechat/releases/download/v0.0.1/vc_client_macos_arm64.zip) | `bash run.sh` |
| Client | Windows · x86-64 | [vc_client_win64x86.zip](https://github.com/liamshelston/elixir-voicechat/releases/download/v0.0.1/vc_client_win64x86.zip) | Run the included Windows launch script |

Extract the entire ZIP. Keep the script alongside the folders it came with and run it **from the directory containing the script**. The launchers use relative paths.

## Start a call

For a two-person call, use one server and two client machines on a trusted private network. The server needs no audio hardware. Each client needs a microphone, an audio output device, and access to `ffmpeg` and `ffplay` on its `PATH`.

> [!WARNING]
> The microphone starts streaming as soon as the server acknowledges the connection. The current protocol has no authentication or encryption. Keep the server on a trusted network.

### 1. Start the server

On the server Mac, open Terminal in the extracted folder containing `start.sh` and run the launcher.

```sh
bash start.sh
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

### 3. Test both directions

Speak into client A's microphone and listen on client B, then switch. The server skips the sender's IP address, so **you won't hear yourself when you're the only client**.

To trace a voice frame, watch the three terminals while someone speaks.

| Client A | Server | Client B |
| --- | --- | --- |
| `Sending amplitude` rises | `AUDIO: Audio packet received` appears | `Peak amplitude` rises |

## How it works

The client runs capture and playback in separate BEAM processes that share a UDP socket. [VoiceSender](vc_client/lib/voicesender.ex) reads raw PCM from FFmpeg through an Elixir port. It splits the incoming bytes into complete 20 ms frames and saves any leftover bytes for the next read.

```mermaid
sequenceDiagram
    participant A as Client A
    participant S as Elixir server
    participant B as Client B
    A->>S: Join
    S-->>A: Acknowledge
    B->>S: Join
    S-->>B: Acknowledge
    A->>S: 1-byte tag + 640 bytes of audio
    S->>B: 640 bytes of audio
    B->>S: 1-byte tag + 640 bytes of audio
    S->>A: 640 bytes of audio
```

The [server](vc_server/lib/server.ex) stores registered IP and port pairs in a `MapSet`. It removes the audio tag and forwards each frame to clients at other IP addresses. The [receiver](vc_client/lib/receiver.ex) pipes the PCM directly into FFplay.

At 16 kHz, each 20 ms frame contains 320 mono samples. Signed 16-bit little-endian PCM uses two bytes per sample, giving **640 bytes per frame** and **256 kbit/s per speaker** before protocol overhead.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| The launcher can't find a file | Extract the full archive and run the script from its own folder. |
| `:eaddrinuse` at startup | The client and server each bind local UDP port 5000. Run them on separate hosts. |
| The client waits after you enter an address | Check the server is running and reachable over UDP 5000. Restart the client to retry the join. |
| Audio goes out but nobody hears it | Check that the server sees different IP addresses for the clients. It skips all recipients sharing the sender's IP. |
| The microphone stays silent | Check the default input and microphone permissions. The macOS client uses AVFoundation. The Windows client looks up the default microphone with PowerShell and opens it through OpenAL. |
| Incoming peaks rise but playback is silent | Check the selected output device and run `ffplay -version` in the same terminal. |

## Development

The [client](vc_client/) and [server](vc_server/) are separate Mix projects. To run either from source, use Elixir `~> 1.20` with compatible Erlang/OTP and run `mix run --no-halt` inside the corresponding project directory.

The server can register multiple clients. Playback currently processes frames in arrival order without mixing simultaneous speakers, so two clients give the clearest audio.

## License

[MIT](LICENSE) © 2026 FieldFlash

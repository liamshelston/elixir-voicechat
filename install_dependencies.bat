@echo off
winget install -e --id Gyan.FFmpeg --exact


curl.exe -fsSO https://elixir-lang.org/install.bat
.\install.bat elixir@1.20.5 otp@29.1
$installs_dir = "$env:USERPROFILE\.elixir-install\installs"
$env:PATH = "$installs_dir\otp\29.1\bin;$env:PATH"
$env:PATH = "$installs_dir\elixir\1.20.5-otp-29\bin;$env:PATH"
iex.bat
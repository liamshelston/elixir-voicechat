#!/bin/bash

echo "Starting Server (default port 5000)"

if [ "$1" == "" ]; then
    elixir ./server/server.exs 5000
else
    elixir ./server/server.exs "$1"
fi
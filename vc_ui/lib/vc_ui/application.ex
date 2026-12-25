defmodule VcUi.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      VcUiWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:vc_ui, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: VcUi.PubSub},
      # Start a worker by calling: VcUi.Worker.start_link(arg)
      # {VcUi.Worker, arg},
      # Start to serve requests, typically the last entry
      VcUiWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: VcUi.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    VcUiWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end

defmodule DanceYourStyle.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      DanceYourStyleWeb.Telemetry,
      DanceYourStyle.Repo,
      {Ecto.Migrator,
       repos: Application.fetch_env!(:dance_your_style, :ecto_repos), skip: skip_migrations?()},
      {DNSCluster, query: Application.get_env(:dance_your_style, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: DanceYourStyle.PubSub},
      DanceYourStyle.EventServer,
      DanceYourStyleWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: DanceYourStyle.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    DanceYourStyleWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  defp skip_migrations?() do
    System.get_env("RELEASE_NAME") == nil
  end
end

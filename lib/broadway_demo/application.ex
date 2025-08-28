defmodule BroadwayDemo.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Broadway パイプラインを監視ツリーに追加
      BroadwayDemo.Pipeline
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: BroadwayDemo.Supervisor]
    Supervisor.start_link(children, opts)
  end
end

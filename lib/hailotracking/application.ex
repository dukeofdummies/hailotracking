defmodule HailoTracking.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Starts a worker by calling: Hailotracking.Worker.start_link(arg)
      # {Hailotracking.Worker, arg}
      {VideoServer, 0},
      {HailoServer, "/priv/yolov8m/yolov8m.hef"},
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: HailoTracking.Supervisor]
    Supervisor.start_link(children, opts)
  end
end

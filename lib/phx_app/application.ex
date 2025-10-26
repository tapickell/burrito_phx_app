defmodule PhxApp.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Start the Telemetry supervisor
      PhxAppWeb.Telemetry,
      # Start the Ecto repository
      PhxApp.Repo,
      # Start the PubSub system
      {Phoenix.PubSub, name: PhxApp.PubSub},
      {Task.Supervisor, name: PhxApp.TaskSupervisor},
      # Start the Endpoint (http/https)
      PhxAppWeb.Endpoint
      # Start a worker by calling: PhxApp.Worker.start_link(arg)
      # {PhxApp.Worker, arg}
      # :poolboy.child_spec(:worker, poolboy_config()),
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PhxApp.Supervisor]
    started = Supervisor.start_link(children, opts)

    Task.Supervisor.start_child(PhxApp.TaskSupervisor, __MODULE__, :migrate, [])
    started
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PhxAppWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  def migrate do
    {:ok, _} = Application.ensure_all_started(:phx_app)

    PhxApp.Migrator.cleanup()
    PhxApp.Migrator.migrate()
  end

  # defp poolboy_config do
  #  [
  #    name: {:local, :worker},
  #    worker_module: PhxApp.UploadWorker,
  #    size: Settings.get_pool_size()
  #  ]
  # end
end

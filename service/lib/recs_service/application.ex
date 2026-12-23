defmodule RecsService.Application do
  use Application

  @impl true
  def start(_type, _args) do
    opts = [strategy: :rest_for_one, name: RecsService.Supervisor]

    if Application.get_env(:recs_service, :start, true),
      do: RecsService.Start.start_link(&RecsService.Service.children/0, opts),
      else: Supervisor.start_link([], opts)
  end
end

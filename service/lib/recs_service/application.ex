defmodule RecsService.Application do
  use Application

  @impl true
  def start(_type, _args) do
    Supervisor.start_link(children(), strategy: :rest_for_one, name: RecsService.Supervisor)
  end

  defp children do
    if Application.get_env(:recs_service, :start, true),
      do: RecsService.Service.children(),
      else: []
  end
end

defmodule RecsService.Application do
  use Application

  alias RecsService.{Service, Start}

  @impl true
  def start(_type, _args) do
    # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
    Start.remove_plugs_folder()

    # BR-263: A running service that cannot come back ends, and says why
    # docs/knowledge-base/a-supervisor-gives-up-only-where-more-than-max-restarts-fall-within-max-seconds-so-a-part-whose-starts-each-fail-slowly-is-started-for-ever.org: A supervisor gives up only where more than max_restarts fall within max_seconds, so a part whose starts each fail slowly is started for ever
    opts = [strategy: :rest_for_one, name: RecsService.Supervisor, max_restarts: 3, max_seconds: 60]

    if Application.get_env(:recs_service, :start, true) do
      with {:ok, service} <- Start.start_link(&Service.children/0, opts) do
        failures = Start.note_failures(service)
        :ok = Service.say_where_it_answers(service)
        {:ok, service, failures}
      end
    else
      Supervisor.start_link([], opts)
    end
  end

  # BR-263: A running service that cannot come back ends, and says why
  @impl true
  def stop([]), do: :ok
  def stop(failures), do: Start.end_if_given_up(failures)
end

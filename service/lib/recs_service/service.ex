defmodule RecsService.Service do
  alias RecsService.Config

  def children do
    address = Config.relate_address()

    relate =
      if Config.run_relate?() do
        [
          {RecsService.RelateProcess,
           bin: Config.relate_bin(), store: Config.store(), port: Config.bolt_port(address)}
        ]
      else
        []
      end

    relate ++
      [
        {RecsService.Relate, address: address},
        {Task, fn -> :ok = RecsService.Schema.ensure(RecsService.Relate) end},
        {RecsService.Writer, conn: RecsService.Relate},
        {Bandit, plug: RecsService.Web, ip: Config.http_ip(), port: Config.http_port()}
      ]
  end
end

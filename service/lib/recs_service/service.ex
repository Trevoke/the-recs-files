defmodule RecsService.Service do
  alias RecsService.Config

  def children do
    [
      {RecsService.RelateProcess, bin: Config.relate_bin(), store: Config.store()},
      {RecsService.Relate, relate: RecsService.RelateProcess},
      RecsService.StoreCheck,
      {RecsService.Writer, conn: RecsService.Relate},
      {Bandit, plug: RecsService.Web, ip: Config.http_ip(), port: Config.http_port()}
    ]
  end
end

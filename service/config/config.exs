import Config

config :recs_service, start: config_env() != :test
if config_env() == :test, do: config(:recs_service, model: nil)
config :logger, level: if(config_env() == :test, do: :warning, else: :info)

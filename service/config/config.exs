import Config

config :recs_service, start: config_env() != :test
config :logger, level: if(config_env() == :test, do: :warning, else: :info)

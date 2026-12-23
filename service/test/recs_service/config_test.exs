defmodule RecsService.ConfigTest do
  use ExUnit.Case, async: false

  alias RecsService.Config

  defp with_env(name, value) do
    before = System.get_env(name)

    on_exit(fn ->
      if before, do: System.put_env(name, before), else: System.delete_env(name)
    end)

    if value, do: System.put_env(name, value), else: System.delete_env(name)
  end

  # UI-137: The reply the service gives when a start fails
  test "an HTTP port that is no whole number from 0 to 65535 raises RECS_PORT is not a port, with its value" do
    for value <- ["", "65536", "-1", "80x", " 80"] do
      with_env("RECS_PORT", value)

      assert_raise ArgumentError, "RECS_PORT is not a port: " <> value, fn -> Config.http_port() end
    end
  end

  # UI-137: The reply the service gives when a start fails
  test "an HTTP host that is empty raises RECS_HOST is not an IP address" do
    with_env("RECS_HOST", "")

    assert_raise ArgumentError, "RECS_HOST is not an IP address: ", fn -> Config.http_ip() end
  end

  # BR-254 §5: RECS_STORE names another folder for the records store
  # UI-137 §2: The reply the service gives when a start fails
  test "a records store that is no absolute path raises RECS_STORE is not an absolute path, with its value" do
    for value <- ["library/store", "./store", "../store", "~/store", " ", " /srv/library/store", "library/store ", "library/store:"] do
      with_env("RECS_STORE", value)

      assert_raise ArgumentError, "RECS_STORE is not an absolute path: " <> value, fn -> Config.store() end
    end
  end

  # BR-254 §4: RECS_STORE names another folder for the records store
  test "an empty RECS_STORE gives what RECS_STORE not set gives" do
    with_env("RECS_STORE", nil)
    unset = Config.store()
    with_env("RECS_STORE", "")

    assert Config.store() == unset, "an empty RECS_STORE is as one not set"
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store that is an absolute path is given as it was given" do
    for value <- ["/srv/library/store", "/srv/library/../store", "/srv/library/store ", "/srv/library/store:"] do
      with_env("RECS_STORE", value)

      assert Config.store() == value, "RECS_STORE #{inspect(value)} is given as it is"
    end
  end

  # UC-231 §4: Start the records service
  test "an HTTP port that reads well is the number it reads as, and 4790 where none is set" do
    for {value, port} <- [{"0", 0}, {"65535", 65535}, {"080", 80}, {"+80", 80}, {nil, 4790}] do
      with_env("RECS_PORT", value)

      assert Config.http_port() == port, "RECS_PORT #{inspect(value)} is port #{port}"
    end
  end

  # UC-231 §4: Start the records service
  test "an HTTP host that reads well is the address it reads as, and 127.0.0.1 where none is set" do
    for {value, ip} <- [{nil, {127, 0, 0, 1}}, {"0.0.0.0", {0, 0, 0, 0}}, {"::1", {0, 0, 0, 0, 0, 0, 0, 1}}] do
      with_env("RECS_HOST", value)

      assert Config.http_ip() == ip, "RECS_HOST #{inspect(value)} is address #{inspect(ip)}"
    end
  end
end

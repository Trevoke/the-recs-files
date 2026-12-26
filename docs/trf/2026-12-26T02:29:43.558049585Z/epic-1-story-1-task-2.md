---
carried-out: c0cf00122ab2a5f25d380587b1c89cf586de12b2
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. The commands are

       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-1-task-2.md
       mkdir -p $P/home $P/tmp $P/out
       elixir=$(cd recs_db && asdf where elixir) erlang=$(cd recs_db && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The test, in recs_db/test/recs_db/main_test.exs, for `ADR-170 §Context: Write the records service in Elixir`; from inference 328. `difference 1 | git apply` adds one test, in which Erlang is told of one path for the certificates, where there is none.

       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index f5d6253..bef556b 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -322,6 +322,13 @@ defmodule RecsDb.MainTest do
              end
            end
        
       +    test "on a machine that holds no certificates of authorities, recs-db asks the service as it does anywhere else" do
       +      none = [{"ERL_FLAGS", "-public_key cacerts_path nowhere"}]
       +
       +      # ADR-170 §Context: Write the records service in Elixir
       +      assert ended(["proposals"], serve_proposals(), RecsDb.TestTmp.dir(), none) == proposals_ended([]), "proposals ends 0, its answer on standard output alone"
       +    end
       +
            test "a service redirecting to an https address that answers with no TLS ends 3, the address as given and why on standard error alone" do
              for flags <- [[], ["--json"]] do
                unsecured = serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")

2. See it fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `(cd recs_db && own_network mix test test/recs_db/main_test.exs)` gives 41 tests, 1 failure, "on a machine that holds no certificates of authorities…".
3. The code, for `ADR-170 §Context: Write the records service in Elixir` and `UI-146: The reply recs-db gives when the service cannot be reached or fails`; from inference 328. `difference 3 | git apply`: http.ex gives httpc its certificates itself, and none where the machine keeps none, so an https address is then trusted by nothing.

       diff --git a/recs_db/lib/recs_db/http.ex b/recs_db/lib/recs_db/http.ex
       index 33bec4e..9e1612e 100644
       --- a/recs_db/lib/recs_db/http.ex
       +++ b/recs_db/lib/recs_db/http.ex
       @@ -8,7 +8,7 @@ defmodule RecsDb.HTTP do
            # docs/knowledge-base/otps-ssl-writes-a-tls-alert-to-standard-output-as-a-notice-unless-its-log-level-is-none.org: OTP's ssl writes a TLS alert to standard output as a notice, unless its log_level is none
            :ok = :logger.set_application_level(:ssl, :none)
            url = String.to_charlist(service <> path)
       -    opts = [timeout: 120_000, connect_timeout: 5_000]
       +    opts = [timeout: 120_000, connect_timeout: 5_000, ssl: ssl()]
        
            request =
              case body do
       @@ -27,4 +27,11 @@ defmodule RecsDb.HTTP do
                {:error, {service, reason}}
            end
          end
       +
       +  # docs/knowledge-base/httpc-looks-for-the-systems-certificates-at-each-request-http-too-and-raises-where-there-are-none-unless-it-is-given-ssl-options.org: httpc looks for the system's certificates at each request, http too, and raises where there are none, unless it is given ssl options
       +  defp ssl do
       +    :httpc.ssl_verify_host_options(true)
       +  rescue
       +    _ -> [verify: :verify_peer, cacerts: []]
       +  end
        end

4. Run the suite after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)` gives 416 tests, 0 failures, with no warning.
5. `git status --short` names the two files of steps 1 and 3, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: the service is asked on a machine that keeps no certificates of authorities (ADR-170)

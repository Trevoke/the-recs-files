---
carried-out: e14b01e0df4ce101855a9c74783db0e2e7c80387
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-model in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first; one P can serve every task of this user story, one after another. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `tools` prints that of task 2 that names the tools, and `suite` that which runs the whole suite. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. The model in ~/.cache/the-recs-files-model/ is read, and never changed. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       tools() { (plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-2.md; block 1); }
       suite() { tools; echo '(cd service && MIX_ENV=test mix compile >$P/out/compile 2>&1)'; (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block 5); }

From here a service started from source has the model. The tests give none to the services they start, or the small one; no step of this task downloads the model.
1. The tools: `tools >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; and `(. $P/env.sh; cd service && mix deps.get --check-locked >$P/out/deps 2>&1 && MIX_ENV=test mix compile >$P/out/compile 2>&1; echo $?)`, which needs the network, gives 0.
2. The tests, for `UC-282 §2, §2g, §2g1, §2g1a, §2h, §2h1: Start the records service`, `UI-158 §14, §15, §16: The reply the service gives when a start fails`, `UI-153: The reply the service gives when it fetches what its binary does not carry`, `ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start`, `BR-283: The service starts only where the memory its model takes is free` and `ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/fetch_test.exs test/recs_service/config_test.exs)` gives 46 tests, 6 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       fetch = 'service/test/recs_service/fetch_test.exs'
       swap(fetch, [
       ('''  alias RecsService.Fetch
       ''', '''  alias RecsService.{Fetch, SmallModel}
       '''),
       ('''      _ -> :gen_tcp.send(socket, "HTTP/1.1 404 Not Found\\r\\ncontent-length: 0\\r\\n\\r\\n")
       ''', '''      "/model/" <> name -> answer_file(socket, Path.join(SmallModel.folder(), name))
             _ -> not_found(socket)
       '''),
       ('''  defp pinned(c, address, sha256 \\\\ nil) do
           %{name: "Lean 9.9.9", ''', '''  defp answer_file(socket, path) do
           case File.read(path) do
             {:ok, held} -> :gen_tcp.send(socket, ["HTTP/1.1 200 OK\\r\\ncontent-length: #{byte_size(held)}\\r\\n\\r\\n", held])
             _ -> not_found(socket)
           end
         end

         defp not_found(socket), do: :gen_tcp.send(socket, "HTTP/1.1 404 Not Found\\r\\ncontent-length: 0\\r\\n\\r\\n")

         defp pinned(c, address, sha256 \\\\ nil) do
           %{name: "Lean 9.9.9", called: "Lean", '''),
       ('''  defp begin_pinning(pinned, home, env \\\\ %{}) do
           starting = """
           Application.put_env(:recs_service, :lean, #{inspect(pinned, limit: :infinity, printable_limit: :infinity)})
       ''', '''  defp begin_pinning(pinned, home, env \\\\ %{}, more \\\\ []) do
           set = for {name, value} <- [{:lean, pinned} | more], do: "Application.put_env(:recs_service, #{inspect(name)}, #{inspect(value, limit: :infinity, printable_limit: :infinity)})\\n"

           starting = """
           #{set}
       '''),
       ('''  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         test "of two first starts''', '''  @fetching_model "the service is fetching F2LLM-v9-1M before it starts: 3450 MB"

         defp meminfo(free, available) do
           file = Path.join(make_folder!("recs-test-meminfo"), "meminfo")
           File.write!(file, "MemTotal:       16384000 kB\\nMemFree:        #{free} kB\\nMemAvailable:   #{available} kB\\nSwapFree:       19000000 kB\\n")
           file
         end

         defp searched(%{http_port: port}), do: http_get(port, "/search?q=loan&nearest=true")

         # UC-282 §2g, §2g1: Start the records service
         # UI-153: The reply the service gives when it fetches what its binary does not carry
         # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
         # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
         test "a first start says of Lean and of the model that it fetches each, puts the model's files whole in a folder named for its version, and searches with it, and the next asks for nothing", c do
           model = SmallModel.pinned(c.at <> "/model/")
           begun = begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{}, model: model)
           assert {:answering, first} = started = await_started(begun)
           assert said(begun) == "#{@fetching}\\n#{@fetching_model}\\n", "a line for each is written to standard error"
           assert searched(first) =~ ~s("nearest":[]), "a search is compared"
           stop_service(started)

           put = Path.join(c.ours, model.folder)
           assert Enum.sort(File.ls!(put)) == ["config.json", "model.safetensors", "tokenizer.json"]
           for {name, _} <- model.files, do: assert(File.read!(Path.join(put, name)) == File.read!(Path.join(SmallModel.folder(), name)), "#{name} is whole")
           assert Enum.sort(File.ls!(c.ours)) == [model.folder, "lean-9.9.9"], "nothing else is left"
           for path <- ["/lean.tar.zst", "/kept.tar.zst", "/model/config.json", "/model/tokenizer.json", "/model/model.safetensors"], do: assert_received({:asked, ^path})

           begun = begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{}, model: model)
           assert {:answering, _} = second = await_started(begun)
           assert said(begun) == "", "the second start says nothing"
           refute_received {:asked, _}, "the second start asks for nothing"
           stop_service(second)
         end

         # UC-282 §2g1a: Start the records service
         # UI-158 §14, §15: The reply the service gives when a start fails
         test "a start that cannot fetch a file of the model, or gets one without its checksum, is refused with that file's address, and leaves nothing of the model", c do
           lean = Path.join(c.ours, "lean-9.9.9/bin/lean")
           File.mkdir_p!(Path.dirname(lean))
           File.write!(lean, @stand_in)
           whole = SmallModel.pinned(c.at <> "/model/")
           [config, {name, _} | others] = whole.files

           for {files, why} <- [
                 {[config, {"gone.json", "0"} | others], "F2LLM-v9-1M could not be fetched from #{c.at}/model/gone.json: 404 Not Found"},
                 {[config, {name, String.duplicate("0", 64)} | others], "F2LLM-v9-1M, fetched from #{c.at}/model/#{name}, does not have the checksum this release carries"}
               ] do
             assert ends_unstarted!(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{}, model: %{whole | files: files})) == "#{@fetching_model}\\n#{@did_not_start}#{why}\\n"
             assert File.ls!(c.ours) == ["lean-9.9.9"], "Lean is left as it was, and nothing of the model"
           end
         end

         # UC-282 §2g1a: Start the records service
         # UI-158 §14: The reply the service gives when a start fails
         test "a start that finds the model's folder holding something else is refused, and leaves the folder as it was", c do
           model = SmallModel.pinned(c.at <> "/model/")
           folder = Path.join(c.ours, model.folder)
           File.mkdir_p!(folder)
           File.write!(Path.join(folder, "notes"), "mine")

           assert ends_unstarted!(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{"RECS_LEAN_BIN" => "/bin/true"}, model: model)) ==
                    "#{@did_not_start}F2LLM-v9-1M could not be fetched from #{c.at}/model/: #{folder} holds something other than F2LLM-v9-1M\\n"

           assert File.ls!(folder) == ["notes"], "the folder is as it was"
         end

         # UC-282 §2h, §2h1: Start the records service
         # UI-158 §16: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start on a machine with less memory free than the service takes at most is refused before it fetches anything, and makes no records store", c do
           store = Path.join(make_folder!("recs-test-store-parent"), "store")
           more = [model: SmallModel.pinned(c.at <> "/model/"), meminfo: meminfo(6_835_000, 5_078_125)]

           # BR-283 §2, §4: The service starts only where the memory its model takes is free
           assert ends_unstarted!(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{"RECS_STORE" => store}, more)) ==
                    "#{@did_not_start}F2LLM-v9-1M needs 7000 MB of memory, and 5200 MB is free; to start it, end other programs\\n"

           refute_received {:asked, _}, "nothing is asked for"
           refute File.exists?(c.ours) or File.exists?(store), "nothing is made"
         end

         # UC-282 §2h: Start the records service
         test "a start goes on where what is free, with what the system can give up, is as much as the service takes at most", c do
           model = SmallModel.pinned("http://127.0.0.1:1/")
           File.mkdir_p!(c.ours)
           File.cp_r!(SmallModel.folder(), Path.join(c.ours, model.folder))
           more = [model: model, meminfo: meminfo(976_563, 6_835_938)]

           # BR-283 §1, §3: The service starts only where the memory its model takes is free
           assert {:answering, _} = service = await_started(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{"RECS_LEAN_BIN" => "/bin/true"}, more))
           stop_service(service)
         end

         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         test "of two first starts'''),
       ])
       swap('service/test/recs_service/config_test.exs', [('''  @file_name "docs/records-store.name"
       ''', '''  # ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B
         # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
         # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
         test "the model is F2LLM-v2-1.7B, at one revision, each of its files with its checksum, in a folder named for it, and one amount of memory is asked for it" do
           set = Application.fetch_env!(:recs_service, :model)
           on_exit(fn -> Application.put_env(:recs_service, :model, set) end)
           Application.delete_env(:recs_service, :model)
           model = Config.model()

           assert model.name == "F2LLM-v2-1.7B" and model.memory == 7_000_000_000
           assert [_, revision] = Regex.run(~r/\\AF2LLM-v2-1\\.7B-([0-9a-f]{40})\\z/, model.folder)
           assert model.address == "https://huggingface.co/codefuse-ai/F2LLM-v2-1.7B/resolve/#{revision}/"
           assert ["config.json", "tokenizer.json", "model.safetensors"] == for({name, <<_::binary-size(64)>>} <- model.files, do: name)
         end

         # BR-283: The service starts only where the memory its model takes is free
         test "the memory that is free is what the machine's system gives as available, in bytes, and none is known where it gives none" do
           on_exit(fn -> Application.delete_env(:recs_service, :meminfo) end)
           file = Path.join(make_folder!("recs-test-meminfo"), "meminfo")
           for {text, free} <- [{"MemFree: 1 kB\\nMemAvailable:    2048 kB\\n", 2_097_152}, {"MemFree: 1 kB\\n", nil}] do
             File.write!(file, text)
             Application.put_env(:recs_service, :meminfo, file)
             assert Config.free_memory() == free
           end
         end

         @file_name "docs/records-store.name"
       ''')])
       swap('service/test/support/relate_case.ex', [('''      "-eval #{quoted(eval)}"
       ''', '''      "-eval #{quoted("application:set_env(recs_service, model, nil), " <> eval)}"
       ''')])

3. The code, for the same records: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 46 tests, 0 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       lib = 'service/lib/recs_service/'

       swap(lib + 'fetch.ex', [
       ('''  def fetch!(%{name: name, address: address} = pinned, folder, opts \\\\ []) do
           # UI-158 §14: The reply the service gives when a start fails
           with {:error, why} <- other_than_lean(folder, pinned.holds), do: not_fetched!(pinned, why)
       ''', '''  def fetch!(%{name: name} = pinned, folder, opts \\\\ []) do
           # UI-158 §14: The reply the service gives when a start fails
           with {:error, why} <- other_than(pinned, folder), do: not_fetched!(name, pinned.address, why)
       '''),
       ('''      {:error, :checksum} ->
               raise ArgumentError, "#{name}, fetched from #{address}, does not have the checksum this release carries"

             {:error, why} ->
               not_fetched!(pinned, why)
           end
       ''', '''      {:error, address, :checksum} ->
               raise ArgumentError, "#{name}, fetched from #{address}, does not have the checksum this release carries"

             {:error, address, why} ->
               not_fetched!(name, address, why)

             {:error, why} ->
               not_fetched!(name, pinned.address, why)
           end
       '''),
       ('''  defp not_fetched!(%{name: name, address: address}, why), do:''', '''  defp not_fetched!(name, address, why), do:'''),
       ('''  defp other_than_lean(folder, holds) do
           with {:ok, [_ | _]} <- File.ls(folder),
                false <- File.regular?(Path.join(folder, holds)) do
             {:error, "#{folder} holds something other than Lean"}
       ''', '''  defp other_than(pinned, folder) do
           with {:ok, [_ | _]} <- File.ls(folder),
                false <- File.regular?(Path.join(folder, pinned.holds)) do
             {:error, "#{folder} holds something other than #{pinned.called}"}
       '''),
       ('''    {packed, unpacked} = {Path.join(part, "packed"), Path.join(part, "unpacked")}

           with {:ok, sha256} <- download(pinned.address, packed, silent_for),
                :ok <- if(sha256 == pinned.sha256, do: :ok, else: {:error, :checksum}),
                :ok <- named(File.mkdir(unpacked), unpacked),
                :ok <- unpack(packed, unpacked),
                :ok <- write_through(unpacked) do
             put(unpacked, folder, pinned.holds)
           end
         end
       ''', '''    fetched = Path.join(part, "unpacked")

           with :ok <- named(File.mkdir(fetched), fetched),
                :ok <- into(fetched, pinned, part, silent_for),
                :ok <- write_through(fetched) do
             put(fetched, folder, pinned.holds)
           end
         end

         defp into(fetched, %{files: files, address: address}, _part, silent_for) do
           folder = Path.join(fetched, "files")

           with :ok <- named(File.mkdir(folder), folder) do
             Enum.reduce_while(files, :ok, fn {name, sha256}, :ok ->
               case checked(address <> name, Path.join(folder, name), sha256, silent_for) do
                 :ok -> {:cont, :ok}
                 refused -> {:halt, refused}
               end
             end)
           end
         end

         defp into(fetched, %{address: address, sha256: sha256}, part, silent_for) do
           packed = Path.join(part, "packed")
           with :ok <- checked(address, packed, sha256, silent_for), do: unpack(packed, fetched)
         end

         defp checked(address, path, sha256, silent_for) do
           case download(address, path, silent_for) do
             {:ok, ^sha256} -> :ok
             {:ok, _} -> {:error, address, :checksum}
             {:error, why} -> {:error, address, why}
           end
         end
       '''),
       ])

       swap(lib + 'config.ex', [
       ('''    name: "Lean 4.37.1",
       ''', '''    name: "Lean 4.37.1",
           called: "Lean",
       '''),
       ('''  def lean_folder, do: Path.expand("~/.local/share/the-recs-files/" <> lean().folder)

         # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
         def model, do: Application.get_env(:recs_service, :model)
       ''', '''  def lean_folder, do: folder(lean())

         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         def folder(pinned), do: Path.expand("~/.local/share/the-recs-files/" <> pinned.folder)

         # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
         # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
         # docs/knowledge-base/f2llm-v2-1-7b-run-from-elixir-gives-the-vectors-pytorch-gives-and-embeds-267-records-in-7-minutes-on-a-processor.org: Bumblebee loads F2LLM-v2-1.7B at a pinned revision, and its vectors are PyTorch's
         @model %{
           name: "F2LLM-v2-1.7B",
           called: "F2LLM-v2-1.7B",
           folder: "F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83",
           holds: "model.safetensors",
           address: "https://huggingface.co/codefuse-ai/F2LLM-v2-1.7B/resolve/c5650fe0573b810008b5fbf79f51ff9bfa1f2e83/",
           files: [
             {"config.json", "79b0fb206d13f9015c211bd1fdcbf7a602954b8bfa98d43e9055c4f3c8fe837e"},
             {"tokenizer.json", "7e295e5bb91a3d35335f92fa4294a6e4e0ab4aa586db853e14312a62135bfddc"},
             {"model.safetensors", "d7b3a59e154c8a8e131d69f020727ba33c73a301abcb9a07e4a39cca7bacd33c"}
           ],
           size: 3_449_584_372,
           memory: 7_000_000_000
         }

         def model, do: Application.get_env(:recs_service, :model, pinned_model())
         def pinned_model, do: @model

         # BR-283: The service starts only where the memory its model takes is free
         def free_memory do
           with {:ok, text} <- File.read(Application.get_env(:recs_service, :meminfo, "/proc/meminfo")),
                [_, kibibytes] <- Regex.run(~r/^MemAvailable: +(\\d+) kB$/m, text) do
             String.to_integer(kibibytes) * 1024
           else
             _ -> nil
           end
         end
       '''),
       ])

       swap(lib + 'service.ex', [
       ('''  alias RecsService.{Config, Fetch, Relate, VectorsSupervisor}

         # UC-282 §2, §2f, §2f1, §2g, §3: Start the records service
       ''', '''  alias RecsService.{Config, Fetch, Model, Relate, VectorsSupervisor}

         # UC-282 §2, §2f, §2f1, §2g, §2h, §3: Start the records service
       '''),
       ('''    held = hold!(place, ip)
           held = if lean_there?(), do: held, else: fetch_lean!(held, place, ip)
       ''', '''    held = hold!(place, ip)
           model = Config.model()
           :ok = enough_memory!(model)
           held = fetch!(lacked(model), held, place, ip)
           model = loaded(model)
       '''),
       ('''[store: store, model: Config.model()]]''', '''[store: store, model: model]]'''),
       ('''    ] ++ vectors(Config.model())
       ''', '''    ] ++ vectors(model)
       '''),
       ('''  defp lean_there? do
           Config.lean_set?() or (Fetch.remove_left(Config.lean_folder()) == :ok and File.regular?(Config.lean_bin()))
         end

         # UC-282 §2g, §2g1: Start the records service
         defp fetch_lean!(held, place, ip) do
           :ok = :gen_tcp.close(held)
           :ok = Fetch.fetch!(Config.lean(), Config.lean_folder())
           hold!(place, ip)
         end
       ''', '''  # UC-282 §2h, §2h1: Start the records service
         # UI-158 §16: The reply the service gives when a start fails
         defp enough_memory!(%{memory: needed, name: name}) do
           free = Config.free_memory()

           if free && free < needed do
             raise ArgumentError, "#{name} needs #{div(needed, 1_000_000)} MB of memory, and #{div(free, 1_000_000)} MB is free; to start it, end other programs"
           end

           :ok
         end

         defp enough_memory!(_), do: :ok

         defp lacked(model) do
           pinned = if(Config.lean_set?(), do: [], else: [Config.lean()]) ++ if(match?(%{files: _}, model), do: [model], else: [])
           if pinned != [], do: :ok = Fetch.remove_left(Config.folder(hd(pinned)))
           Enum.reject(pinned, &File.regular?(Path.join(Config.folder(&1), &1.holds)))
         end

         # UC-282 §2g, §2g1: Start the records service
         defp fetch!([], held, _place, _ip), do: held

         defp fetch!(lacked, held, place, ip) do
           :ok = :gen_tcp.close(held)
           for pinned <- lacked, do: :ok = Fetch.fetch!(pinned, Config.folder(pinned))
           hold!(place, ip)
         end

         # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
         defp loaded(%{files: _} = model), do: Model.load!(model, Config.folder(model))
         defp loaded(model), do: model
       '''),
       ])
       swap('service/config/config.exs', [('''config :recs_service, start: config_env() != :test
       ''', '''config :recs_service, start: config_env() != :test
       if config_env() == :test, do: config(:recs_service, model: nil)
       ''')])

4. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `suite >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "856 tests, 0 failures (6 excluded)", in some five to ten minutes; where a merge brought more tests, more. Run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, or keep it for the next task.

       git diff --name-only -z -- service | xargs -0 git commit -q -m "service: its start sees that the memory is free, fetches F2LLM-v2-1.7B, and searches with it (ADR-216, BR-283, UC-282, UI-158)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --

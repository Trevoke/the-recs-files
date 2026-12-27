---
carried-out: aa072210976ab8f6d9cbe36f17f3c689ae0298cc
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-model in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first; one P can serve every task of this user story, one after another. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `tools` prints that of task 2 that names the tools, and `suite` that which runs the whole suite. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. The model in ~/.cache/the-recs-files-model/ is read, and never changed. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       tools() { (plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-2.md; block 1); }
       suite() { tools; echo '(cd service && MIX_ENV=test mix compile >$P/out/compile 2>&1)'; (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block 5); }

A model is read from a folder by Bumblebee, on EXLA where the service has it, in dev and prod, and on Nx's own evaluator where it has not, in test: so the suite never compiles EXLA. Nothing of the service uses it before task 4.
1. The tools: `tools >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there. The libraries it has not yet are fetched in step 3.
2. The tests, with the small model they read, for `ADR-218 §Decision, §Consequences: Read each text in pieces of up to 256 tokens to make its vector`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/model_test.exs)` gives 5 tests, 0 failures, 5 invalid, as Bumblebee is not there.

       import json, struct
       from pathlib import Path

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       # a Qwen3 of one block and 8 numbers to a vector, whose tokens are letters
       small = Path('service/test/support/small_model')
       small.mkdir()
       special = ['[UNK]', '<|endoftext|>', '<|im_end|>']
       tokens = special + ['\n', ' '] + [chr(n) for n in range(ord('a'), ord('z') + 1)]
       config = dict(architectures=['Qwen3Model'], model_type='qwen3', attention_bias=False, attention_dropout=0.0, bos_token_id=1, eos_token_id=2, head_dim=4, hidden_act='silu', hidden_size=8,
                     initializer_range=0.02, intermediate_size=16, max_position_embeddings=512, max_window_layers=1, num_attention_heads=2, num_hidden_layers=1, num_key_value_heads=1,
                     rms_norm_eps=1e-6, rope_scaling=None, rope_theta=1000000, sliding_window=None, tie_word_embeddings=True, torch_dtype='float32', use_cache=False,
                     use_sliding_window=False, vocab_size=len(tokens))
       ending = {'id': '<|im_end|>', 'type_id': 0}
       tokenizer = dict(version='1.0', truncation=None, padding=None,
                        added_tokens=[dict(id=i, content=t, single_word=False, lstrip=False, rstrip=False, normalized=False, special=True) for i, t in enumerate(special)],
                        normalizer={'type': 'Lowercase'}, pre_tokenizer={'type': 'Split', 'pattern': {'Regex': '[\\s\\S]'}, 'behavior': 'Isolated', 'invert': False},
                        post_processor={'type': 'TemplateProcessing', 'single': [{'Sequence': {'id': 'A', 'type_id': 0}}, {'SpecialToken': ending}],
                                        'pair': [{'Sequence': {'id': 'A', 'type_id': 0}}, {'Sequence': {'id': 'B', 'type_id': 0}}],
                                        'special_tokens': {'<|im_end|>': {'id': '<|im_end|>', 'ids': [2], 'tokens': ['<|im_end|>']}}},
                        decoder=None, model={'type': 'WordLevel', 'vocab': {t: i for i, t in enumerate(tokens)}, 'unk_token': '[UNK]'})
       (small / 'config.json').write_text(json.dumps(config, indent=1) + '\n')
       (small / 'tokenizer.json').write_text(json.dumps(tokenizer, indent=1) + '\n')
       header = json.dumps({'norm.weight': {'dtype': 'F32', 'shape': [8], 'data_offsets': [0, 32]}}, separators=(',', ':')).encode()
       (small / 'model.safetensors').write_bytes(struct.pack('<Q', len(header)) + header + struct.pack('<8f', *[1.0] * 8))

       Path('service/test/support/small_model.ex').write_text('''defmodule RecsService.SmallModel do
         @folder Path.expand("small_model", __DIR__)

         # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
         def folder, do: @folder

         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         def pinned(address, changes \\\\\\\\ %{}) do
           files = for name <- ["config.json", "tokenizer.json", "model.safetensors"], do: {name, @folder |> Path.join(name) |> File.read!() |> then(&:crypto.hash(:sha256, &1)) |> Base.encode16(case: :lower)}

           Map.merge(
             %{name: "F2LLM-v9-1M", called: "F2LLM-v9-1M", folder: "F2LLM-v9-1M-0123abc", holds: "model.safetensors", address: address, files: files, size: 3_449_584_372, memory: 7_000_000_000},
             changes
           )
         end
       end
       '''.replace('\\\\\\\\', '\\\\'), encoding='utf-8')

       Path('service/test/recs_service/model_test.exs').write_text('''# ADR-218: Read each text in pieces of up to 256 tokens to make its vector
       defmodule RecsService.ModelTest do
         use ExUnit.Case, async: true

         import RecsService.RelateCase, only: [make_folder!: 1]
         alias RecsService.{Model, SmallModel}

         setup_all do
           {:ok, tokenizer} = Bumblebee.load_tokenizer({:local, SmallModel.folder()})
           %{tokenizer: tokenizer, model: Model.load!(SmallModel.pinned(""), SmallModel.folder())}
         end

         defp read(c, piece), do: c.tokenizer |> Bumblebee.apply_tokenizer(piece) |> Map.fetch!("input_ids") |> Nx.axis_size(1)
         defp lines(count), do: String.duplicate("the library lends a book to a borrower\\n", count)

         test "a text no longer than a piece is read whole", c do
           # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
           assert [{"A loan\\nIt is so.", tokens}] = Model.pieces(c.tokenizer, "A loan\\n", "It is so.")
           assert tokens in 17..21, "it counts by its length"
           assert [{"A loan\\n", _}] = Model.pieces(c.tokenizer, "A loan\\n", ""), "a record with no text is read by its title"
         end

         test "a longer text is read in pieces of up to 256 tokens, each with the title before it and cut at the end of a line", c do
           pieces = for {piece, _} <- Model.pieces(c.tokenizer, "A loan\\n", lines(20) <> "the end"), do: piece
           # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
           assert length(pieces) == 4 and Enum.all?(pieces, &(read(c, &1) <= 256)), "each piece is of 256 tokens at most"
           parts = for "A loan\\n" <> part <- pieces, do: part
           assert Enum.join(parts) == lines(20) <> "the end", "the pieces hold the whole text, and each the title"
           assert Enum.all?(Enum.drop(parts, -1), &String.ends_with?(&1, "\\n")), "each but the last ends with a line"
         end

         test "a line longer than a piece is cut within it, and never within a character", c do
           line = String.duplicate("é🎉 東京 loan ", 100)
           parts = for {"A loan\\n" <> part, _} <- Model.pieces(c.tokenizer, "A loan\\n", line), do: part
           # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
           assert length(parts) > 1 and Enum.join(parts) == line and Enum.all?(parts, &String.valid?/1)
         end

         test "a text's one vector is made of all its pieces, and is the same each time, two at once too", c do
           [one, two] = for ending <- ["a fine", "a loan"], do: c.model.of_record.("A loan\\n" <> lines(7) <> ending)
           assert length(one) == 8 and Enum.all?(one, &is_number/1), "it is one vector"
           # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
           assert one != two, "what the last piece says counts"
           again = for _ <- 1..2, do: Task.async(fn -> c.model.of_record.("A loan\\n" <> lines(7) <> "a fine") end)
           assert Task.await_many(again) == [one, one]
           assert c.model.of_search.("loan") != c.model.of_search.("fine")
           # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
           assert length(c.model.of_search.(lines(5))) == 8, "a search is read in pieces too"
         end

         test "a model that cannot be read is said with its folder and why" do
           folder = make_folder!("recs-test-model")
           # UI-158: The reply the service gives when a start fails
           assert_raise ArgumentError, ~r/\\AF2LLM-v9-1M could not be read from #{folder}: \\S/, fn -> Model.load!(SmallModel.pinned(""), folder) end
         end
       end
       ''', encoding='utf-8')

3. The code, for `ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B` and `ADR-218 §Decision, §Consequences: Read each text in pieces of up to 256 tokens to make its vector`: `block 3 >$P/code.py; python3 $P/code.py`; then `(. $P/env.sh; cd service && mix deps.get --check-locked >$P/out/deps 2>&1 && MIX_ENV=test mix compile >$P/out/compile 2>&1; echo $?)`, which needs the network, gives 0, `git diff --stat -- service/mix.lock` gives 19 lines added, and the command of step 2 gives 5 tests, 0 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       open('service/lib/recs_service/model.ex', 'w', encoding='utf-8').write(r'''defmodule RecsService.Model do
         # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
         @piece 256
         @lengths [64, @piece]
         @end_and_seams 4

         # docs/knowledge-base/f2llm-v2-1-7b-run-from-elixir-gives-the-vectors-pytorch-gives-and-embeds-267-records-in-7-minutes-on-a-processor.org: Bumblebee loads F2LLM-v2-1.7B at a pinned revision, and its vectors are PyTorch's
         @before_search "Instruct: Given a question, retrieve passages that can help answer the question.\nQuery: "

         # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
         def load!(%{name: name, folder: folder}, path) do
           {serving, tokenizer} = read!(name, path)

           model = %{
             name: "#{folder}, in pieces of #{@piece} tokens",
             of_record: fn text -> with [title, body] <- String.split(text, "\n", parts: 2), do: vector(serving, tokenizer, title <> "\n", body) end,
             of_search: fn text -> vector(serving, tokenizer, @before_search, text) end
           }

           model.of_record.(name <> "\n" <> String.duplicate("loan ", @piece))
           model.of_search.("loan")
           :erlang.garbage_collect()
           model
         end

         defp read!(name, path) do
           {type, backend, compiler} = run_on()
           {:ok, info} = Bumblebee.load_model({:local, path}, type: type, backend: backend)
           {:ok, tokenizer} = Bumblebee.load_tokenizer({:local, path})

           serving =
             Bumblebee.Text.text_embedding(info, tokenizer,
               output_attribute: :hidden_state,
               output_pool: :last_token_pooling,
               embedding_processor: :l2_norm,
               compile: [batch_size: 1, sequence_length: @lengths],
               defn_options: [compiler: compiler]
             )

           {serving, tokenizer}
         rescue
           # UI-158: The reply the service gives when a start fails
           error -> reraise ArgumentError, [message: "#{name} could not be read from #{path}: #{Exception.message(error)}"], __STACKTRACE__
         end

         # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
         defp run_on do
           if Code.ensure_loaded?(EXLA), do: {:bf16, {EXLA.Backend, client: :host}, EXLA}, else: {:f32, Nx.BinaryBackend, Nx.Defn.Evaluator}
         end

         # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
         defp vector(serving, tokenizer, head, body) do
           for {piece, tokens} <- pieces(tokenizer, head, body) do
             %{embedding: numbers} = Nx.Serving.run(serving, piece)
             Nx.multiply(numbers, tokens)
           end
           |> Enum.reduce(&Nx.add/2)
           |> Nx.to_flat_list()
         end

         # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
         def pieces(tokenizer, head, body) do
           taken = length(tokens(tokenizer, head)) + @end_and_seams
           ends = for {_, stop} <- tokens(tokenizer, body), do: stop
           for {text, tokens} <- cut(body, 0, ends, max(@piece - taken, 1)), do: {head <> text, taken + tokens}
         end

         defp cut(body, from, ends, room) do
           case Enum.split(ends, room) do
             {here, []} ->
               [{binary_part(body, from, byte_size(body) - from), length(here)}]

             {here, _} ->
               to = last_line_end(body, from, List.last(here))
               left = Enum.drop_while(ends, &(&1 <= to))
               [{binary_part(body, from, to - from), length(ends) - length(left)} | cut(body, to, left, room)]
           end
         end

         defp last_line_end(body, from, to) do
           case :binary.matches(body, "\n", scope: {from, to - from}) do
             [] -> to
             found -> found |> List.last() |> elem(0) |> Kernel.+(1)
           end
         end

         defp tokens(tokenizer, text) do
           {:ok, encoding} = Tokenizers.Tokenizer.encode(tokenizer.native_tokenizer, text, add_special_tokens: false)
           Tokenizers.Encoding.get_offsets(encoding)
         end
       end
       ''')
       swap('service/mix.exs', [
       ('''  use Mix.Project
       ''', '''  use Mix.Project

         # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: With nvcc on the PATH
         System.put_env(%{"XLA_TARGET" => "cpu", "EXLA_CPU_ONLY" => "1"})
       '''),
       ('''      {:plug, "~> 1.16"}
       ''', '''      {:plug, "~> 1.16"},
             {:bumblebee, "0.8.0"},
             {:exla, "1.1.0", only: [:dev, :prod]},
             {:xla, "0.12.0", only: [:dev, :prod], runtime: false, override: true}
       '''),
       ])

       # the lock as mix deps.get wrote it
       lines = open('service/mix.lock', encoding='utf-8').read().rstrip('\n').split('\n')
       held = lines[1:-1] + r'''
         "axon": {:hex, :axon, "0.9.0", "882be41d4d5c8f6d9b09682147ddac186324b927beb3aa5c17536f6684a76753", [:mix], [{:kino, "~> 0.19", [hex: :kino, repo: "hexpm", optional: true]}, {:kino_vega_lite, "~> 0.1.7", [hex: :kino_vega_lite, repo: "hexpm", optional: true]}, {:nx, "~> 1.0", [hex: :nx, repo: "hexpm", optional: false]}, {:polaris, "~> 0.2", [hex: :polaris, repo: "hexpm", optional: false]}, {:table_rex, "~> 3.1 or ~> 4.1", [hex: :table_rex, repo: "hexpm", optional: true]}], "hexpm", "243611436749007a5ec5ec0f5ebe0eb2261d8999217a5fad068c46a51a0d649f"},
         "bumblebee": {:hex, :bumblebee, "0.8.0", "24d44c902baf91cf91d7ac0eba1c0feb02590eca34892fc859022a3b6b604732", [:mix], [{:axon, "~> 0.9.0", [hex: :axon, repo: "hexpm", optional: false]}, {:jason, "~> 1.4.0", [hex: :jason, repo: "hexpm", optional: false]}, {:nx, "~> 1.0", [hex: :nx, repo: "hexpm", optional: false]}, {:nx_image, "~> 0.2.0", [hex: :nx_image, repo: "hexpm", optional: false]}, {:nx_signal, "~> 0.4.0", [hex: :nx_signal, repo: "hexpm", optional: false]}, {:safetensors, "~> 0.2.0", [hex: :safetensors, repo: "hexpm", optional: false]}, {:tokenizers, "~> 0.4", [hex: :tokenizers, repo: "hexpm", optional: false]}, {:unpickler, "~> 0.1.0", [hex: :unpickler, repo: "hexpm", optional: false]}, {:unzip, "~> 0.12.0 or ~> 0.13.0", [hex: :unzip, repo: "hexpm", optional: false]}], "hexpm", "283272b12c24a8ec8d3fc31c3564a39babeeff09e51670039090ee17014d59a6"},
         "castore": {:hex, :castore, "1.0.22", "a01978e6a5d42fa3a34143630588f92036e7d90e2309ecdd466722d1279a2213", [:mix], [], "hexpm", "c2a4d42723b4affbc1c3e15d8f6df3f7d8f1f627c84de643383634cce58493d5"},
         "complex": {:hex, :complex, "1.2.0", "2575a8cd68bda92882b450f80451c99a67d9ced43c22a58c24fa17ade7cec1b5", [:mix], [], "hexpm", "d370be038702949de8674f0f0bd2403eafda2e03a3db7f730c09b2af79b84cd0"},
         "elixir_make": {:hex, :elixir_make, "0.10.1", "f5a44ab6b48421de1c4fd33c147e22cd2f82fd86e8a9a4d24809d466cad63c5e", [:mix], [], "hexpm", "ce1eaa234bc87f0279718e793fd6f8ad35b4e8ee8d412329e3879eee8d40adba"},
         "exla": {:hex, :exla, "1.1.0", "4ffe39c057815b00e8da1bff76a4f85d65bed05ac9fdf2960fa44df7556f9fec", [:make, :mix], [{:elixir_make, "~> 0.6", [hex: :elixir_make, repo: "hexpm", optional: false]}, {:fine, "~> 0.2.0", [hex: :fine, repo: "hexpm", optional: false]}, {:nimble_pool, "~> 1.0", [hex: :nimble_pool, repo: "hexpm", optional: false]}, {:nx, "~> 1.1", [hex: :nx, repo: "hexpm", optional: false]}, {:telemetry, "~> 0.4.0 or ~> 1.0", [hex: :telemetry, repo: "hexpm", optional: false]}, {:xla, "~> 0.11.0", [hex: :xla, repo: "hexpm", optional: false]}], "hexpm", "d53d4afbdbe53fbc3d8b3a1034425277bb620d42487ff9fb65c76d3013c774c4"},
         "fine": {:hex, :fine, "0.2.0", "71d9ff9fa69a4167cff1f6e9fd3350ab8e45d26b52f484c6d6514194b594df02", [:mix], [], "hexpm", "6f69a9e8dadbfd017b27f611b000362870683ae65f28aec904f36ec4c5058db5"},
         "jason": {:hex, :jason, "1.4.5", "2e3a008590b0b8d7388c20293e9dcc9cf3e5d642fd2a114e4cbbb52e595d940a", [:mix], [{:decimal, "~> 1.0 or ~> 2.0 or ~> 3.0", [hex: :decimal, repo: "hexpm", optional: true]}], "hexpm", "b0c823996102bcd0239b3c2444eb00409b72f6a140c1950bc8b457d836b30684"},
         "nimble_pool": {:hex, :nimble_pool, "1.2.0", "7f7e19c4fc7e960ffd405b0bcaec73e29a96e249a806b386f57e18192f24fa4f", [:mix], [], "hexpm", "bc442e72578c21842589fa8e5886b6175fa5245fdbbad35fc08db277ac2b2c0d"},
         "nx": {:hex, :nx, "1.1.0", "394e03430d16d86c2a1b4db93efbad67d587bceb180061841672dde5e3a9dc9d", [:mix], [{:complex, "~> 1.0", [hex: :complex, repo: "hexpm", optional: false]}, {:telemetry, "~> 0.4.0 or ~> 1.0", [hex: :telemetry, repo: "hexpm", optional: false]}], "hexpm", "776b15ec85128d8a2cb986503fccd59ce295003d02261f13ffd5b065a00753be"},
         "nx_image": {:hex, :nx_image, "0.2.0", "795780095fd77c4712a2af74b18b7dec9677e474af5c22ffc1d5818099e106be", [:mix], [{:nx, "~> 1.0", [hex: :nx, repo: "hexpm", optional: false]}], "hexpm", "37276f456e82fb21b8f8b25d64b1889ffac56a9a46171e359ed2d696c712b597"},
         "nx_signal": {:hex, :nx_signal, "0.4.0", "a65b9e2f3ab37135fe0d38e0b05bf87820ade9e4b7dc582786256d9f14c9f733", [:mix], [{:nx, "~> 1.0", [hex: :nx, repo: "hexpm", optional: false]}], "hexpm", "123e90414c212e01dae462576fd44e58254754c01a76f51d0fd84893c51a4a2c"},
         "polaris": {:hex, :polaris, "0.2.0", "bd55c238be1804fb7265661b441ed300a34ae9b3784ee8cfdfbce49e86b289c2", [:mix], [{:nx, "~> 0.5 or ~> 1.0", [hex: :nx, repo: "hexpm", optional: false]}], "hexpm", "d3c49dcc020e4f49467f579b0aaf3ff4a622e1e4f21d66130aa226111cafe51b"},
         "rustler_precompiled": {:hex, :rustler_precompiled, "0.10.1", "2895d3a3239d612c13c18945c0a693e07de4e8f9bc2b6b2297cba3d6576f9eea", [:mix], [{:rustler, "~> 0.28", [hex: :rustler, repo: "hexpm", optional: true]}], "hexpm", "0efa66bc2a4206aec64a2c422ca0b1d69bdc411c7b359ec928feb889357b4abb"},
         "safetensors": {:hex, :safetensors, "0.2.0", "d7d37cb91723c09a1bede338bbdd8f7e19f82b8cb41874a0fb7fb02f5f396783", [:mix], [{:jason, "~> 1.4", [hex: :jason, repo: "hexpm", optional: false]}, {:nx, "~> 1.0", [hex: :nx, repo: "hexpm", optional: false]}], "hexpm", "cc1c095a64256821240208f429acc8b3a8faf47ab08414afcbf13d81d7830ffe"},
         "tokenizers": {:hex, :tokenizers, "0.5.2", "cd9d3a32c86889c0d16320e09ebf329b68c30ea40a4e4bba322eeb82a64323f1", [:mix], [{:castore, "~> 0.1 or ~> 1.0", [hex: :castore, repo: "hexpm", optional: false]}, {:rustler, ">= 0.0.0", [hex: :rustler, repo: "hexpm", optional: true]}, {:rustler_precompiled, "~> 0.6", [hex: :rustler_precompiled, repo: "hexpm", optional: false]}], "hexpm", "0503f9c94ddc0853254125254f84a0e9df8df9700aaf53ddc5a9b0fe78449477"},
         "unpickler": {:hex, :unpickler, "0.1.0", "c2262c0819e6985b761e7107546cef96a485f401816be5304a65fdd200d5bd6a", [:mix], [], "hexpm", "e2b3f61e62406187ac52afead8a63bfb4e49394028993f3c4c42712743cab79e"},
         "unzip": {:hex, :unzip, "0.13.1", "dfc7c0c2c5fc544d12fa739e258f5d8b7d7c6843a584f7359f2e1bec17a208aa", [:mix], [], "hexpm", "596386abc86fe1818e1a6ba90ed37519a488bc4e21cfdda9ae59b72b76bc9764"},
         "xla": {:hex, :xla, "0.12.0", "41039e247036fe44c39cd2f72bdfab1cfdfcb926dd9fa141af71abc1b6578c94", [:make, :mix], [{:elixir_make, "~> 0.4", [hex: :elixir_make, repo: "hexpm", optional: false]}], "hexpm", "a85788c489c9037e5e0519ead8fae8ae62c4ce03dda96481f492b267313be970"},
       '''.strip('\n').split('\n')
       open('service/mix.lock', 'w', encoding='utf-8').write('\n'.join([lines[0], *sorted(held), lines[-1]]) + '\n')

4. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `suite >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "849 tests, 0 failures (6 excluded)", in some five to ten minutes; where a merge brought more tests, more. Run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, or keep it for the next task.

       git add -- service/lib/recs_service/model.ex service/test/recs_service/model_test.exs service/test/support/small_model service/test/support/small_model.ex
       git diff HEAD --name-only -z -- service | xargs -0 git commit -q -m "service: it can read a text with a model, in pieces of up to 256 tokens, and make its one vector (ADR-216, ADR-218)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --

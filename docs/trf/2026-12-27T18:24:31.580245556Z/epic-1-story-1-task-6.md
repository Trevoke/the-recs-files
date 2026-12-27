---
carried-out: a86099e408c3a766ee54f66a546112bef3f7fa36
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. service/deps is in place, and RECS_RELATE_BIN, exported, names the relate of the main checkout, by its absolute path. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-6.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Take the citation of ADR-205 from the read of the latest version, which takes no version from the clock, and call what Relate sends over Bolt a row, as the code does, in the knowledge base's entry, the places that cite it and the tests' words, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `UL-141: Record`, whose word a row is not: `block 1 >$P/mend.patch; git apply $P/mend.patch` says nothing, and `git grep -n 'as-it-reads-a-record' -- ':!docs/trf'` nothing.

       diff --git a/docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org b/docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org
       similarity index 88%
       rename from docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org
       rename to docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org
       index 6c4d58c9..ba641694 100644
       --- a/docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org
       +++ b/docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org
       @@ -1,4 +1,4 @@
       -#+TITLE: Boltx 0.0.6 cuts a datetime to six digits as it reads a record, and hands each record whole to the socket module of its client first
       +#+TITLE: Boltx 0.0.6 cuts a datetime to six digits as it reads a row, and hands each row whole to the socket module of its client first
        
        *What it establishes.* Relate 1.2.0 sends a datetime over Bolt with every
        digit, as its seconds since 1970, its nanoseconds and its offset in seconds,
       @@ -6,13 +6,13 @@ the seconds counted in UTC whatever the offset. Boltx 0.0.6 reads it into a
        =NaiveDateTime=, which keeps six digits of a second, and keeps nothing of
        the rest. Boltx reads from a socket through the module its client names beside
        it, =:gen_tcp= or =:ssl=, and asks that module for each message of one
       -chunk whole: a module put there is given a record, from its first byte =B1=,
       +chunk whole: a module put there is given a row, from its first byte =B1=,
        =71= after it, to the two zero bytes that end the message, before Boltx reads
       -it. A record of more than 65,535 bytes comes in more than one chunk, and
       +it. A row of more than 65,535 bytes comes in more than one chunk, and
        Boltx raises on it. Boltx asks the module for the two bytes of a chunk's
        length by themselves before the chunk, and the length 45,425 is =B1 71=, the
       -two bytes a record starts with: two bytes given alone are a length, never a
       -record.
       +two bytes a row starts with: two bytes given alone are a length, never a
       +row.
        
        *On the sources.* A run on 2026-12-22, on Linux, of Boltx 0.0.6 against
        =relate serve= 1.2.0 on a store of its own, with the script below as
       @@ -57,7 +57,7 @@ for cypher <- ["RETURN datetime('2026-12-22T21:39:28.694951473Z') AS t", "RETURN
        end
        #+end_src
        
       -* A record reaches the socket module with every digit, and leaves Boltx with six
       +* A row reaches the socket module with every digit, and leaves Boltx with six
        
        =B3 49= opens a datetime of three parts. =CA 6B2AEE10= is its seconds, the
        same for the first two, =CA 296C1E31= the nanoseconds 694951473, and =00= or
       @@ -74,7 +74,7 @@ recv 14: 14 bytes, B17191B349FFCA1DCD6500000000
        RETURN datetime('1969-12-31T23:59:59.5Z') AS t -> [%{"t" => %Boltx.Types.DateTimeWithTZOffset{naive_datetime: ~N[1969-12-31 23:59:59.500000], ...}}]
        #+end_example
        
       -* A record of more than one chunk is not read
       +* A row of more than one chunk is not read
        
        The last statement of the script gives a string of 81,600 characters:
        
       @@ -83,12 +83,12 @@ recv 65537: 65537 bytes, B17192CA00013EC0D200013EC03031323334353637383961
        UNWIND range(1, 17) AS i WITH collect('0123456789abcdef') AS a UNWIND  -> %{code: :failure, message: %MatchError{term: "0123456789abcdef0123456789abcdef[...]
        #+end_example
        
       -* A chunk of 45,425 bytes has the first two bytes of a record as its length
       +* A chunk of 45,425 bytes has the first two bytes of a row as its length
        
        The script below, =lengths.exs=, run as the first is, against a
       -=relate serve= started as there, on the same day, reads a string whose record
       -is one byte shorter than 45,425 bytes, one whose record is as long, and one
       -whose record is one byte longer, and prints each answer of the socket that starts with =B1 71=:
       +=relate serve= started as there, on the same day, reads a string whose row
       +is one byte shorter than 45,425 bytes, one whose row is as long, and one
       +whose row is one byte longer, and prints each answer of the socket that starts with =B1 71=:
        
        #+begin_src sh
        mix run --no-start lengths.exs 18377
       @@ -137,4 +137,4 @@ recv 45428: 45428 bytes, B17191D1B16C6161
        #+end_example
        
        Boltx asks for a chunk with the two bytes that follow it, so each =recv= of
       -a record is two bytes longer than the record.
       +a row is two bytes longer than the row.
       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index 9cd41751..07974475 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -354,7 +354,6 @@ defmodule RecsService.Reads do
          end
        
          # ADR-204 §Consequences: Write each record change under a version of its own
       -  # ADR-205 §Decision: Take each record change's version from Relate's clock
          defp latest(conn) do
            [%{"last" => last}] = rows(conn, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last", %{})
            last
       diff --git a/service/lib/recs_service/relate_socket.ex b/service/lib/recs_service/relate_socket.ex
       index f6f3049b..d444851b 100644
       --- a/service/lib/recs_service/relate_socket.ex
       +++ b/service/lib/recs_service/relate_socket.ex
       @@ -3,12 +3,12 @@ defmodule RecsService.RelateSocket do
          def close({transport, socket}), do: transport.close(socket)
        
          # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
       -  # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: Boltx 0.0.6 cuts a datetime to six digits as it reads a record, and hands each record whole to the socket module of its client first
       +  # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: Boltx 0.0.6 cuts a datetime to six digits as it reads a row, and hands each row whole to the socket module of its client first
          def recv({transport, socket}, length, timeout) do
            with {:ok, bytes} <- transport.recv(socket, length, timeout), do: {:ok, versions_as_strings(bytes)}
          end
        
       -  # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a record as its length
       +  # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a row as its length
          defp versions_as_strings(<<0xB1, 0x71, values::binary>> = message) do
            if binary_part(message, byte_size(message), -2) == <<0, 0>>, do: walk(values, <<0xB1, 0x71>>), else: message
          end
       diff --git a/service/test/recs_service/relate_socket_test.exs b/service/test/recs_service/relate_socket_test.exs
       index e16366c6..3927dbea 100644
       --- a/service/test/recs_service/relate_socket_test.exs
       +++ b/service/test/recs_service/relate_socket_test.exs
       @@ -21,7 +21,7 @@ defmodule RecsService.RelateSocketTest do
        
          @datetime <<0xB3, 0x49, 0xCA, 0x6B2AEE10::32, 0xCA, 0x296C1E31::32, 0x00>>
        
       -  test "a datetime in a record is given as a string of its version, and the rest of the record as it came", sockets do
       +  test "a datetime in a row is given as a string of its version, and the rest of the row as it came", sockets do
            # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
            # IO-171: A version file
            assert <<0xB1, 0x71, 0x92, 0xD0, 30, "2026-12-22T21:39:28.694951473Z", 0x01, 0, 0>> ==
       @@ -29,14 +29,14 @@ defmodule RecsService.RelateSocketTest do
                   "the datetime is given as a string"
          end
        
       -  test "whatever is no whole record is given as it came", sockets do
       +  test "whatever is no whole row is given as it came", sockets do
            for {what, bytes} <- [
       -          {"a message that is no record", <<0xB1, 0x70, 0xA1, 0x81, "t", @datetime::binary, 0, 0>>},
       -          {"the first chunk of a record of more than one", <<0xB1, 0x71, 0x92, @datetime::binary, 0xD1, 40_000::16, "a", 0x13, 0x88>>},
       -          {"the length of a chunk, of the bytes a record starts with", <<0xB1, 0x71>>}
       +          {"a message that is no row", <<0xB1, 0x70, 0xA1, 0x81, "t", @datetime::binary, 0, 0>>},
       +          {"the first chunk of a row of more than one", <<0xB1, 0x71, 0x92, @datetime::binary, 0xD1, 40_000::16, "a", 0x13, 0x88>>},
       +          {"the length of a chunk, of the bytes a row starts with", <<0xB1, 0x71>>}
                ] do
       -      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: A record of more than one chunk is not read
       -      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a record as its length
       +      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A row of more than one chunk is not read
       +      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a row as its length
              assert bytes == received(sockets, bytes), "#{what} is given as it came"
            end
          end
       diff --git a/service/test/recs_service/relate_test.exs b/service/test/recs_service/relate_test.exs
       index 86a700ae..5d8180d2 100644
       --- a/service/test/recs_service/relate_test.exs
       +++ b/service/test/recs_service/relate_test.exs
       @@ -50,11 +50,11 @@ defmodule RecsService.RelateTest do
            end
          end
        
       -  test "a string of any length is read as it is, one whose record's length has the bytes a record starts with included", %{conn: c} do
       +  test "a string of any length is read as it is, one whose row's length has the bytes a row starts with included", %{conn: c} do
            for size <- [15, 16, 255, 256, 45_418, 45_419, 45_420] do
              string = String.duplicate("a", size)
        
       -      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a record as its length
       +      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a row as its length
              assert {:ok, [%{"s" => string}]} == Reads.read(c, "RETURN $s AS s", %{s: string}), "a string of #{size} characters is read as it is"
            end
          end

2. See that nothing else changed: `(cd service && mix test test/recs_service/relate_socket_test.exs test/recs_service/relate_test.exs test/recs_service/reads_test.exs)` gives no failure.

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add service docs/knowledge-base
       git commit -q -m "What Relate sends over Bolt is a row, and the read of the latest version cites what it rests on alone" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 6 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"

# Starting the service on the record keeper's machine

1. See that `command -v recs-service` names it. Where it is missing, offer the record keeper the download, as `the-binaries.md`, beside this file, says; where it is not put in place, stop.
2. The records store is kept in a folder under `~/.local/share/the-recs-files/stores/`, which docs/records-store.name names. Where that file is in the repository, change nothing in it: another name is another folder, and the service no longer finds the records it wrote. Where it is not, write it, once, and commit it alone. It holds one line: a name by which a person knows the system's folder from another's, in words of lowercase letters a to z and digits, a hyphen between two; then a hyphen, and eight characters drawn at random. Have a command draw them, as characters you think of yourself repeat from one system to another. From the root of the repository, with the system's own name in place of lending-library:

       mkdir -p docs
       printf 'lending-library-%s\n' "$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c 8)" >docs/records-store.name

3. The record keeper starts the service. Show them the command, to run from the root of the git worktree you work in, whose path you give them, in a terminal of their own, where it goes on running until Ctrl-C stops it:

       recs-service

   Tell them, before they run it, what they have not heard yet: that each start needs 7,000 MB of memory free, of which the service holds some 4.5 GB while it runs, and that a start downloads whichever of these two the machine lacks, which needs the network and takes as long as the download does:
   Lean, which checks the records that describe data, 661 MB, and the model that finds records by their meaning, 3,450 MB, 7.0 GB on disk together. Once both are there, a start needs no network, another system's service on that machine included. The service says which it is fetching, then that it is loading the model, and last "the service answers at" and its place: from then on recs-db reaches it, and it goes on running.

   Wait until they say that it said "the service answers at", or what else became of it. A start that fails says why, in words that open "the service did not start:". Ask for all it said. Where they say that Lean or the model could not be fetched, the record keeper puts right what kept it, such as no network or no room on disk, and starts the service again. Where they say that one does not have its checksum, they start it again, once, and put nothing else in its place. Where they say that docs/records-store.name is not there, it was started in another folder: give them the path of the worktree again, to start it from. Where they say anything else, go by its words, and no others: what they say to do is done, and the service started again; where they say nothing to do, stop.

Where the record keeper names another place for the service than `http://127.0.0.1:4790`, write it to docs/records-service.place, and commit that file alone: one line, of `http://`, the name or the IPv4 address of the machine the service runs on, `:`, and a port from 1 to 65535, such as `http://127.0.0.1:4800`. Never pick one yourself.

# Starting the system's service

## Another place for it

A system has one service, whoever works on it. It answers at `http://127.0.0.1:4790`, which is reached from the machine it runs on alone: where others work on the system from other machines, its place is one those machines reach. Where the record keeper names another place for this system's service, before its first start or at any time after, write it to docs/records-service.place, one line and its line end, and commit that file alone: `http://`, the name or the IPv4 address of the machine the service runs on, `:`, and a port from 1 to 65535:

    http://127.0.0.1:4800

The service reads that file as it starts, and recs-db at each call, in the git worktree they are run in: where the service runs already, have the record keeper stop it and start it again. Never pick another place yourself.

## The start

The record keeper starts the service. Show them the command, to run from the root of the git worktree you write the system's files in, whose path you give them, in a terminal of their own, where it goes on running until Ctrl-C stops it:

    recs-service

Where they named a folder of their own for the records store, the command gives it, by its absolute path, in single quotes:

    RECS_STORE='/srv/library/store' recs-service

Wait until they say what became of it. A start that fails ends, and says why, in words that open "the service did not start:". Ask them for all it said. Where it says that the folder holds other files and no records store, nothing in it was changed. At the first start, where they named that folder themselves, tell them that it is why, ask again where the records store is kept, as 3 of the skill says, and go on from there to the start, with the vision, the names and the place as they gave them. At a later one, where `RECS_STORE` names that folder, they give the folder the service started on before, as a folder one level too high is refused in the same words: have them start it again with that one, and ask for no other. Where docs/records-store.name names it, they move those files to another folder and start it again. Where it says anything else about how to start, that is what they do. Where it names `RECS_STORE`, the folder of the records store, a file in that folder or a folder above it, that folder is why. Where the service has started on it before, the records are in it: ask for no other folder; have them stop the service started before, which may still run and hold it, and start again, and where that fails too, show them what it said and stop. Where it has not, and they named the folder themselves, do as for one that holds other files. Otherwise, where it names something to put right, that is put right before they start it again; where it names nothing to put right, show it to them and stop.

Where it says that the place is taken, something runs there already. It can be this system's own service, started before, which can run on after its terminal was closed. Before you ask for another place, run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals` in that git worktree, show the record keeper what they say, and ask whether it is this system's own service: where it is, go on with it. Where it is not, or they still do not know, ask them which other place this system's service is to have, write it as above, and have them start it again.

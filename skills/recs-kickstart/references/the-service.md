# Starting the system's service

## Another place for it

The service answers at `http://127.0.0.1:4790`. Where the record keeper names another place for this system's service, before its first start or at any time after, write it to docs/records-service.place, one line and its line end, and commit that file alone: `http://`, the name or the IPv4 address of the machine the service runs on, `:`, and a port from 1 to 65535:

    http://127.0.0.1:4800

The service and recs-db read that file in the git worktree they are run in. Never pick another place yourself.

## The start

The record keeper starts the service. Show them the command, to run from the root of the repository in a terminal of their own, where it goes on running until Ctrl-C stops it:

    recs-service

Where they named a folder of their own for the records store, the command gives it, by its absolute path:

    RECS_STORE=/srv/library/store recs-service

Wait until they say what became of it. A start that fails ends, and says why in one line that opens "the service did not start:". Ask them for that line; where it names a file or a setting, that is what has to be put right before they start it again.

Where it says that the place is taken, something runs there already. Ask the record keeper whether it is this system's own service, started before: where it is, go on with it. Where it is not, or they do not know, ask them which other place this system's service is to have, write it as above, and have them start it again.

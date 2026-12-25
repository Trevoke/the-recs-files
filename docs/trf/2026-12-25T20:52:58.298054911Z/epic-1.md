---
reviewed: 915d2375298625a8257ed39b5a585e00200c95b2
---
The user story of epic 1 of epics.md. What a running service does where it cannot come back changes, so the live service must be restarted after the merge, at the record keeper's direction, by no task and no subagent; until then it does as before.

What there is, read at ee91d68 and run on a scratch clone, each service in a network and with a records store of its own, by `mix run --no-halt`:
- Its relate serve killed, and another program at its place before it came back: the service logged three times that the port is in use and "Application recs_service exited: shutdown", said nothing on standard error, and its process ran on, answering nowhere. The other program answered at the place.
- Its relate serve killed, and another relate serve on its records store: the same, after three tries, and nothing listened at its place. The same again where the relate binary was gone.
- Its relate serve killed, and the relate binary saying nothing from then on: a try every 11 seconds, for ever. The supervisor of application.ex gives up only at a fourth restart within 5 seconds.
- In each no relate serve of the service's was left. A SIGTERM ended the service with status 0, as it does one that answers.

1. The record keeper whose running service cannot come back to its place finds it ended, with the one line that says why, where it ran on and answered nowhere, for `BR-263 §1, §2, §3, §4: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `UI-145 §1: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back`, `BR-256: However the service ends, nothing it started still holds its records store` and `UC-242: Start the records service`.

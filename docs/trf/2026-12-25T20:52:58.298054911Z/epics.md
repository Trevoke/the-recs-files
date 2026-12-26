The reification is brought up to the records standing at 2026-12-25T20:52:58.298054911Z, with the four records TRF-234 brought: `BR-263: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `IO-189: Exit status and stream of a running service that cannot come back`, and `UC-242: Start the records service`, which supersedes UC-239 and differs from it in its step 4 alone, which cites BR-263. They are the records accepted since docs/trf/2026-12-25T16:54:29.417184184Z/, whose one epic is carried out, reviewed and merged. The epics are counted anew from 1, and the inferences go on from its last, from inference 229.

The places that cite a withdrawn record: 91 citations of `UC-239: Start the records service`, which no longer stands: it was superseded by `UC-242: Start the records service`, whose same sections carry what each cited section carried. None says a superseded term. By file, with the lines at ee91d68:
- service/lib/recs_service/config.ex: 2, 65
- service/lib/recs_service/copy.ex: 16, 211, 263, 315, 331
- service/lib/recs_service/service.ex: 4, 34, 42
- service/lib/recs_service/start.ex: 4
- service/test/recs_service/config_test.exs: 128
- service/test/recs_service/copy_test.exs: 65
- service/test/recs_service/relate_process_test.exs: 52, 77
- service/test/recs_service/start_copy_test.exs: 153, 181, 199, 220, 242, 276, 303, 333, 364, 386, 401, 425, 447, 470, 487, 518, 536, 566, 578, 592, 603, 616, 644, 678, 709, 767, 844, 854, 867, 879, 919, 927, 941, 957, 1036, 1069, 1100, 1199, 1262, 1290, 1313, 1354, 1395, 1440, 1639, 1685, 1726, 1763, 1806, 1823, 1907
- service/test/recs_service/start_test.exs: 75, 154, 189, 204, 387, 420, 429, 460, 496, 515, 536, 576, 638, 649, 657, 690, 709, 730, 780, 802, 871, 884, 929
- service/test/recs_service/store_check_test.exs: 4, 16
No place in recs_db/, skills/, README.md, AGENTS.md or docs/knowledge-base/ cites UC-239, and no row of docs/reification-skills-map.csv names it, so nothing is left for a skill's own flow.

1. A running service that cannot come back to its place ends, and says why in one line on standard error, with exit status 1, and leaves no relate serve behind; and each citation of UC-239 moves to UC-242, for `BR-263 §1, §2, §3, §4: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `UI-145 §1: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back`, `UC-242: Start the records service` and `BR-256: However the service ends, nothing it started still holds its records store`.
   Files: service/lib/recs_service/application.ex, start.ex and service.ex; service/test/recs_service/start_test.exs; and, for citations alone, the other files above.
   The live service runs the old code until it is restarted once this epic is merged, at the record keeper's direction, by no task and no subagent.

Epic 1 is broken into its user story in epic-1.md.

The version has not moved, and the change goes on in this folder with a second epic: skills/recs-kickstart/ is brought up to `UC-241: Start a system's records from its reification` and `UI-142: The question that asks the record keeper where the records store is kept`, which docs/trf/2026-12-23T19:06:21.417218014Z/epics.md left out, with what only the agent starting a system's records does under them, and to every record the skill's text fell behind. It is carried out through the recs-skills-* flow, from inference 239.

2. The record keeper of a system that keeps no records starts them with recs-kickstart, and an agent in that system then reads its records and brings a question as the standing records have it, for `UC-241: Start a system's records from its reification`, `UI-142: The question that asks the record keeper where the records store is kept`, `IO-186: The file that names the records store's folder`, `IO-187: The file that names the service's place`, `IO-171: A version file`, `BR-250: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once`, `BR-254: RECS_STORE names another folder for the records store`, `BR-257: The records store's folder is the service's own, and is replaced whole`, `BR-258: Every system's service is at one usual place by default`, `BR-259: A committed file names another place for a system's service` and `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`.
   Files: skills/recs-kickstart/, skills/skill-flow.dot, docs/reification-skills-map.csv; README.md at the end.

Epic 2 is broken into its user stories in epic-2.md.

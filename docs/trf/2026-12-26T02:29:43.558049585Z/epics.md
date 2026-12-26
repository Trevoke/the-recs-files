The reification is brought up to the records standing at 2026-12-26T02:29:43.558049585Z, with the seven records TRF-236 brought. They are the records accepted since docs/trf/2026-12-26T00:20:38.305825597Z/, whose epic 1, the code's, this branch holds, and whose epics 2 and 3 are the skill text's and go on apart. The epics are counted anew from 1, and the inferences go on from 320.

Five of them are new: `UC-248: Download the binaries of recs-db and the service`, `IO-193: The files of a release of the recs files`, `ADR-207: Ship the binaries as files of a release on GitHub`, `ADR-208: Build each binary with mix release, started by a program of our own` and `ADR-209: Carry Relate inside the service's binary`. Two supersede one that stood, each carrying at the same section what it carried:
- UC-241 is superseded by `UC-250: Start a system's records from its reification`, which adds 1a and 1a1
- UC-242 is superseded by `UC-249: Start the records service`, which adds 1b and 1b1

The places in the code that cite a withdrawn record, 90 lines, all of UC-242, with the lines at d67483a:
- service/lib/recs_service/config.ex: 2, 65
- service/lib/recs_service/copy.ex: 16, 211, 263, 315, 331
- service/lib/recs_service/service.ex: 4, 34, 42
- service/lib/recs_service/start.ex: 4
- service/test/recs_service/config_test.exs: 128
- service/test/recs_service/copy_test.exs: 65
- service/test/recs_service/relate_process_test.exs: 52, 77
- service/test/recs_service/start_copy_test.exs: 153, 181, 199, 220, 242, 276, 303, 333, 364, 386, 401, 425, 447, 470, 487, 518, 536, 566, 578, 592, 603, 616, 644, 678, 709, 767, 844, 854, 867, 879, 919, 927, 941, 957, 1036, 1069, 1100, 1199, 1262, 1290, 1313, 1354, 1395, 1440, 1639, 1685, 1726, 1763, 1806, 1823, 1907
- service/test/recs_service/start_test.exs: 75, 162, 197, 212, 395, 428, 437, 468, 504, 523, 544, 584, 646, 657, 665, 698, 717, 738, 788, 810, 879, 892
- service/test/recs_service/store_check_test.exs: 4, 16
No place in recs_db/, README.md, AGENTS.md or docs/knowledge-base/ cites either, and none says a superseded term.

What there is, read at d67483a, and run from a scratch clone, with rework-material/drafts/binaries/study.org for what was run before:
- recs-db is an escript, which needs Erlang installed; the service is run with mix from service/, and finds Relate at a path fixed as it is compiled, or at RECS_RELATE_BIN.
- This machine's Erlang VM needs libncursesw, libstdc++, libz, libgcc_s and glibc 2.38; its crypto library needs libcrypto.so.3. The libncursesw of this machine needs glibc 2.42, so these libraries cannot be carried as they are to a machine with glibc 2.39.
- On a machine that keeps no certificates of authorities, recs-db ends on an error of Erlang's before it asks the service.

1. recs-db and the service each run from one file, on a machine such as the one that built them, with no Erlang installed: an agent reads and changes a system's records, and the record keeper starts and stops the service, for `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`, `ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary`, `ADR-170 §Context: Write the records service in Elixir`, `UC-249: Start the records service` and, for each file's name, `IO-193 §program, §platform: The files of a release of the recs files`.
   Files: packaging/, recs_db/, service/, README.md and docs/knowledge-base/.
   No live service is changed by it: this repository's own goes on being run from service/ until its AGENTS.md says otherwise.
2. Whoever uses the recs files on x86-64 Linux with glibc 2.39 or later downloads the two binaries of a release, validates them and runs them, on a machine that never saw this repository, for `IO-193: The files of a release of the recs files`, `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub`, `ADR-209 §Consequences: Carry Relate inside the service's binary` and `UC-248: Download the binaries of recs-db and the service`, its steps for a person with no agent. It has, first, the binaries running with no library of the machine that built them, seen on a clean system with glibc 2.39; then one command that makes the three files of a release, and the text that says which machines they are for.
   Files: packaging/, .github/workflows/, README.md, CONTRIBUTING.md and docs/knowledge-base/.
   It waits for the foreman: it needs an Erlang/OTP 28.3 built where glibc is 2.39, with OpenSSL's libcrypto and the C++ library inside and no termcap, and nothing this repository names gives one. From inference 331. To publish a release is the record keeper's to say, and no task.

arm64 and macOS are in no epic: `IO-193 §platform: The files of a release of the recs files` holds linux-amd64 alone, and a second platform is a record change.

Left for the skills modality, by its own flow:
- docs/reification-skills-map.csv: row 324, UC-242, of AGENTS.md lines 49 to 54; and the 33 rows of UC-241, at 355, 356, 360, 361, 363 to 369, 373 to 377, 380, 382, 383, 390, 394, 397, 398, 401 to 408, 416 and 417, of skills/recs-kickstart/, its SKILL.md, agents-seed.md, interviewing.md and its four prompts
- skills/skill-flow.dot: UC-241 at 16 to 20 and 64 to 69
- the text of skills/recs-kickstart/ for `UC-250 §1a, §1a1: Start a system's records from its reification`, `UC-249 §1b, §1b1: Start the records service`, `UC-250 §8, §9: Start a system's records from its reification`, whose start command is recs-service, and `UC-248: Download the binaries of recs-db and the service`, whole: the offer of the download wherever either binary is missing, which a skill other than recs-kickstart meets too

Epic 1 is broken into its user stories in epic-1.md.

The reification is brought up to the records standing at 2026-12-26T05:27:43.642545171Z, with the two records TRF-237 brought: `BR-267: The service has Relate report no usage metrics`, which is new, and `UC-251: Start the records service`, which supersedes UC-249 and carries at each section what it carried there, and at step 4 one citation more, of `BR-267: The service has Relate report no usage metrics`. The branch holds the code of the change before, docs/trf/2026-12-26T02:29:43.558049585Z/, but for its epic 2, which goes on apart. The epics are counted anew from 1, and the inferences go on from 345.

The places in the code that cite the withdrawn UC-249, 96 lines, with the lines at 82df23c; each is of `UC-251: Start the records service` now, with its sections:
- packaging/binary-start.sh: 18
- service/lib/recs_service/config.ex: 2, 65
- service/lib/recs_service/copy.ex: 16, 211, 263, 315, 331
- service/lib/recs_service/service.ex: 4, 34, 42
- service/lib/recs_service/start.ex: 16, 26
- service/test/recs_service/binary_test.exs: 33, 113
- service/test/recs_service/config_test.exs: 128
- service/test/recs_service/copy_test.exs: 65
- service/test/recs_service/relate_process_test.exs: 52, 77
- service/test/recs_service/start_copy_test.exs: 153, 181, 199, 220, 242, 276, 303, 333, 364, 386, 401, 425, 447, 470, 487, 518, 536, 566, 578, 592, 603, 616, 644, 678, 709, 767, 844, 854, 867, 879, 919, 927, 941, 957, 1036, 1069, 1100, 1199, 1262, 1290, 1313, 1354, 1395, 1440, 1639, 1685, 1726, 1763, 1806, 1823, 1907
- service/test/recs_service/start_test.exs: 75, 162, 197, 212, 395, 428, 437, 468, 504, 523, 544, 584, 646, 657, 665, 698, 717, 738, 788, 810, 826, 837, 933, 946
- service/test/recs_service/store_check_test.exs: 4, 16

1. Relate reports no usage metrics of any run the service makes of it, and the record keeper's own setting is left as it is, for `BR-267: The service has Relate report no usage metrics` and `UC-251 §4: Start the records service`; and the places above are brought up to date.
   Files: service/, packaging/binary-start.sh and docs/knowledge-base/.

Left for the skills modality, by its own flow, with what the change before left it:
- docs/reification-skills-map.csv: row 324, UC-242, of AGENTS.md lines 49 to 54, is of `UC-251: Start the records service`
- the text of skills/recs-kickstart/ that the change before owes for UC-249 §1b, §1b1 is owed for `UC-251 §1b, §1b1: Start the records service`

Epic 1 is broken into its user stories in epic-1.md.

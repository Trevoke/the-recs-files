---
reviewed: cbbafde7ae018d005de3d0feeb07fb2612a386f7
---
Epic 2 of epics.md, brought up to the records standing at 2026-12-27T16:48:17.010456094Z. Two proposals were accepted since epics.md was written:
- TRF-265: `BR-283: The service starts only where the memory its model takes is free`, which is new; `UC-282: Start the records service`, which supersedes UC-280 and adds its §2h, §2h1; `UI-158: The reply the service gives when a start fails`, which supersedes UI-154 and adds its 16; and `IO-198: The files of a release of the recs files`, which supersedes IO-195 and names libstdc++.so.6.
- TRF-266: `ADR-218: Read each text in pieces of up to 256 tokens to make its vector`, which is new; and `BR-284: No record change waits for a standing record's vector`, which supersedes BR-282 and has a search wait for one piece at most.

Every other section of each successor has the key it had. The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out, at a75e3e51:
- UC-280: 94 lines of service/, 2 of packaging/, 1 of docs/knowledge-base/ and 13 rows of docs/reification-skills-map.csv.
- UI-154: 122 lines of service/, 3 of packaging/ and 8 rows of the map.
- BR-282: 28 lines of service/.
- IO-195: 4 lines of packaging/, 1 of .github/workflows/ and 3 rows of the map.

The user stories of epic 2.

1. The record keeper who starts the service, from its binary or from this repository, has searches that also give the standing records nearest in meaning, waited for by nothing; is told what the first start downloads; is refused, with the amount, where too little memory is free; and reads what all of it takes before downloading anything. For `ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B`, `ADR-218 §Decision, §Consequences: Read each text in pieces of up to 256 tokens to make its vector`, `BR-283: The service starts only where the memory its model takes is free`, `BR-284: No record change waits for a standing record's vector`, `BR-280: A search gives up to ten standing records nearest in meaning`, `UC-282 §2, §2g, §2g1, §2g1a, §2h, §2h1: Start the records service`, `UI-158 §14, §15, §16: The reply the service gives when a start fails`, `UI-153: The reply the service gives when it fetches what its binary does not carry`, `ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start` and `IO-198 §platform: The files of a release of the recs files`. Its tasks are in epic-2-story-1.md.

The live service, for whoever switches it once the epic is merged; no task of this epic does:
- While the service before still answers, in the checkout it runs from: `mix deps.get`, in service/, and no compiling, which would write over libraries that service runs. Then the model, which is on this machine: `mkdir ~/.local/share/the-recs-files/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83`, and into it config.json, tokenizer.json and model.safetensors, copied from the folder of that name under ~/.cache/the-recs-files-model/, with their checksums seen to be those of `Config.model/0`.
- Then stop it, and start it with the command of AGENTS.md as it stands, in a shell given half the cores and the lowest priority first: `taskset -cp 8-15 $$; renice -n 19 $$`. That first start downloads XLA, 162 MB, and compiles for a minute or two; then it answers in some six seconds, and makes the 278 vectors in about a quarter of an hour, one at a time with a pause after each; searches say how many are left. Once it has them all it can be started again without the two commands, and makes none anew.
- The copy at records/store that is made next holds the vectors, and is 1.8 MB larger.

Epic 3 in outline, as epic 2 leaves it. It rests on epic 2, whose binary its trials run:
- recs-writing-records step 7 has the agent search in words of its own for what the proposal says, `UC-279 §2: Find what a proposal changes`, and read those nearest in meaning as records to open, not as found: `BR-280 §4: A search gives up to ten standing records nearest in meaning`.
- The seed of AGENTS.md and recs-kickstart's reference on the service say, before a first start, that it downloads Lean and the model, 4.1 GB and 6.7 GB on disk; that a start needs 7,000 MB of memory free and the service holds some 4; that the first vectors take a quarter of an hour for some 280 records, and searches answer meanwhile; and what is done where a start is refused for the memory: `UC-282 §2g1, §2h1: Start the records service`, `UI-158 §14, §15, §16: The reply the service gives when a start fails`. Its reference on the binaries names libstdc++.so.6: `IO-198 §platform: The files of a release of the recs files`.
- The line on search in the seed says both lists, `UI-157: The reply that lists the records a search finds`. The same line in this system's own AGENTS.md, and its line on starting the service, are the record keeper's to agree.
- Trials by fresh agents, one service with the model itself at a time: one where the word of the proposal is in no record that bears on it, one where the start is refused for the memory, one before a first start.

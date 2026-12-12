---
name: recs-finding-the-change
description: Use when the record keeper wants the reification to follow the standing records, or changes the standing records while the reification is being brought up to them — for systems that keep records as their source of truth.
---

# Finding the Change

## Overview

Find the records accepted or withdrawn since the version of the records the reification last followed, and each place in the reification that cites a withdrawn one. Change nothing in the reification, the records or a version file, but to name a reification modality where AGENTS.md names none. The work ends once the places are named.

**Announce at start:** "I'm using the recs-finding-the-change skill to find the change."

## The process

1. **The version the reification is brought up to** is the latest version of the records, or the one the record keeper names. Never stop short of the latest unless they name one.
2. **Read the system's reification modalities** from its AGENTS.md. Where it names none, ask the record keeper to choose one, and name the one they choose in AGENTS.md.
3. **Read the version the reification last followed** in each reification modality from its docs/reification-[modality].version, and start from the earliest of them, comparing versions as strings. Where a modality's file holds none, ask the record keeper which version the reification there last followed, and go on with their answer. Where the version the record keeper named is earlier than one a modality's file holds, tell them so and ask for a later one: the reification is never brought back to an earlier version.
4. **Find the records of the change:** each record that stands at the version the reification is brought up to and did not stand at the earliest version, and each that stood at the earliest and stands no more. Find every one: the reification is brought up to a version whole, or the version it last followed stays as it is. With recs-db, read the projection of each category, UC, BR, UI, SG, IO, DD, PERF, UL, BC and ADR, at both versions, `recs-db projection KIND --as-of VERSION`, with no `--as-of` for the latest, and compare their identifiers. Where the record keeper named no version, the version the reification is brought up to is the newest of those `recs-db show ID` gives for the records of the change ("Accepted since", "Superseded since", "Retired since"); use that one version from here on, and hand it on.
   - Where no record stands at one version and not the other, tell the record keeper that the reification already follows the records at the version it is brought up to, and hand that version on, to be kept as the one the reification last followed. The work here ends.
5. **Read the state the reification is in** since the earliest version, such as a plan carried out in part, from the system's version control and its plans, and start from there. Read only as much as orients the work.
6. **Find the places:** each place in the reification that cites a record the change superseded or retired, or says a term the change superseded, skipping plans, which keep the citations they were written with; and, in each reification modality's docs/reification-[modality]-map.csv, each row that names such a record, whose place is its file's lines, first to last.
7. **Name each place** to the record keeper, as `references/naming-the-places.md` shows: by its path, one to a line, with the citation of the withdrawn record as the place gives it, or the word it says in quotes. Say that the record no longer stands: where it was superseded, cite each successor with the sections that carry what the cited sections carried, or say that none of it does, and follow a successor withdrawn since on to each record that stands now; where it was retired, say that nothing replaces it. Name a place a map row finds by its file and lines, or its line where the row's first and last are one. Where you find none, say "No place cites a withdrawn record." The work then goes on to reifying the change, with the version the reification is brought up to, the records of the change and the places named.
8. **Where the record keeper changes the standing records** while the reification is being brought up to them, the change now holds those records too: find the version again as in step 4, and find and name the places for those records, keeping the steps already carried out.

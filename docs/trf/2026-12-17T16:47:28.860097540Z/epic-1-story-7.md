---
reviewed: 56e19e197ff79dcf1ecb359e0f736b2ab29ee895
---
1. After a statement Relate refuses, as a mistyped `read`, each read is answered as it was before it, and the service goes on however many are refused, for `UI-122: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db`.
2. recs-db's list gives `projection` --proposed or --as-of, and a call with both is a call made wrongly, for `ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole` and `UI-126: The reply recs-db gives when it is called wrongly`, from inference 28.
3. recs-db's list gives `cites` no --all, and a call with it is a call made wrongly, for `UI-128: The reply that lists a record's edges` and `UI-126: The reply recs-db gives when it is called wrongly`, from inference 29.

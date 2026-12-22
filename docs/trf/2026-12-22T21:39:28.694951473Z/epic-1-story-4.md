---
reviewed: bad42f08d8d095119974fedc872ba1a9c13522e2
---
1. A version given to the service at another offset than UTC, or with fewer digits, is read as the version it names and given back with nine digits and Z, for `ADR-151 §Consequences: Pass each version as a string, to the nanosecond`, `IO-171: A version file` and `UI-130: The reply that names each record standing at one version and not the other`.
2. The service's read of a Cypher statement gives each datetime, one in a node, an edge, a list or a map included, in UTC with nine digits and Z, for `ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond`.

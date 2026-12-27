The binaries of recs-db and the service serve one platform:

- `linux-amd64`: x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`, and
  `libstdc++.so.6` of GCC 13.2 or later

The service needs 7,000 MB of memory free to start, and holds some 4 GB while it
runs. Its first start on a machine downloads 4.1 GB, Lean 4.37.1 and the model
F2LLM-v2-1.7B, and they take 6.7 GB of disk.

`SHA256SUMS` gives the SHA-256 checksum of each. On your machine they go by
`recs-db` and `recs-service`.

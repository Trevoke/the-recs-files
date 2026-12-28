The recs files are skills for your coding agent, and two programs. With them, what
your system does and why is kept as short records. You agree to each one, and your
agent reads them before it changes the system.

These files are the programs: `recs-service`, which holds the records, and
`recs-db`, which reads and changes them. They serve one platform:

- `linux-amd64`: x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`, and
  `libstdc++.so.6` of GCC 13.2 or later

The service needs 7,000 MB of memory free to start, and holds some 4 GB while it
runs. Its first start on a machine downloads 4.1 GB, Lean 4.37.1 and the model
F2LLM-v2-1.7B. With the programs, unpacked, they take some 7.6 GB of disk.

The skills come apart, as a package for
[Claude Code, Codex, pi or Antigravity](https://github.com/Trevoke/the-recs-files#installing).
Install that first: your agent then downloads these files, once you agree.

What is new, and what does not work yet, is in the
[changelog](https://github.com/Trevoke/the-recs-files/blob/v1.0.0-beta.2/CHANGELOG.md).

`SHA256SUMS` gives the SHA-256 checksum of each. On your machine they go by
`recs-db` and `recs-service`.

Each holds the licenses and notices of what is built into it: once it has run, in
`licenses/`, and for Relate in `relate/`, in its folder under
`~/.local/share/the-recs-files/binaries/`.

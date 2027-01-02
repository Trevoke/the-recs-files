You get skills for your coding agent, and two programs. With them, you write down
what your system does and why, in short numbered notes called records. Your agent
drafts them, and none counts until you agree to it. Before your agent changes your
system, it reads the records that matter.

**Start with the skills, not with the files below.** Install the package for
[Claude Code, Codex, pi or Antigravity](https://github.com/the-recs-files/the-recs-files#installing),
open your system's repository, and ask for `recs-kickstart`. Your agent shows you
the command that downloads these files, and runs it once you agree.

**What you need:** x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`, and
`libstdc++.so.6` of GCC 13.2 or later. The service needs 7,000 MB of memory free
to start, and holds some 4.5 GB while it runs. Its first start on a machine
downloads 4.1 GB. With the programs, unpacked, it all takes some 7.6 GB of disk.

**What does not work yet:** there are no programs for macOS, Windows or arm64. The
service has no login, so keep it on your own machine or a network you trust. It
does not go through a proxy at its first start.

**If you used 1.0.0-beta:** your records are org files, which this release does not
convert, and much else has changed: records, how they change, and the skills. Read
"If you used 1.0.0-beta" and "What changed" in the
[changelog](https://github.com/the-recs-files/the-recs-files/blob/v1.0.0-beta.2/CHANGELOG.md)
before you install anything.

**Tell us how it went:** what worked, what did not, and which agent were you
using? Please
[open an issue](https://github.com/the-recs-files/the-recs-files/issues).

The files here are `recs-service`, which holds the records, `recs-db`, which reads
and changes them, and `SHA256SUMS`, with the checksum of each. Once installed, they
go by `recs-service` and `recs-db`. Each holds the licenses and notices of what it
is built from: once it has run, look in `licenses/`, and for Relate in `relate/`,
in its folder under `~/.local/share/the-recs-files/binaries/`.

# worklog: Scala and Blood compared

worklog was first written in Scala and then rewritten in Blood. This file compares the two over several rounds, as the Scala version improves.

| Round | Scala version | What changed |
|---|---|---|
| 1 | Original | Starting point |
| 2 | With transactions | Database writes are grouped instead of saved row by row |

GraalVM is planned as a later round, and maybe Scala Native.

## Results

Middle values. The last column compares Blood with the latest Scala round.

| | Scala, round 1 | Scala, round 2 | Blood | Blood against round 2 |
|---|---|---|---|---|
| **Size** | | | | |
| Program file | 24 MB | 24 MB | 8.8 MB | 2.7× smaller |
| Total, including Java | about 367 MB | about 367 MB | 8.8 MB | about 40× smaller |
| **Startup** (`help`) | 262 ms | 249 ms | 17 ms | 14× faster |
| **Speed** | | | | |
| `report`, May 1 to Dec 22 | 15.9 s | 2.1 s | 0.52 s | 4× faster |
| `compute` | 21.6 s | 1.6 s | 0.48 s | 3× faster |
| `attribute --all` | 11.6 s | 1.7 s | 0.34 s | 5× faster |
| `ingest` into an existing store | 142 s | 46 s | 5.0 s | 9× faster |
| `ingest` into an empty store | 148 s | 44 s | 4.8 s | 9× faster |
| **Peak memory** | | | | |
| `help` | 83 MB | 77 MB | 3.7 MB | 21× less |
| `report` | 513 MB | 508 MB | 99 MB | 5× less |
| `compute` | 484 MB | 480 MB | 89 MB | 5× less |
| `attribute --all` | 435 MB | 304 MB | 73 MB | 4× less |
| `ingest` into an existing store | 1,763 MB | 1,983 MB | 423 MB | 5× less |
| `ingest` into an empty store | 1,971 MB | 2,494 MB | 417 MB | 6× less |

## The rounds

### Round 1: the original

The Scala version saved every row to the database on its own, and SQLite finishes each save on disk before the next one starts. `ingest` and `attribute` also opened a new database connection for every row. `report` was slow for the same reason, because it recalculates and saves all time blocks before it prints.

The Blood version saves each step in one transaction, so it never had this problem. It was therefore about 30 to 45 times faster at the real work, but much of that came from how the Scala version wrote to its database and not from the language.

### Round 2: grouped database writes

**The fix:** `compute` (and so `report`) and `attribute` now save everything in one transaction. `ingest` saves in groups of 10,000 rows. All writes in a transaction share one connection.

**The effect:** `report`, `compute` and `attribute` became 7 to 14 times faster, and `ingest` about 3 times. Startup and size stayed the same, as expected. Memory use changed in both directions, and with so few runs that says little.

The fix also makes the Scala version safer: interrupting `compute` or `attribute --all` no longer leaves half of the results behind.

**What remains:** `ingest` has the largest gap. The Scala version goes through about 692,000 git rows to store about 8,600 commits, while the Blood version reads each repository only once. That is the likely reason, but the time hasn't been profiled.

## How it was measured

- **Computer:** Apple M1 Pro with 32 GB of memory, on 2026-12-26. Scala ran as a `scala-cli` assembly on Java 21.0.9 (Zulu), and Blood as a release build of commit `00d7e3b`, made with Blood 0.0.19.
- **Data:** every version used the same frozen copies of a store with about 28,500 events, a shell history and 2.7 GB of Claude Code sessions. Git repositories were read live.
- **Same results:** the reports, time blocks and automatic decisions were identical in all versions. The imports differed by at most two events, from commits made while the tests ran.
- **Number of runs:** `help` ran 20 times. Blood ran 5 times for everything else. Scala ran 3 times, except for `ingest`: once in round 1 and twice in round 2.

## How to read these numbers

- **Other programs were running.** The computer was busy during all the tests, so small differences mean nothing. Round 1 varied most: `compute` took from 15 to 34 s.
- **Java's share:** the total for Scala includes a full JDK of 343 MB. If Java is installed anyway, compare only the program files. A smaller Java runtime would also narrow the gap.
- **Not just the language:** the two programs are also designed differently, so this doesn't show how fast Scala and Blood are in general. Round 2 shows how much one design choice can matter.
- **Scala's memory use is flexible:** Java takes more memory when the computer has plenty. It might manage with less if a limit is set, which wasn't tried.

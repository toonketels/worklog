# worklog: Scala and Blood compared

worklog was first written in Scala and then rewritten in Blood. Each round compares the two after a change to one or both. The [last table](#all-rounds) has all rounds side by side.

## Round 1: the original

- **Scala:** saved every row to the database on its own. `ingest` and `attribute` also opened a new connection for every row.
- **Blood:** saves each step in one transaction.
- **Result:** Blood is 29 to 45 times faster at the real work, mostly because of how Scala wrote to its database.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 262 ms | 17 ms | 15× faster |
| `report` | 15.9 s | 0.52 s | 31× faster |
| `compute` | 21.6 s | 0.48 s | 45× faster |
| `attribute --all` | 11.6 s | 0.34 s | 34× faster |
| `ingest`, existing store | 142 s | 5.0 s | 29× faster |
| `ingest`, empty store | 148 s | 4.8 s | 31× faster |

## Round 2: grouped writes in Scala

- **Scala:** now saves in transactions, over one connection. `ingest` saves 10,000 rows at a time.
- **Blood:** unchanged.
- **Result:** Scala's `report`, `compute` and `attribute` are 7 to 14 times faster than before, and `ingest` 3 times.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 249 ms | 17 ms | 14× faster |
| `report` | 2.1 s | 0.52 s | 4× faster |
| `compute` | 1.6 s | 0.48 s | 3× faster |
| `attribute --all` | 1.7 s | 0.34 s | 5× faster |
| `ingest`, existing store | 46 s | 5.0 s | 9× faster |
| `ingest`, empty store | 44 s | 4.8 s | 9× faster |

## Round 3: the right ticket for each commit

- **Both, for accuracy:** a commit used to count for the first folder with a ticket in its name, even when it was made elsewhere. Now its message decides, then the branch it was made on, then the merge history.
- **Scala, for speed:** reads each git repository once, instead of once for every worktree. Blood already did.
- **Blood, as a side effect:** holds each commit in memory once instead of once per worktree, so `ingest` takes about half the time and a quarter of the memory.
- **Result:** Scala's `ingest` is 3 times faster than in round 2. The other steps didn't really change.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 252 ms | 20 ms | 13× faster |
| `report` | 2.5 s | 0.55 s | 4× faster |
| `compute` | 1.7 s | 0.52 s | 3× faster |
| `attribute --all` | 1.7 s | 0.34 s | 5× faster |
| `ingest`, existing store | 15.0 s | 2.6 s | 6× faster |
| `ingest`, empty store | 14.4 s | 2.5 s | 6× faster |

## Next

- Scala on GraalVM, and maybe Scala Native.

## All rounds

Blood didn't change between rounds 1 and 2.

| | Scala 1 | Scala 2 | Scala 3 | Blood 1 and 2 | Blood 3 |
|---|---|---|---|---|---|
| **Size** | | | | | |
| Program file | 24 MB | 24 MB | 24 MB | 8.8 MB | 8.8 MB |
| Total, including Java | 367 MB | 367 MB | 367 MB | 8.8 MB | 8.8 MB |
| **Time** | | | | | |
| `help` | 262 ms | 249 ms | 252 ms | 17 ms | 20 ms |
| `report` | 15.9 s | 2.1 s | 2.5 s | 0.52 s | 0.55 s |
| `compute` | 21.6 s | 1.6 s | 1.7 s | 0.48 s | 0.52 s |
| `attribute --all` | 11.6 s | 1.7 s | 1.7 s | 0.34 s | 0.34 s |
| `ingest`, existing store | 142 s | 46 s | 15.0 s | 5.0 s | 2.6 s |
| `ingest`, empty store | 148 s | 44 s | 14.4 s | 4.8 s | 2.5 s |
| **Peak memory** | | | | | |
| `help` | 83 MB | 77 MB | 77 MB | 3.7 MB | 3.5 MB |
| `report` | 513 MB | 508 MB | 489 MB | 99 MB | 126 MB |
| `compute` | 484 MB | 480 MB | 495 MB | 89 MB | 101 MB |
| `attribute --all` | 435 MB | 304 MB | 283 MB | 73 MB | 72 MB |
| `ingest`, existing store | 1,763 MB | 1,983 MB | 2,234 MB | 423 MB | 110 MB |
| `ingest`, empty store | 1,971 MB | 2,494 MB | 2,076 MB | 417 MB | 106 MB |

## How to read these numbers

- **Small differences mean nothing:** other programs were running, and a few percent up or down is normal.
- **Not just the language:** the programs are also designed differently. Rounds 2 and 3 show how much one design choice can matter.
- **Java's share:** the total includes a full JDK of 343 MB. If Java is installed anyway, compare the program files.
- **Scala's memory is flexible:** Java takes more when the computer has plenty. A limit wasn't tried.

## How it was measured

- **Computer:** Apple M1 Pro with 32 GB of memory, on 2026-12-26. Java 21.0.9 (Zulu), Blood 0.0.19.
- **Blood versions:** `00d7e3b` in rounds 1 and 2, `b4d58d5` in round 3.
- **Data:** the same frozen copies every time: a store with about 28,500 events, a shell history and 2.7 GB of Claude Code sessions. Git repositories were read live, so later runs had a few more commits.
- **Same results:** within a round, both programs gave the same reports, time blocks and decisions.
- **Runs:** middle values. `help` ran 20 times and Blood 5 times. Scala ran 3 times, except `ingest`: once in round 1 and twice in round 2.

# worklog: Scala and Blood compared

worklog was first written in Scala and then rewritten in Blood. Each round compares the two after a change to one or both. The [last table](#all-rounds) has all rounds side by side.

## Round 1: the original

- **Scala:** saved every row to the database on its own. `ingest` and `attribute` also opened a new connection for every row.
- **Blood:** saves each step in one transaction.
- **Result:** Blood is about 30 times faster at the real work, mostly because of how Scala wrote to its database.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 281 ms | 21 ms | 14× faster |
| `report` | 18.2 s | 0.61 s | 30× faster |
| `compute` | 16.1 s | 0.52 s | 31× faster |
| `attribute --all` | 9.6 s | 0.34 s | 28× faster |
| `ingest`, existing store | 127 s | 4.1 s | 31× faster |
| `ingest`, empty store | 128 s | 4.1 s | 31× faster |

## Round 2: grouped writes in Scala

- **Scala:** saves in transactions, over one connection. `ingest` saves 10,000 rows at a time.
- **Blood:** unchanged.
- **Result:** Scala's `report`, `compute` and `attribute` are 6 to 9 times faster than before, and `ingest` 3 times.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 252 ms | 21 ms | 12× faster |
| `report` | 2.1 s | 0.61 s | 3.4× faster |
| `compute` | 2.0 s | 0.52 s | 3.7× faster |
| `attribute --all` | 1.6 s | 0.34 s | 4.6× faster |
| `ingest`, existing store | 43 s | 4.1 s | 10× faster |
| `ingest`, empty store | 41 s | 4.1 s | 10× faster |

## Round 3: the right ticket for each commit

- **Both, for accuracy:** a commit used to count for the first folder with a ticket in its name, even when it was made elsewhere. Now its message decides, then the branch it was made on, then the merge history.
- **Scala, for speed:** reads each git repository once, instead of once for every worktree. Blood already did.
- **Blood, as a side effect:** holds each commit in memory once instead of once per worktree. `ingest` takes about 40% less time and a quarter of the memory.
- **Result:** only `ingest` changed. Scala's is 3 times faster than in round 2.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 253 ms | 20 ms | 12× faster |
| `report` | 2.1 s | 0.56 s | 3.8× faster |
| `compute` | 1.8 s | 0.54 s | 3.4× faster |
| `attribute --all` | 1.6 s | 0.39 s | 4.0× faster |
| `ingest`, existing store | 13.1 s | 2.5 s | 5.3× faster |
| `ingest`, empty store | 12.7 s | 2.3 s | 5.6× faster |

## Round 4: reading in parallel

- **Both:** read git, Claude Code and zsh at the same time, and several repositories and session files at once.
- **Scala:** uses the library ox, which needed a newer Scala (3.9.0). The program file grew by 4 MB.
- **Blood:** uses the tasks of its standard library. `ingest` needs about 45% more memory than in round 3.
- **Result:** Scala's `ingest` is almost 4 times faster than in round 3, and Blood's 2 times.
- **Not done:** skipping session files that didn't change. It would save little now, and needs a new database format.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 270 ms | 22 ms | 12× faster |
| `report` | 2.1 s | 0.59 s | 3.5× faster |
| `compute` | 1.7 s | 0.54 s | 3.1× faster |
| `attribute --all` | 1.6 s | 0.33 s | 4.7× faster |
| `ingest`, existing store | 3.7 s | 1.3 s | 2.8× faster |
| `ingest`, empty store | 3.4 s | 1.2 s | 2.9× faster |

## Next

- Scala on GraalVM, and maybe Scala Native.

## All rounds

Blood didn't change between rounds 1 and 2.

| | Scala 1 | Scala 2 | Scala 3 | Scala 4 | Blood 1 and 2 | Blood 3 | Blood 4 |
|---|---|---|---|---|---|---|---|
| **Size** | | | | | | | |
| Program file | 24 MB | 24 MB | 24 MB | 28 MB | 8.8 MB | 8.8 MB | 8.9 MB |
| Total, including Java | 367 MB | 367 MB | 367 MB | 371 MB | 8.8 MB | 8.8 MB | 8.9 MB |
| **Time** | | | | | | | |
| `help` | 281 ms | 252 ms | 253 ms | 270 ms | 21 ms | 20 ms | 22 ms |
| `report` | 18.2 s | 2.1 s | 2.1 s | 2.1 s | 0.61 s | 0.56 s | 0.59 s |
| `compute` | 16.1 s | 2.0 s | 1.8 s | 1.7 s | 0.52 s | 0.54 s | 0.54 s |
| `attribute --all` | 9.6 s | 1.6 s | 1.6 s | 1.6 s | 0.34 s | 0.39 s | 0.33 s |
| `ingest`, existing store | 127 s | 43 s | 13.1 s | 3.7 s | 4.1 s | 2.5 s | 1.3 s |
| `ingest`, empty store | 128 s | 41 s | 12.7 s | 3.4 s | 4.1 s | 2.3 s | 1.2 s |
| **Peak memory** | | | | | | | |
| `help` | 82 MB | 77 MB | 77 MB | 80 MB | 3.7 MB | 3.5 MB | 3.6 MB |
| `report` | 492 MB | 506 MB | 502 MB | 504 MB | 121 MB | 120 MB | 121 MB |
| `compute` | 490 MB | 481 MB | 484 MB | 486 MB | 100 MB | 98 MB | 104 MB |
| `attribute --all` | 430 MB | 297 MB | 306 MB | 301 MB | 74 MB | 73 MB | 72 MB |
| `ingest`, existing store | 2,080 MB | 2,287 MB | 2,423 MB | 2,583 MB | 420 MB | 101 MB | 147 MB |
| `ingest`, empty store | 1,537 MB | 2,191 MB | 1,974 MB | 2,662 MB | 419 MB | 93 MB | 137 MB |

## How to read these numbers

- **Differences below about 15% mean nothing:** other programs were running. `help`, `report`, `compute` and `attribute` didn't change in Blood, and show how much the numbers move by themselves.
- **Not just the language:** the programs are also designed differently. Most of what Scala gained came from design choices.
- **Java's share:** the total includes a full JDK of 343 MB. If Java is installed anyway, compare the program files.
- **Scala's memory is flexible:** Java takes more when the computer has plenty. A limit wasn't tried.

## How it was measured

- **Computer:** Apple M1 Pro with 32 GB of memory, on 2026-12-26. Java 21.0.9 (Zulu), Blood 0.0.19.
- **In turns:** all versions were timed in one session of 15 minutes, taking turns in random order, so that they met the same conditions.
- **Runs:** middle values of 5 runs, and of 20 for `help`. The slow versions ran less often: Scala 1 ran 3 times, and once for `ingest`. Scala 2 ran twice for `ingest`.
- **Blood versions:** `00d7e3b` in rounds 1 and 2, `b4d58d5` in round 3, `308df30` in round 4.
- **Data:** the same frozen copies every time: a store with about 28,500 events, a shell history and 2.7 GB of Claude Code sessions. Git repositories were read live.
- **Same results:** within a round, both programs stored the same events, apart from commits made during the first tests, and made the same decisions.

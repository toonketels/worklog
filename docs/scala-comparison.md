# worklog: Scala and Blood compared

worklog was first written in Scala and then rewritten in Blood. Each round compares the two after a change to one or both.

![Blood vs. Scala over seven rounds. Importing everything went from 127 s to 1.4 s in Scala and from 4.1 s to 1.3 s in Blood. Blood is 1.1 to 1.8 times faster than the closest Scala build.](blood-vs-scala.png)

## Summary

- **Scala:** the four commands that do the real work went from about 3 minutes to 3.7 s together, 46 to 50 times faster. Most of that came from how it writes to its database and reads git.
- **Blood:** went from 5.6 s to 2.6 s. It had the grouped writes from the start.
- **Now:** Blood is 1.1 to 1.8 times faster than the closest Scala build at the real work, starts in 3 ms, and needs about 10% less memory for `ingest`.
- **The image:** its title, the line chart and the 90× use the numbers in the tables. The rest comes from a second run of round 7, so it can differ a little.

## All rounds

Blood didn't change between rounds 1 and 2, or between rounds 4 and 6. Scala 5 is on GraalVM, and Scala 6 and 7 are Scala Native.

| | Scala 1 | Scala 2 | Scala 3 | Scala 4 | Scala 5 | Scala 6 | Scala 7 | Blood 1 and 2 | Blood 3 | Blood 4 to 6 | Blood 7 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Size** | | | | | | | | | | | |
| Program file | 24 MB | 24 MB | 24 MB | 28 MB | 54 MB | 9.4 MB | 9.4 MB | 8.8 MB | 8.8 MB | 8.9 MB | 8.9 MB |
| Total, including Java | 367 MB | 367 MB | 367 MB | 371 MB | 54 MB | 9.4 MB | 9.4 MB | 8.8 MB | 8.8 MB | 8.9 MB | 8.9 MB |
| **Time** | | | | | | | | | | | |
| `help` | 236 ms | 209 ms | 209 ms | 236 ms | 7 ms | 4 ms | 4 ms | 3 ms | 3 ms | 3 ms | 3 ms |
| `report` | 18.2 s | 2.1 s | 2.1 s | 2.1 s | 0.91 s | 1.1 s | 1.1 s | 0.61 s | 0.56 s | 0.59 s | 0.52 s |
| `compute` | 16.1 s | 2.0 s | 1.8 s | 1.7 s | 0.77 s | 0.80 s | 0.81 s | 0.52 s | 0.54 s | 0.54 s | 0.50 s |
| `attribute --all` | 9.6 s | 1.6 s | 1.6 s | 1.6 s | 0.70 s | 0.40 s | 0.39 s | 0.34 s | 0.39 s | 0.33 s | 0.31 s |
| `ingest`, existing store | 127 s | 43 s | 13.1 s | 3.7 s | 4.0 s | 2.4 s | 1.4 s | 4.1 s | 2.5 s | 1.3 s | 1.3 s |
| `ingest`, empty store | 128 s | 41 s | 12.7 s | 3.4 s | 4.3 s | 2.4 s | 1.3 s | 4.1 s | 2.3 s | 1.2 s | 1.1 s |
| **Peak memory** | | | | | | | | | | | |
| `help` | 82 MB | 77 MB | 77 MB | 80 MB | 11 MB | 6.5 MB | 6.5 MB | 3.7 MB | 3.5 MB | 3.6 MB | 3.6 MB |
| `report` | 492 MB | 506 MB | 502 MB | 504 MB | 136 MB | 790 MB | 789 MB | 121 MB | 120 MB | 121 MB | 105 MB |
| `compute` | 490 MB | 481 MB | 484 MB | 486 MB | 134 MB | 580 MB | 580 MB | 100 MB | 98 MB | 104 MB | 87 MB |
| `attribute --all` | 430 MB | 297 MB | 306 MB | 301 MB | 101 MB | 158 MB | 158 MB | 74 MB | 73 MB | 72 MB | 66 MB |
| `ingest`, existing store | 2,080 MB | 2,287 MB | 2,423 MB | 2,583 MB | 967 MB | 3,253 MB | 414 MB | 420 MB | 101 MB | 147 MB | 135 MB |
| `ingest`, empty store | 1,537 MB | 2,191 MB | 1,974 MB | 2,662 MB | 933 MB | 3,252 MB | 414 MB | 419 MB | 93 MB | 137 MB | 127 MB |

## Round 1: the original

- **Scala:** saved every row to the database on its own. `ingest` and `attribute` also opened a new connection for every row.
- **Blood:** saves each step in one transaction.
- **Result:** Blood is about 30 times faster at the real work, mostly because of how Scala wrote to its database.

| | Scala | Blood | Blood is |
|---|---|---|---|
| Startup (`help`) | 236 ms | 3 ms | 84× faster |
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
| Startup (`help`) | 209 ms | 3 ms | 75× faster |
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
| Startup (`help`) | 209 ms | 3 ms | 74× faster |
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
| Startup (`help`) | 236 ms | 3 ms | 84× faster |
| `report` | 2.1 s | 0.59 s | 3.5× faster |
| `compute` | 1.7 s | 0.54 s | 3.1× faster |
| `attribute --all` | 1.6 s | 0.33 s | 4.7× faster |
| `ingest`, existing store | 3.7 s | 1.3 s | 2.8× faster |
| `ingest`, empty store | 3.4 s | 1.2 s | 2.9× faster |

## Round 5: Scala as a native program

- **Scala:** the code of round 4, compiled by GraalVM to a program that doesn't need Java.
- **Blood:** unchanged.
- **Result:** Scala now starts in 7 ms. `report`, `compute` and `attribute` take half the time, with about a quarter to a third of the memory.
- **But:** `ingest` is about 10% slower than on Java, with less than half the memory. Why hasn't been looked into.

| | Scala on Java | Scala on GraalVM | Blood | Blood against GraalVM |
|---|---|---|---|---|
| Startup (`help`) | 236 ms | 7 ms | 3 ms | 2.4× faster |
| `report` | 1.7 s | 0.91 s | 0.52 s | 1.7× faster |
| `compute` | 1.4 s | 0.77 s | 0.49 s | 1.6× faster |
| `attribute --all` | 1.4 s | 0.70 s | 0.32 s | 2.2× faster |
| `ingest`, existing store | 3.5 s | 4.0 s | 1.3 s | 3.0× faster |
| `ingest`, empty store | 4.0 s | 4.3 s | 1.2 s | 3.6× faster |
| Program, with Java if needed | 371 MB | 54 MB | 8.9 MB | 6× smaller |
| Peak memory, `report` | 501 MB | 136 MB | 104 MB | 1.3× less |
| Peak memory, `ingest` | 2,670 MB | 967 MB | 149 MB | 6× less |

## Round 6: Scala Native

- **Scala:** the code of round 4, compiled by Scala Native. It uses the SQLite of macOS, and the program `curl` for Jira.
- **Blood:** unchanged. SQLite and HTTP are part of the program.
- **Result:** the fastest Scala for `attribute` and `ingest`. `report` is about 20% slower than on GraalVM.
- **But:** it needs the most memory of the native programs, over 3 GB for `ingest`.

| | Scala on GraalVM | Scala Native | Blood | Blood against Scala Native |
|---|---|---|---|---|
| Startup (`help`) | 7 ms | 4 ms | 3 ms | 1.3× faster |
| `report` | 0.92 s | 1.1 s | 0.52 s | 2.1× faster |
| `compute` | 0.78 s | 0.80 s | 0.49 s | 1.6× faster |
| `attribute --all` | 0.70 s | 0.40 s | 0.32 s | 1.2× faster |
| `ingest`, existing store | 4.0 s | 2.4 s | 1.3 s | 1.9× faster |
| `ingest`, empty store | 4.0 s | 2.4 s | 1.2 s | 2.0× faster |
| Program | 54 MB | 9.4 MB | 8.9 MB | about the same |
| Peak memory, `report` | 133 MB | 790 MB | 104 MB | 8× less |
| Peak memory, `ingest` | 988 MB | 3,253 MB | 146 MB | 22× less |

## Round 7: less memory

- **Scala, all three builds:** turned every line of the Claude Code files into text, and kept whole records until the end of a file. Now it checks the raw bytes first and keeps only the fields it needs. Blood already did.
- **Both:** skip lines that hold the result of a tool, which can never be a prompt. In Blood that saves about 7% of the memory, and no measurable time.
- **Result:** only `ingest` changed. Scala Native needs an eighth of the memory and 40% less time, and comes within 10% of Blood for an existing store.
- **GraalVM** needs almost as little memory as Blood, and is now faster than Java at `ingest` too.

| | Scala on Java | Scala on GraalVM | Scala Native | Blood | Blood against Scala Native |
|---|---|---|---|---|---|
| Startup (`help`) | 222 ms | 7 ms | 4 ms | 3 ms | 1.3× faster |
| `report` | 1.8 s | 0.93 s | 1.1 s | 0.52 s | 2.1× faster |
| `compute` | 1.4 s | 0.79 s | 0.81 s | 0.50 s | 1.6× faster |
| `attribute --all` | 1.4 s | 0.71 s | 0.39 s | 0.31 s | 1.2× faster |
| `ingest`, existing store | 3.0 s | 2.2 s | 1.4 s | 1.3 s | 1.1× faster |
| `ingest`, empty store | 2.8 s | 2.2 s | 1.3 s | 1.1 s | 1.2× faster |
| Program, with Java if needed | 371 MB | 54 MB | 9.4 MB | 8.9 MB | about the same |
| Peak memory, `report` | 508 MB | 136 MB | 789 MB | 105 MB | 8× less |
| Peak memory, `ingest` | 652 MB | 148 MB | 414 MB | 135 MB | 3× less |

## How to read these numbers

- **Differences below about 15% mean nothing** between two rounds: other programs were running. `report`, `compute` and `attribute` didn't change in Blood, and show how much the numbers move by themselves.
- **Rounds 5 to 7 were timed later,** when the computer was calmer. Their own tables are the fair comparison, because the other versions in them were timed again.
- **Scala 1 varies the most.** All versions of round 7 were timed once more, together with Scala 1. Round 7 came out the same within about 3%, but Scala 1 took 28.7 s for `report` instead of 18.2 s, and 25.2 s for `compute` instead of 16.1 s. `report`, `compute`, `attribute` and `ingest` together went from 171 s to 3.7 s by the tables here, and from 183 s to 3.7 s in that second run: 46 to 50 times faster.
- **Not just the language:** the programs are also designed differently. Most of what Scala gained came from design choices.
- **Java's share:** in rounds 1 to 4 the total includes a full JDK of 343 MB. If Java is installed anyway, compare the program files.
- **Scala's memory is flexible:** Java takes more when the computer has plenty. A limit wasn't tried.

## How it was measured

- **Computer:** Apple M1 Pro with 32 GB of memory, on 2026-12-26. Java 21.0.9 (Zulu), GraalVM CE for JDK 25, Blood 0.0.19.
- **In turns:** the versions took turns in random order, so that they met the same conditions. There was one session for rounds 1 to 4, and one each for rounds 5, 6 and 7. In round 7, other programs got in the way, so a pass counted only if two unchanged versions (Scala 6 and Blood 6) ran at their usual speed.
- **Startup:** timed separately for all versions, 40 runs each, because measuring memory at the same time adds more than 10 ms.
- **Runs:** middle values of 5 runs. The slow versions ran less often: Scala 1 ran 3 times, and once for `ingest`. Scala 2 ran twice for `ingest`.
- **Blood versions:** `00d7e3b` in rounds 1 and 2, `b4d58d5` in round 3, `308df30` in rounds 4 to 6, `39274ea` in round 7.
- **Data:** the same frozen copies every time: a store with about 28,500 events, a shell history and 2.7 GB of Claude Code sessions. Git repositories were read live.
- **Same results:** within a round, both programs stored the same events, apart from commits made during the first tests, and made the same decisions.

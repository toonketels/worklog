# worklog: Scala and Blood compared

Measured on 2026-12-26 on an Apple M1 Pro with 32 GB of memory. The Scala version is the `scala-cli` assembly running on Java 21 (Zulu). The Blood version is a release build of commit `00d7e3b`, made with Blood 0.0.19.

| | Scala | Blood | Difference |
|---|---|---|---|
| **Size** | | | |
| Program file | 24 MB | 8.8 MB | 2.7× smaller |
| Total, including Java | about 367 MB | 8.8 MB | about 40× smaller |
| **Startup** (`help`) | 245 ms | 18.5 ms | 13× faster |
| **Speed** | | | |
| `report`, May 1 to Dec 22 | 25.0 s | 0.50 s | 50× faster |
| `ingest` into an existing store | 129 s | 4.1 s | 32× faster |
| `ingest` into an empty store | 138 s | 4.1 s | 33× faster |
| **Peak memory** | | | |
| `help` | 80 MB | 3.7 MB | 22× less |
| `report` | 474 MB | 114 MB | 4× less |
| `ingest` into an existing store | 2,578 MB | 426 MB | 6× less |
| `ingest` into an empty store | 1,278 MB | 419 MB | 3× less |

## How to read these numbers

- **Same work:** both programs ran on copies of the same data, including 2.7 GB of Claude Code sessions. They ended with the same number of events (16,805), and the reports were the same length.
- **Java's share:** the total for Scala includes a full JDK of 343 MB. If Java is installed anyway, compare only the program files. A smaller Java runtime would also narrow the gap.
- **Not just the language:** the speedup also comes from the redesign, for example reading each git repository only once. It doesn't show that Blood itself is 50 times faster than Scala.
- **Scala's memory use is flexible:** Java takes more memory when the computer has plenty. It might manage with less if a limit is set, which wasn't tried.
- **Number of runs:** the Scala imports ran once each and its report twice (22 and 28 s). Scala's `help` figure is the middle value of 20 runs, and the Blood figures are middle values of 4 to 20 runs. The gaps are far larger than the variation between runs.

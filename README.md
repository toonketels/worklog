# worklog

[![Blood vs. Scala over seven rounds. Importing everything went from 127 s to 1.4 s in Scala and from 4.1 s to 1.3 s in Blood. Blood is 1.1 to 1.8 times faster than the closest Scala build.](docs/blood-vs-scala.png)](docs/scala-comparison.md)

*worklog was first written in Scala. [The comparison](docs/scala-comparison.md) shows how the two versions differ in speed, size and memory.*

worklog estimates how many hours you spent on each ticket. You don't start or stop a timer: it reads the traces your work already leaves, which are your git commits, your Claude Code prompts and your zsh history.

```console
$ worklog report --from 2026-05-04 --to 2026-05-05
2026-05-04  PROJ-12          2.4
2026-05-04  OPS-3            1.9
2026-05-04  (unresolved)     0.6
2026-05-04  total            4.9
2026-05-05  PROJ-12          1.1
2026-05-05  PROJ-14          1.0
2026-05-05  (unresolved)     1.3
2026-05-05  total            3.4
```

Tickets are recognised by their key, such as `PROJ-12`. You don't need Jira, but worklog can look up titles and parent stories there. Everything it collects stays in one file on your computer.

## How it works

1. **Collect.** Each commit, prompt and shell command is an event with a time.
2. **Decide.** Rules look for a ticket in a commit's message, in the branch it was made on or merged from, and in the text, the branch or the repository of a prompt. Git forgets after a while on which branch a commit was made, so run `worklog update` now and then: worklog remembers it. If the day has just one ticket in a repository, the rest of that day's commits and prompts there are taken to be for it. An event that still has no ticket counts for the nearest event in its block that has one.
3. **Add up.** Events close together form a block of work. A pause longer than `gap_minutes` (60) ends the block. Each event gets the time since the event before it, and the first one gets `pad_minutes` (15).

So the hours are estimates. A lunch break of 50 minutes counts as work, and what you do after the last event of a block doesn't count.

When nothing decides what a block was for, its time is `(unresolved)`. `worklog explain 2026-05-04` shows what the hours of a day are based on. `worklog resolve` asks you about the unclear blocks, and your answers go before the rules. Time that you say was not for a ticket gets the row `(non-feature)`.

## Install

worklog runs on Macs with Apple silicon and should run on Linux. Only the Mac has been tested.

You build it from source with [Blood](https://github.com/anomalyco/blood); install that first. worklog needs Blood 0.0.30. Blood is still changing, so another version may not build it. If you have an older one, `blood` asks to download 0.0.30 and uses it for worklog only. A newer one can refuse to; then put `BLOOD_TOOLCHAIN=0.0.30` before each `blood` command.

```sh
git clone https://github.com/toonketels/worklog
cd worklog
blood pkg fetch
blood build -o ./worklog
mkdir -p ~/.local/bin
cp worklog ~/.local/bin/
export PATH="$HOME/.local/bin:$PATH"
```

`blood pkg fetch` downloads the libraries. The build takes a minute or two. Put the last line in your `~/.zshrc` too if `~/.local/bin` isn't in your `PATH` yet.

If the build on a Mac stops with `dlopen refused` and a path that ends in `libLLVM.dylib`, Blood found an LLVM from Homebrew that it can't use. Make it use Apple's compiler, then run the lines above again from `blood build` on:

```sh
export BLOOD_CC=/usr/bin/clang BLOOD_RELEASE_CC=/usr/bin/clang
```

## First run

```sh
worklog init
```

This writes `~/.config/worklog/config.toml`, with an explanation of every setting. Fill in at least the folders that hold your repositories and the keys that your tickets start with, and check `author`: it must be the name or email address in your commits. `init` takes it from git when it can.

```toml
[sources.git]
roots = ["~/code"]
author = "Ada Example"

[tracker.jira]
project_keys = ["PROJ", "OPS"]
```

Without Jira, `site` and `email` can keep their placeholders.

If you use zsh, read [Shell history](#shell-history) before you go on. Then read your sources and see the hours:

```sh
worklog update
worklog report
```

Run these two again whenever you want to know where your time went. `update` stores each event only once.

`worklog help` lists all commands, and `worklog help recipes` tells what to type in common situations.

### Shell history

Shell commands count only when zsh saves their times. It does when the lines in `~/.zsh_history` start with a colon and a number, such as `: 1777885800:0;make test`. Otherwise turn it on with `setopt extended_history`.

**Move the old history away when you do.** Otherwise zsh gives every old command the current time, and worklog stores them all at that one wrong moment. Do this before the first `worklog update`, because worklog never deletes events. Close all other terminals first, then run:

```sh
mv ~/.zsh_history ~/.zsh_history.old
setopt extended_history
echo 'setopt extended_history' >> ~/.zshrc
```

New shells no longer know your old commands. If you turned the option on earlier without moving the file, set `start_date` to a day after that. This also leaves out the commits and prompts from before that day.

## Settings

`worklog help config` explains every setting. The ones to know first:

- `start_date`: the first day to read. `init` sets it to 30 days ago.
- `gap_minutes` and `pad_minutes`: see [How it works](#how-it-works).
- `[sources.git]`, `[sources.claude]` and `[sources.zsh]`: a source is read only when its table is in the config. Delete a table to turn that source off.

### Jira

Looking things up in Jira is optional, but keep the table `[tracker.jira]`: it holds `project_keys`, and worklog can't recognise tickets without those. `worklog jira-sync` looks up the titles and parents of your tickets, so that reports show titles and can add up hours per story. Fill in `site` and `email` below `[tracker.jira]`, and provide an API token in one of two ways:

- Set the environment variable `JIRA_API_TOKEN`. If you type the token in a command, it ends up in your shell history, and worklog reads that.
- Set `token_command` to a program that prints the token, for example from a password manager. `worklog help config` shows how to use the macOS Keychain.

The variable goes before the command. If Jira doesn't accept your login, `jira-sync` tells you so and stores nothing. worklog never stores the token, and refuses a config with a `token` setting.

## Your data

**What is stored.** One SQLite file holds the subject line of your commits, the first 120 characters of each prompt, the keys of all tickets in the whole prompt, and your complete shell commands, with their times and the names of repositories and branches. It also holds your own decisions and labels, and what Jira said about your tickets. All of it is plain text. **If you ever typed a password or another secret in a command or a prompt, it can be in this file.**

**Who can read it.** worklog creates the file so that only you can read it. It doesn't encrypt it.

**Network.** Only `worklog jira-sync` uses the network. It sends your email address, the API token and the keys of your tickets to the `site` in your config. The connection is encrypted by [AWS-LC](https://github.com/aws/aws-lc), Amazon's cryptography library, which the build downloads. Blood's code around it hasn't been audited. Private network addresses are refused, so a Jira on such an address doesn't work.

**Other programs.** worklog runs `git` to read your commits, and `init` asks it for your name. `jira-sync` also runs the program in `token_command`, if you set one and `JIRA_API_TOKEN` isn't set.

**Where it is.** `worklog db path` prints the path, normally `~/.local/share/worklog/worklog.db`. The file itself can't be a symbolic link: give the real path instead.

**Backup.** The database is in SQLite's WAL mode, so there can be a `worklog.db-wal` and a `worklog.db-shm` next to it. The newest data can be in the `-wal` file, so don't copy only `worklog.db`. This makes a complete copy:

```sh
sqlite3 "$(worklog db path)" ".backup worklog-copy.db"
```

Or copy all of these files while no worklog runs. The copy is as private as you make it: `sqlite3` may create it so that others can read it.

## The code

| Folder | May use | Holds |
|---|---|---|
| `core` | nothing | the types that all layers use, the rules, and how reports look |
| `store` | `core` | all SQL |
| `integrations` | `core` | git, Claude Code, zsh and Jira |
| `cli` | all of the above | settings, commands and help |

In `cli`, only `config.blood` and `wire.blood` may name `integrations`. `main.blood` only starts `cli`. `layers_tests.blood` checks these rules.

Before you send a change, run the tests and the checks, build, and run a script that tries the built program with closed input and output:

```sh
blood test
blood check
blood build -o ./worklog
checks/closed_streams.sh ./worklog
```

### Adding a source

A source turns something with a time into events. `integrations/zsh.blood` is a small example.

1. Add a file to `integrations/` with a struct for the settings and a function that returns the events as `RawEvent`s. `core/api.blood` describes that type and the `Sources` service. An event needs an `external_id` that stays the same each time it is read.
2. In `integrations/builtin.blood`, add the source to `list`, with the rules that apply to it, and to `scan`.
3. In `cli/config.blood`, add its settings to `SETTINGS`, a field to `Config`, and a function that reads its table.
4. In `cli/wire.blood`, pass the settings to `Sources.BuiltIn`, in both places.
5. Name the source where the help lists them: `cli/args.blood`, `cli/help.blood` and `cli/help_texts.blood`. Then build, and run `./worklog help agents > AGENTS.md`.

`blood check` and `blood test` point out most of what you forget.

## Licence

[MIT](LICENSE)

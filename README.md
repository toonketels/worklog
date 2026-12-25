# worklog

Estimate how many hours you spent on each ticket, from traces your work already leaves behind.

> **Status: early development.** The tool doesn't work yet. This page describes where it is going.

## The idea

You commit code, prompt a coding assistant and run shell commands all day. Each of those has a time, and many mention a ticket or a branch. worklog collects them, groups them into blocks of work and works out which ticket each block belongs to. You don't start or stop a timer.

## Planned for the first version

- **Sources:** git commits, Claude Code prompts and zsh history.
- **Reports:** hours per ticket, per day or in total, as text or CSV.
- **Explanations:** for any day, see which events its hours are based on.
- **Corrections:** assign unclear blocks yourself. Your decisions are kept when everything else is recalculated.
- **Jira (optional):** look up ticket titles and parent stories.

Daily use will be two commands:

```sh
worklog update
worklog report
```

## Your data

- Everything is stored in one SQLite file on your own computer.
- That file will contain shell commands and excerpts of your prompts as plain text, so treat it as private.
- Only the optional Jira lookup will use the network.

## Platforms

worklog is written in [Blood](https://github.com/anomalyco/blood). It is being built for Macs with Apple silicon and for Linux.

## License

[MIT](LICENSE)

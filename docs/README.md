# ulook 1.0.11 — Design documents

## State

| Item | State |
|---|---|
| Decisions | all made: D1 to D111 |
| Script | `ulook`, in the project's folder |
| Tests | level 1: `tests/run.sh`, 250 passed. Level 2: passed on clean Debian 13, the next release and sid. Level 3: passed on one real machine |
| README | written, with `screenshots/` |
| Published | <https://github.com/b1ack0p/ulook>, version 1.0.11 |
| Open | C18 (next Ubuntu release), the rest of level 3 (07-verification 7.6) |

## Purpose

One script that puts the UI and UX of the matching official Ubuntu
release on top of Debian with GNOME, in a separate desktop session,
without changing Debian.

## Documents

| File | Answers |
|---|---|
| [01-rules.md](01-rules.md) | What must always hold |
| [02-scope.md](02-scope.md) | What "UI and UX" covers, what stays Debian's, which systems are supported |
| [03-parts.md](03-parts.md) | Which Ubuntu packages are used, what each gives, what is left out |
| [04-decisions.md](04-decisions.md) | Every decision, by subject; what each command does |
| [05-structure.md](05-structure.md) | Where files live and how the Ubuntu session finds them |
| [06-algorithm.md](06-algorithm.md) | Commands, steps, layout of the script |
| [07-verification.md](07-verification.md) | Facts read from packages; the checks and their results; what is open |
| [08-notices.md](08-notices.md) | Disclaimer, notice on unsupported Ubuntu releases, known issue |
| [10-readme-plan.md](10-readme-plan.md) | Form of the project's README, and what each section must agree with |
| [11-exceptions.md](11-exceptions.md) | Every exception to a rule, the rule it departs from, and why |

There is no document 9: it was the guide for the first manual checks.
That guide and the record of every run of the checks, with the
findings numbered 1 to 121, are working files of the project and are
not published.

## Where a thing is stated

Each thing is stated once; the other documents point to it.

| Thing | Stated in |
|---|---|
| Rules and their exceptions | 01, 11 |
| Decisions | 04 |
| What comes, comes in part, does not come | the project's `README.md`, sections 7 to 9 |
| Paths and generated files | 05 |
| What each command does, step by step | 06 |
| Result of each check | 07, table 7.2 |
| Texts shown to the user as notices | 08 |

## Conventions

- All documents, the script, its comments and its messages are in
  plain, formal English. They hold no personal data.
- "Official release" means a version that its maker has published as
  final. A version in development is never one; a release whose
  support has ended still is.
- Facts about Debian and Ubuntu are taken from packages in the official
  archives or from a clean installation in a virtual machine, and from
  nowhere else.
- "Decided" marks what is settled; it is changed only by a new
  decision.

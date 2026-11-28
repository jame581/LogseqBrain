# The brain helper — command reference

A routine load or save does **not** need this file: every SKILL.md carries the invocation block, and brain-load and brain-save name the commands they use. Read it for a rare command, or as a maintainer.

Every brain skill does its mechanical work with one POSIX `sh` script, rather than improvised shell: measuring sections, the digest Map and caps, scoped search, format lint, the journey-log line. The script is exact where hand arithmetic drifts, and one call replaces several.

## How to call it

The script is `<this skill's base directory>/../_shared/bin/brain`. Always run it through `sh`, never directly:

- **Bash-capable host** (Claude Code, Cowork, Gemini or Copilot CLI): `sh "<path>/brain" <command> …` with the Bash tool.
- **PowerShell-only host on Windows:** `& "$(Split-Path (Split-Path (Get-Command git).Source))\bin\bash.exe" "<path>/brain" <command> …`. This assumes `git` resolves to `Git\cmd\git.exe`, the Git for Windows default.
- **Neither works:** stop and tell the user *"logseq-brain needs Git for Windows (Git Bash) — https://git-scm.com/download/win"*. There is no prose fallback.

**Quote text arguments in single quotes.** Inside double quotes the shell runs backticks and expands `$` before the helper sees the text, so a summary like ``fixed `a` for $HOME`` would arrive mangled. A `'` inside the text becomes `'\''`.

## The graph

The script resolves the graph itself: `--graph DIR`, then `LOGSEQ_BRAIN_PATH`, then `graphPath` in the user config file.
- **`--graph` may appear anywhere** on the line, before or after the command and its arguments. `--graph` given twice, or with an empty value, is an error (exit 2).
- `--` ends flag parsing: `brain search -- '--graph'` searches for the literal text.
- `brain info` prints `graph:` (the folder for your own Read, Edit and Write calls) and `graph-source:`. The composites print the same lines under `== info`.
- In Cowork, always pass `--graph <connected folder>`.
- On exit 2 with `graph not resolved`, follow `skills/_shared/path-resolution.md`, then pass `--graph` to every call.

## Commands

| Command | Use it for |
|---|---|
| `load <page> [--mode digest\|full]` | A load in one call: `info`, the digest, today's journal mentions, and the `(digest)` activity line when the page has a digest. `--mode full`: the section table and a `full-budget:` line instead, and no activity line. |
| `save-begin <page> [--also FILE…]` | The start of a save: baselines for the page, `pages/Index.md`, today's journal and each `--also` file; the digest; `== open` (the page-top `open::` items, one `open:` line each, and when `open-checked::` was last set, with ` · ask` when never or over 30 days); the newest Session Log entry; Current Plan; the Edit anchors (`index:`, `sessions:`). It writes a per-page manifest. **A rerun resets the baselines**, so run it once, before the first Edit. |
| `save-finish <page> [--summary T] [--index T]` | The end of a save. It validates first and writes nothing on a refusal: the texts, the caps, and a dry-run Map on every digest-bearing page in the manifest. Then it writes the `## Sessions` bullet and the Index parenthetical, applies each Map, and checks every baselined file. Last comes the activity line, deferred while a new error-tier finding stands. |
| `info` | `graph:`, `graph-source:`, the version and the awk in use |
| `digest <page>` | The property block, the whole `## Digest`, and the `map:` / `digest:` / `drift:` / `staleness:` / `coverage:` lines. With no digest: the section table instead. |
| `digest <page> --apply` | Rotation, doctor, init: rewrite **only** the Map line from measurement, then report caps and lint. Never hand-edit the Map line. |
| `journal <page> [--date d]` | That page's mentions in a journal, shrunk to ~2 KB, with coverage |
| `sections <page> [--baseline FILE…]` | Section sizes, plus baselines for `check`. **Side effect:** it (re)saves the baselines `check` diffs against. |
| `read <page> '<section>' [--max B]` | A whole section, if it is under the cap (default 8 KB). `'X'`, `'## X'` and `'- ## X'` name the same section. |
| `tail <page> '<section>' [--entries N] [--max B]` | The newest dated entries, byte-bounded, never zero |
| `search '<term>' [--page P] [--section S] [--context N]` | Counts first. Hits only when there are ≤ 20 and they fit in 4 KB; context windows only up to 8 KB. Never searches `logseq/`. |
| `links <page> [--context N] [--max B]` | Backlinks (`[[page]]`, `#[[page]]`; a bare task ID means `Tasks/<ID>`) and plain mentions, counts first, newest journal first. Hit lines only when there are ≤ 20 and they fit in 4 KB; context windows only up to `--max` (default 8 KB). The page need not exist. |
| `where <key>[::<value>] [--page P]` | Property lines `key:: value` (key case-insensitive; with `::value`, a case-insensitive substring of the value), outside backticks and fences. `where: N in M files`, then `file:line<TAB>key:: value` when there are ≤ 20 and they fit in 4 KB, else per-file counts (30 files at most, then `+K more files`). Never reads `logseq/`. |
| `rotate <page> [--apply]` | Run it after `save-finish` (it resets the page's baselines). Plans moving the oldest `## Session Log` entries of a `Projects/` or `Tasks/` page to `<page>/SessionArchive`. Dry run prints `session-log: B B, E entries (trigger 32768 B)`, one `move: <date><TAB><bytes>` per moving entry, then `plan: move N entries, X → <archive>; keep K (Y)` (Y = the section after the move, aimed at 16 KB, at least 5 dated entries kept; `; stopped at an undated bullet (line N)` when an undated bullet ended the run), or `plan: nothing to rotate (under trigger)` / `(only K dated entries)`. Both modes refuse (exit 2) a log that looks newest-first and an undated top-level bullet indented unlike the entry above it (mixed indentation). Entries are top-level bullets starting `yyyy-MM-dd`, `### yyyy-MM-dd` or `[[yyyy-MM-dd`. `--apply` moves them verbatim under the archive's `## Archived Session Log` (creating the archive with its fixed header when missing), adds the `Older entries:` marker once (after the heading's own property lines), verifies the move, writes both files or neither, then remaps the Map and checks both files: `rotated: N entries, X → <archive file>; kept K (Y)`, the Map line (`map: no digest` when there is none), the check. Exit 1 when the check has error-tier findings (warn-only exits 0; pre-existing text carried over is reported, never fixed); 2 on a refusal before the move, nothing written (non-bullet `## Session Log` heading, depth mismatch with the archive, archive without `## Archived Session Log`, two `- Map:` lines, a rerun after an interrupted rotation, a page changed meanwhile, fenced code in a moved entry when the archive's indent unit differs, an unclosed fence in the archive). A Map failure after the move says `the entries were moved, but the Map was not remapped` and names the fix (`brain digest <page> --apply`). Archive pages and other pages are refused (exit 2). |
| `check <file…>` | After writing: lint only what was added since the baseline, with a `fix <rule>:` hint per rule that fired |
| `lint [--all \| files…]` | Every rule over whole files (brain-doctor) |
| `status` | One TSV row per project and task page (brain-status) |
| `activity '<line>'` | The journey-log line in today's journal (`HH:MM` added for you). One line, linted first: an error-tier finding (`#44`, `{{x}}`, …) or a line break is refused (exit 2) and nothing is written. |

## Reading its output

- One fact per line; paths are graph-relative.
- A composite's output is its parts' output, each headed by a `== <name>` line.
- Commands that return content end with a `coverage:` line. **Quote it** when you present the content: it is your truncation-honesty statement.
- Exit **0** clean · **1** findings (read and act on them) · **2** usage or environment error (a one-line reason on stderr: act on it, don't retry blindly). A composite exits with the worst of its parts.
- **Never recompute what it printed.** Its figures are the figures.
- Writers on one graph take turns. `graph busy` (exit 2) means another run held the lock for 30 s. If none is running, delete the lock file it names and rerun.

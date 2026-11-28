# Logseq Brain — Roadmap

## Shipped

### v0.13.0 — Graph policy
- Task-first entry: "load CRMGM-2070" loads a task page by any tracker ID (`KEY-123`: Jira, YouTrack, Linear). When none exists it shows how often the ID is linked and offers to create the page. Adds a task-page template and a minimal task stub from brain-save. `_shared/task-pages.md` holds the rules.
- Size-based Session Log rotation for project and task pages through `brain rotate [--apply]`: the helper's fifth write kind, which moves whole entries verbatim from a page to its `SessionArchive` page (two-file verified commit). It refuses rather than guess on layouts it can't move safely: mixed indentation, a newest-first log, code it would have to re-indent, an archive with an open code fence, a page that changed mid-run. Rotation runs after `save-finish`.
- Property vocabulary: `lib/properties.txt` is the single list, `unknown-property-key` replaces `new-property-key`, and brain-doctor offers property pages, with ranked stubs and synonym fixes (`_shared/properties.md`).
- brain-save re-checks stale `open::` items (`== open` in `save-begin`), has a `status::` path for project pages, and offers a missing task page.
- brain-load: matching over Projects and Tasks, task-page fallback when there is no digest, task staleness wording. New read-only `brain links` and `brain where`.
- Helper review fixes: H4 (cap judged with the recomputed Map), H5 (Map before a child fence), H8 (UTF-8 BOM), H9 (byte-level write check), H10 (numeric arguments validated), `list_md` for large graphs, a sweep of stale `run.*` files. The golden harness gained `skip.sh`, `expected.exit any` and an enforced `post.sh`.
- New eval cases: `load-task-missing`, `task-create`, `save-open-check`, `rotate-size`.
- An independent whole-branch review found no byte-loss path. Its fixes keep the heading's `collapsed::`/`id::` lines with the heading, trap HUP/QUIT/PIPE so an interrupted rotation is restored, and accept Logseq's built-in property keys. Deferred minors are in the review backlog.
- Eval suite 2026-11-28, Claude Code 2.1.303, on `fe9f9b9`: 14/15. `save-basic` missed one grader once (the summary left out the named function) and passed on two reruns. `load-digest` 2 calls, `load-task-missing` 2, `save-basic` 6.
- See `docs/superpowers/specs/2026-11-28-v0.13.0-design.md`; the cost baseline for v0.13.1 is annotated at its end.

### v0.12.2 — Directory review fix and safety fixes
- The helper's property-key list is renamed (`keys.lst` → `props.lst`) so the plugin directory's credential check no longer mistakes it for a secret.
- The helper's writers take a per-graph lock: two sessions loading or saving at once used to lose a journal line (1 of 8 parallel writes landed).
- The lock is a file made with the shell's exclusive create, not `mkdir`: uutils coreutils' `mkdir` (Ubuntu's default since 25.10) can tell two racers they both created it. A stale lock is broken by one waiter at a time.
- `brain activity` text is linted and must be one line. A newline used to write a raw bare paragraph into the journal.
- The scratch state moved to a private, per-user folder (`$TMPDIR/logseq-brain-<uid>`, mode 700). It was world-readable and locked out a second user.
- The helper falls back to `/tmp/claude`, then `/tmp`, when `$TMPDIR` is not writable (Claude Code's sandbox can leave it read-only). Every command but `info`, `read` and `tail` used to die there.
- Eval suite 2026-11-27, Claude Code 2.1.303: 11/11 on `7bdc5e3`; after the lock fix, 10/11 on `5c54bb6` (`load-digest` 2 calls, `save-basic` 6), with `init-project` passing on rerun once its grader accepted a correct call. Builds from 2.1.304 make the eval workspace read-only for Bash, so the suite is pinned to 2.1.303 (`evals/README.md`).
- brain-save confirms before saving when the user didn't ask for it ("wrap up" only offers a save). brain-init no longer overwrites an existing project page. Prose contradictions about properties and task pages are fixed.
- Findings deferred from the same review: `docs/superpowers/plans/2026-11-27-v0.13.0-review-backlog.md`.

### v0.12.1 — Packaging for the plugin directory
- The shipped plugin moved into `plugin/` (41 files: `.claude-plugin/`, `skills/`, a short installer README, LICENSE and a listing icon). Tests, evals, tools, design docs and the repo's `CLAUDE.md` stay outside it, so installers and Anthropic's plugin directory get only the plugin. No skill or helper behavior changed.
- The skillsmith marketplace entry installs from the `plugin/` subfolder (`git-subdir`).

### v0.12.0 — Fewer round trips, for real
- `--graph` is accepted anywhere on the helper's command line, and an empty one is refused. A trailing flag used to run silently against the configured graph, and could write the flag into the journal.
- Composite helper commands: `brain load` (a digest load in one call), and `brain save-begin` / `brain save-finish` (a save is: begin, one Read, the Edits, finish). Eval suite, 2026-09-26: a digest load in 2 tool calls and a save in 6 (v0.11.0: 11 and 27).
- `save-finish` writes the journal's `## Sessions` bullet and the `Index.md` one-liner parenthetical itself. It validates the text before writing, checks every file the save touched, and holds the activity line back while a new error stands.
- Instruction diet, part 2: a routine load or save reads nothing but its own SKILL.md (`brain-load` 5.0 KB, `brain-save` 9.3 KB). Developer-only contract text moved to `docs/reference/`. `brain check` and `brain lint` print a `fix` hint per rule.
- The eval suite's call targets are pass criteria. New case `graph-flag-trailing` proves the wrong-graph fix against a decoy config.
- Golden suite 78 → 182 cases. Also fixed: the graph path is canonical and absolute, the archive-page Remap instruction, and `BRAIN_VERSION` drift (a golden case pins it to `plugin.json`).

### v0.11.0 — Deterministic helper: exact figures, fewer round trips
- One POSIX `sh` + `awk` helper (`skills/_shared/bin/brain` + `skills/_shared/lib/*.awk`) performs every mechanical step: section measurement, the digest Map (`digest --apply`), cap checks, count-first scoped search, format lint, and the activity line. It writes only the Map line and one activity bullet.
- Write safety: path guard, no-op detection, region-and-kind guard, final-newline and checksum race checks, and a staged rollback — a refusal leaves the file byte-identical
- Lint validated against Logseq's own parse cache (`tools/oracle/`): `bare-hash-tag` redefined — `.`, `;` and `*` start a tag, a `*` closing an open `**` span does not; new rules `relative-link`, `new-property-key`, `nonconvergent-map`, `duplicate-map`
- First test suite: 74 golden cases (`tests/run.sh`) with a write-safety assertion; CI on mawk, BWK awk and gawk across Linux, macOS and Windows
- Instruction diet — skills delegate mechanics to the helper: `brain-load` 17.2 → 5.9 KB, `section-locator` 18.1 → 2.1 KB, `hygiene-rules` 38.6 → 21.3 KB (KiB, as the helper counts)
- Target: saves from ~29 tool calls to ≤ 13, loads from ~12 to ≤ 4 — measured by `tools/measure/` two weeks after release

### v0.10.0 — Digest layer: cheap recall, honest coverage
- `## Digest` section + `focus::` / `next::` / `open::` / `digest-updated::` properties on project and task pages (`skills/_shared/digest.md`)
- brain-load brief mode = one Read of the digest (~2 KB regardless of page size), with automatic fallback to the pre-digest path on un-backfilled pages
- Lazy retrieval ladder (`skills/_shared/escalation.md`) — announced escalation from grep to bounded read to consent-gated whole-page read
- Truncation honesty: byte-denominated budgets, measure-before-read, and a mandatory coverage statement on every partial read (`skills/_shared/section-locator.md` rewritten)
- brain-save refreshes the digest unconditionally on every save; rebuild-from-source is the corrective path
- brain-status dashboard from a single ripgrep over digest properties
- 4 new hygiene rules (`missing-digest`, `stale-digest`, `stale-map`, `oversized-digest`) + brain-doctor guided digest backfill
- Explicit **Logseq OG only** targeting
- See `docs/superpowers/specs/2026-07-25-v0.10.0-design.md`

### v0.9.0 — Prevention, lifecycle, findability
- `jira-markup` hygiene rule — Jira drafts stored verbatim in fenced code blocks; unfenced residue reported by brain-doctor
- Mechanical post-write verify in brain-save (grep the files just written; fix + re-verify)
- Task lifecycle: `status:: active|blocked|done` on task pages, brain-status grouping, brain-load brief skips done, one-time guided backfill via brain-doctor
- Session-log rotation to `Projects/<Name>/SessionArchive` (suggestion-based, 64 KB / 40 entries / 90 days)
- Findability: unconditional `Index.md` one-liner refresh on save; forward-only decision prompting
- Rule quality: `duplicate-entry` false positives fixed; punctuation-aware `bare-hash-tag`
- See `docs/superpowers/specs/2026-07-07-v0.9.0-design.md`

### v0.8.0 — Graph hygiene
- `brain-doctor` skill — lints the whole graph for format violations that spawn phantom pages or broken macros, then repairs them after a backup + confirmation (`skills/brain-doctor/SKILL.md` + `skills/_shared/hygiene-rules.md`)
- **Prevention:** compose-time content-generation invariants added to `skills/_shared/logseq-format.md` (backticks not `{{ }}`; escape `#` before numbers/hex; namespaced `[[Tasks/…]]` / `[[Projects/…]]` links; markdown links not `[[file://]]`); `brain-save` and `CLAUDE.md` updated to enforce them
- **Cure (one-time):** repaired the maintainer's own graph — ~1,031 `{{ }}` broken macros, 125 phantom `#`-tags, 16 un-namespaced task links, 7 `[[file://]]` links, 7 junk/typo links across 49 pages + 49 journals
- Shared rule catalog `skills/_shared/hygiene-rules.md` (Approach A) feeding both brain-doctor and brain-save
- 4 added detection rules (malformed-property, broken-link, duplicate-entry, structural-integrity) + a brain-save write-time self-check
- See `docs/superpowers/specs/2026-06-23-v0.8.0-design.md` and `docs/superpowers/specs/2026-06-23-v0.8.0-hygiene-deepening-design.md`

### v0.7.0 — Durability, format tolerance, first analytics
- Durable config: `LOGSEQ_BRAIN_PATH` → user config dir (`%APPDATA%\logseq-brain\config.json` / `~/.config/logseq-brain/config.json`) → ask-and-persist; survives `/reload-plugins`; one-time legacy `.brain-config.json` migration
- `skills/_shared/logseq-format.md` — normalization-tolerance reference (read-before-edit, anchor on heading text); `section-locator.md` Grep pattern hardened to tolerate Logseq's normalized (no `- `) headings
- `HH:mm` time prefix restored on journey-log activity bullets (reverses v0.6.0 call)
- `brain-stats` analytics mode on `brain-status` (project/decision/session counts + 30-day activity window)

### v0.6.0 — Journey log + token frugality
- Journey log (`## Activity` section in today's journal, one bullet per brain skill use)
- Progressive disclosure: each `SKILL.md` split into orchestrator + per-skill `references/` + cross-skill `skills/_shared/` (path-resolution, journey-log, staleness, section-locator)
- Section-targeted reads in brain-load (brief mode) and brain-save (grep-anchored) — meaningful token reduction on large project pages
- Description tuning on all four skills (purpose-first frontmatter with explicit "Don't fire for X" scope boundaries)
- ROADMAP rewrite (Shipped/Current/Future), CLAUDE.md `_shared/` convention, CONTRIBUTING.md v0.6.0 manual validation checklist
- New `.brain-config.json` `journeyLog` toggle (default `true`)

### v0.5.0 — Intelligence layer
- Stale-context detection on load
- Decision conflict detection on save (mark old as `superseded`)
- Session continuity hints (last-worked-on, open questions)
- Auto-suggest save (suggestion only — never persists without confirmation)

### v0.4.0 — Multi-project & integration
- Cross-project decision log (`pages/Decisions.md`)
- Multi-project session support
- Project status dashboard (`brain-status` skill)
- Jira task pointer pattern (task ID + folder + summary, no plan duplication)

### v0.3.0 — Richer context
- Cross-project search ("what do we know about X")
- Smart context budgeting (brief vs. full load modes)
- Richer session log (files-modified, skills-used, related-tickets, open-questions properties)
- Meta page auto-population from session-discovered preferences

### v0.2.0 — Hardened MVP
- Fuzzy project name matching
- Project-page existence guard in brain-save
- `journals/` directory creation in brain-init
- Logseq format compliance (bullets, properties, namespaced filenames)

### v0.1.0 — MVP
- Three skills: `brain-init`, `brain-load`, `brain-save`
- Save/load cycle against a Logseq graph
- Initial graph layout (`pages/`, `journals/`, `Index.md`, `Meta.md`)

## Current — v0.13.1: measured trim

- The instruction trim, judged by `tools/measure/cost.py` against the baseline annotated in the v0.13.0 spec (save: 9 calls, 24.5 KB of instructions; load: 10 calls, 36.2 KB). Cut only what the numbers support: unused templates, duplicated decision format, `logseq-format.md` line 11.
- The rest of `docs/superpowers/plans/2026-11-27-v0.13.0-review-backlog.md`, items marked "→ v0.13.1": S7 (`load brain` reads), S8 (trigger tightening), S10, S11, S12's `==` block item, S13, S14, S15, S16, the robustness items, and the remaining helper suggestions and test gaps.
- Run the eval suite on the trimmed prose before release.

## Future — OG (markdown)

- **Maintainer graph cleanup** — fix what `brain lint --all` reports, re-index in Logseq, backfill digests.
- **Hygiene at a glance** (deferred from the v0.8.0 hygiene spec) — a one-line health figure in brain-status, and scheduled scans instead of on-demand only.
- **Rotation, widened** (deferred from the v0.10.0 spec) — rotation that runs without a prompt once the thresholds are crossed.
- **Unbounded sections as child pages** (deferred from the v0.10.0 spec) — a section that only grows (Session Log, Active Tasks) moves to its own namespaced page, so the parent stays small.
- **Retro-mining decisions** (deferred from the v0.9.0 spec) — decision detection is forward-only; mining old Session Logs for decisions that were never recorded is still open.
- **Block refs for decisions.** Write a cross-project decision once with `id:: <uuid>` and reference it as `((uuid))` from `pages/Decisions.md`, ending the physical duplication between the project page and the decision log.
- **`{{query}}` dashboards.** Live Logseq-rendered views (active projects, open blockers) that cost nothing to maintain. Human-facing only — no token effect for Claude.
- **Retrieval rethink.** Drop project pre-loading entirely; grep purely on demand with `Index.md` as the only always-loaded surface. v0.10.0's escalation ladder is a bounded step in this direction.
- **Conflict resolution for Logseq Sync.** Detect and merge sync conflicts gracefully.
- **Plugin packaging refinements.** Cleaner Cowork install flow, installation wizard.

## DB version (future track) — not applicable to OG

Logseq split in 2026: **OG** (markdown) moved to <https://github.com/logseq/og> and entered **maintenance mode** — security and Electron upgrades only, no new features. The **DB** (SQLite) version continues at the original repo; its beta was announced 2026-07-13.

This plugin targets OG. The items below were previously listed as "deferred until Logseq's roadmap clarifies"; it has now clarified in the negative for OG, so they are parked here rather than deleted — they become live again only if this plugin ever targets DB graphs.

- **Storage abstraction layer.** Moot for OG: markdown is permanently safe, since OG will not gain a DB backend.
- **Logseq DB plugin API integration.** Not an OG capability. The plugin API only runs inside the desktop app.
- **Headless sync via the Logseq CLI.** `@logseq/cli` serves **DB graphs only** and cannot operate on a markdown graph.

Rejected outright (recorded so it is not re-proposed): driving a file graph through `logseq/nbb-logseq` or `cldwalker/logseq-query` to run Datalog from the command line. It works, but `logseq-query` is alpha and it would put a Node/nbb runtime under a plugin whose whole identity is markdown skills with no runtime code. [v0.11.0 note: the plugin now carries one narrow POSIX sh/awk helper; what was rejected here is a heavier Node/nbb runtime, and that still stands.]

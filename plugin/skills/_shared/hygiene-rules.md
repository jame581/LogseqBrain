# Graph Hygiene Rules — canonical catalog

The single source of truth for the format violations that corrupt a Logseq brain graph. Two consumers read this file:

- **`skills/brain-doctor/SKILL.md`** — iterates every rule whose `enforced-at` includes `scan` (reactive whole-graph lint + repair).
- **`skills/brain-save/SKILL.md`** — follows the compose-time rules while composing (including `jira-markup`'s "fence it up front"), and checks every file it wrote (see "Post-write verify"). The whole-graph judgment rules (`description-link`, `duplicate-entry`, `structural-integrity`) stay brain-doctor's.

The narrative "why" and the compose-time guidance live in `skills/_shared/logseq-format.md`; this file is the operational catalog.

**Detection lives in the helper.** Every mechanical rule and every digest rule below is implemented in `skills/_shared/lib/lint.awk` / `map.awk` and reported by `brain lint` (whole files) or `brain check` (only lines a save added). Detection is validated against Logseq's own parse cache (`tools/oracle/`), not against a guess about the parser. The `detection:` lines below say what the helper reports; they are not commands to retype.

## Rule entry schema

Each rule has: its **id** (the `## ` heading slug, used by both consumers; never rename); **severity** (`breaks-render` | `phantom-page` | `data-quality`); **enforced-at** (`compose`: brain-save prevents it; `scan`: brain-doctor finds it); **auto-fixable** (`yes`: bulk-fix; `safe-only`: fix the unambiguous subset, report the rest; `report`: never auto-write); **detection**; **remediation**.

**Masking, for every manual detection and every repair transform:** Logseq never linkifies or expands code, so a hit inside inline code or a `{{ }}` span is a false positive for the `#` and link rules, and a hit inside a ``` fenced block is a false positive for **all** rules. Mask fenced blocks, inline code and macro spans before counting or transforming, then unmask.

---

## `code-in-braces`
- **severity:** breaks-render
- **enforced-at:** compose, scan
- **auto-fixable:** yes
- **detection:** `brain lint` → `code-in-braces`: a `{{` outside inline code and fences that does not open a built-in Logseq macro. If `logseq/config.edn` defines custom `:macros`, hits naming them are intentional.
- **remediation:** `{{X}}` → `` `X` ``. The bulk pass must skip fenced blocks — mask them before the regex replace and unmask after. Two edge cases the bulk pass must skip and you hand-fix:
  - Span contains a backtick (e.g. `` Expression`1 ``): use a double-backtick fence `` `` … `` ``.
  - Span contains a literal `{` or `}` (Mongo query `countDocuments({ … })`, a CSS rule, a `{list}` template): the simple regex won't match it; reconstruct the literal braces (a bad save sometimes *doubled* them, `{`→`{{`) and wrap the whole thing in backticks.

  Bulk regex (handles the common case): replace `\{\{([^{}]*)\}\}` → `` `\1` `` (and `` `` \1 `` `` when the captured group contains a backtick). Leave empty `{{}}` alone.

## `bare-hash-tag`
- **severity:** phantom-page
- **enforced-at:** compose, scan
- **auto-fixable:** yes
- **detection:** `brain lint` → `bare-hash-tag`: a `#` directly before non-space text, **whatever precedes it** (`C#-parity` makes a page `-parity`, `PKCS#12` a page `12`), with code, links, URLs and `#[[…]]` masked. A `*` closing an open `**` span is not a tag. Each hit is classified `number`, `hex`, `after-word`, `word` or `punct`.
- **remediation:** `#44` → `` `#44` ``, `#0066CC` → `` `#0066CC` ``. Punctuation-adjacent hits are in scope — `(#1)` → `` (`#1`) ``, `#2–#5` → `` `#2`–`#5` ``. **Never touch `#[[Page Name]]`** (valid tag-link) or `#` already inside backticks/`{{ }}`/fenced blocks. Mask inline-code spans (`` `…` ``), macro spans (`{{…}}`), fenced code blocks (``` … ```), and `#[[…]]` first, transform on the remainder, then unmask. `after-word` hits: backtick the token (`` `C#`-parity ``) or rephrase (`C# parity`). `word` hits (e.g. a CSS selector): backtick them.

## `unnamespaced-link`
- **severity:** phantom-page
- **enforced-at:** compose, scan
- **auto-fixable:** yes
- **detection:** `brain lint` → `unnamespaced-link`: any `[[ABC-123]]` (uppercase prefix, dash, digits).
- **remediation:** `[[CRMGM-1234]]` → `[[Tasks/CRMGM-1234]]`. Regex `\[\[([A-Z][A-Z0-9]*-[0-9]+)\]\]` → `[[Tasks/\1]]`. Already-namespaced `[[Tasks/…]]` won't match. Bare *text* mentions (no `[[ ]]`) are not links — leave them.

## `file-link`
- **severity:** phantom-page
- **enforced-at:** compose, scan
- **auto-fixable:** yes
- **detection:** `brain lint` → `file-link`: `[[file:` outside inline code and fences.
- **remediation:**
  - Labeled `[[file:///URL][LABEL]]` → `[LABEL](file:///URL)`.
  - Bare `[[file:///URL]]` → `[<basename>](file:///URL)` (use the last path segment as the label), or backtick the path if a link isn't wanted.

## `jira-markup`
- **severity:** breaks-render
- **enforced-at:** compose, scan
- **auto-fixable:** report
- **detection:** `brain lint` → `jira-markup`: outside fences, an `h1.`–`h6.` heading, `{code}`, `{noformat}`, a `[~mention]`, or a bullet starting `||` (a Jira table row).
  Raw `{{x}}` outside fences is **not** this rule — it stays covered by `code-in-braces`. This rule catches the *rest* of the Jira residue that signals an unfenced draft.
- **remediation:** report — never auto-write. A Jira comment draft belongs **verbatim inside a fenced code block**: one pointer bullet above it (date, ticket, one-line gist), the fence as its child bullet, e.g.
  ```
  - Jira comment (CZ) posted 2026-06-25 — baseline script + Docker delivery:
    - ```
      h3. Shrnutí
      Dnes tři věci: … {{IMProxy}} …
      ```
  ```
  Deciding where a draft begins and ends needs judgment, so brain-doctor suggests the wrap and the user confirms. **Compose (brain-save):** when saving a Jira comment draft — signals: the user calls it a Jira comment, or the text contains `h[1-6].` headings, `{code}`/`{noformat}`, `[~mentions]`, or `{{monospace}}` spans — store it fenced as above. Never translate Jira markup to Logseq format, and never paste it raw into bullets.

## `description-link`
- **severity:** phantom-page
- **enforced-at:** scan
- **auto-fixable:** report
- **detection:** consumes `broken-link`'s phantom-target list (no separate scan). From that list, identify entries that are prose-like or slug-like rather than real page names — e.g. `[[2026-04-16: Fixed 5.7h half-life]]` (timestamped description), `[[feedback_user_builds_locally]]` (underscore-separated slug), `[[link]]` (generic word). These are not forward-references to real pages; they are accidental linkification of prose or identifiers.
- **remediation:**
  - Description sentence accidentally bracketed → unbracket to plain prose.
  - Internal slug (underscores, no spaces, no namespace) → backtick the token instead: `` `feedback_user_builds_locally` ``.
  - Ambiguous (short word that could be a real page) → report with suggestion, do not auto-fix.

## `malformed-property`
- **severity:** data-quality
- **enforced-at:** compose, scan
- **auto-fixable:** safe-only
- **detection:** `brain lint` → `malformed-property`: a single-colon `key: value` inside the page-top property block (the auto-fix tier). Inline candidates further down may be prose; surface them for review with `grep -rnE "^[[:space:]-]*[a-z][a-z0-9-]*: " pages/ journals/`.
- **remediation:** `key:` → `key::`, applied by confidence tier:
  - **page-top property block** (lines before the first `- ##` heading): unambiguously properties → **auto-fix**. This is the only tier `safe-only` auto-fixes.
  - **inline** bullet (anywhere below the first heading): ambiguous — a prose line like `- status: we are blocked` would be silently turned into a property → **report with suggestion, never auto-write**. If the key also appears as `key::` elsewhere in the graph, surface that as a higher-confidence suggestion, but still leave the decision to the user.

## `broken-link`
- **severity:** data-quality
- **enforced-at:** scan
- **auto-fixable:** report
- **detection:** `brain lint` reports `[[Projects/…]]` / `[[Tasks/…]]` targets with no page file, as tier `warn`. The full phantom-target list that `description-link` and `unnamespaced-link` consume still comes from this procedure:
  ```
  ls pages/*.md | sed 's#pages/##; s/\.md$//; s/___/\//g' | sort -u > /tmp/real.txt
  grep -rohE "\[\[[^]]+\]\]" pages/ journals/ | sed 's/^\[\[//; s/\]\]$//' | grep -v '^file:///' | sort -u > /tmp/links.txt
  comm -23 /tmp/links.txt /tmp/real.txt
  ```
  Do **not** re-run this command inside `description-link` or `unnamespaced-link` — they consume the two lists from this single run.
- **remediation:** report. Sub-classify each phantom target: (a) missing namespace (e.g. `[[CRMGM-x]]`) → handled by `unnamespaced-link` (auto-fix); (b) prose-like or slug-like target → handled by `description-link` (unbracket/backtick); (c) fuzzy-close to an existing page → likely typo → report **with the suggested match**; (d) no close match → forward-reference → report under "intentional? leaving as-is." Never auto-delete a link.

## `duplicate-entry`
- **severity:** data-quality
- **enforced-at:** scan
- **auto-fixable:** report
- **detection:** within `## Session Log` (project pages) and `## Activity` (journals) only. Normalize each bullet by stripping indentation and the leading `- ` marker **only** — keep any `HH:mm` time prefix (two saves of the same project at different times are two events, not duplicates) and keep the `yyyy-MM-dd` date prefix. **Exclude property lines** (after stripping, lines matching `^[a-z][a-z0-9-]*:: `) — repeating `skills-used::`/`related-tickets::` values across sessions is expected, not duplication. Group the remaining normalized bullets and flag any group with count > 1 (exact repeats only).
- **remediation:** report the duplicate group(s); the user chooses which to drop. No auto-removal.

## `structural-integrity`
- **severity:** data-quality
- **enforced-at:** scan
- **auto-fixable:** report
- **detection:**
  - **Missing required properties:** each `pages/Projects___*.md` must have `type::`, `status::`, `created::`, `last-updated::` in its page-top property block (the keys `brain-init` seeds). Task pages have no fixed template, but each `pages/Tasks___*.md` must carry `status::` (one of `active | blocked | done`) in its page-top block:
    ```
    for f in pages/Tasks___*.md; do grep -qE "^status:: (active|blocked|done)$" "$f" || echo "$f missing/invalid status::"; done
    ```
    Runnable check:
    ```
    for f in pages/Projects___*.md; do for k in type status created last-updated; do grep -qE "^$k:: " "$f" || echo "$f missing $k::"; done; done
    ```
  - **Empty / placeholder-only sections:** a `## Heading` whose only child is an italic `_stub_` (e.g. `_No active plan yet._`, `_Session entries are added by brain-save._`) or nothing.
- **remediation:** report. One **optional** safe suggestion: backfill a missing `last-updated::` from the newest `## Session Log` date (offer, do not auto-apply).

  For missing task `status::`, offer the **guided batch backfill**: list every flagged task page with the date of its most recent Session Log entry; propose `done` for each, **except** propose `active` when the task is *visibly active* — a session entry within the last 30 days, **or** the task is listed in any project page's `## Active Tasks` / `## Current Plan` section. Present the full proposal table, apply on one confirmation (surgical Edit inserting the `status::` line into each page-top block). Never write without the confirmation.

## `relative-link`
- **severity:** phantom-page
- **enforced-at:** compose, scan
- **auto-fixable:** yes
- **detection:** `brain lint` → `relative-link`: a markdown link to a relative path, such as `[design](docs/specs/x.md)`, which makes Logseq create a page named after the target.
- **remediation:** keep the label and backtick the path: ``design (`docs/specs/x.md`)``. For a real local file, use a `file:///` markdown link instead.

## `unknown-property-key`
- **severity:** phantom-page
- **enforced-at:** compose, scan
- **auto-fixable:** report
- **detection:** `brain lint` → `unknown-property-key`: a `key::` that is not in the vocabulary (`skills/_shared/properties.md`, read from `lib/properties.txt`), on any line; a listed synonym adds `→ use <canonical>::`. `brain check` fires it for added lines only. With `:property-pages/enabled? true`, every key becomes a page.
- **remediation:** report. Name the canonical key when the finding gives one (`→ use rationale::`), else suggest a key from `properties.md` or plain prose. More than 5 findings: brain-doctor offers `:property-pages/enabled? false` as a consented Edit of `logseq/config.edn`.

## `missing-digest`
- **severity:** data-quality
- **enforced-at:** scan
- **auto-fixable:** report
- **detection:** `brain lint` (through `map.awk`), for every digest-bearing page: no `## Digest` (warn), or a Digest with no `Map:` bullet (error; the Map is a required slot).
- **remediation:** report each page with its byte size, largest first (biggest pages pay back a digest soonest). Offer the rebuild-from-source procedure in `skills/_shared/digest.md`. **Report-tier**: building a digest is a judgment call with real token cost — never auto-spent. For a whole-graph pass use brain-doctor's guided digest backfill.

## `stale-digest`
- **severity:** data-quality
- **enforced-at:** scan
- **auto-fixable:** report
- **detection:** `digest-updated::` more than 30 days behind `last-updated::` on the same page. `brain digest <page>` prints `drift: N days`; `brain lint` reports `stale-digest` when N > 30.
- **remediation:** report both dates and the gap; suggest rebuild-from-source. Never rebuild without confirmation — a rebuild reads real content and costs real tokens.

## `nonconvergent-map`
- **severity:** data-quality
- **enforced-at:** scan, and every save via `brain check`
- **auto-fixable:** report — there is no transform to apply; the helper itself refuses to write
- **detection:** `brain lint` / `brain digest <page> --apply`: the page total sits within ~2 bytes of a KiB boundary, so the Map line's own length keeps flipping the figure it states. `--apply` refuses to write (exit 2).
- **remediation:** never hand-write the Map figure to "fix" the oscillation. Change the page by an ordinary edit — any edit that adds or removes even one byte elsewhere on the page moves the total off the boundary — then rerun `brain digest <page> --apply`.

## `stale-map`
- **severity:** data-quality
- **enforced-at:** scan, and every save via `brain check`
- **auto-fixable:** yes, by `brain digest <page> --apply`, which rewrites only the Map line (a Remap)
- **detection:** `brain lint` / `brain digest <page>`: the Map line differs from what the helper computes from the page now. The finding names each clause whose figure no longer matches (`Session Log | 147 KB (62 entries) → 151 KB (62 entries)`).
- **remediation:** `brain digest <page> --apply`. Never hand-edit the Map.

## `map-label`
- **severity:** data-quality
- **enforced-at:** scan, and every save via `brain check`
- **auto-fixable:** yes (the same Remap)
- **detection:** a Map clause whose label is neither a real heading nor its 40-byte cut, so it cannot lead back to its section.
- **remediation:** `brain digest <page> --apply`.

## `duplicate-map`
- **severity:** data-quality
- **enforced-at:** scan, and every save via `brain check`
- **auto-fixable:** report — deleting the extra line needs a human choice, not a bulk pass
- **detection:** `brain lint` / `brain digest <page> --apply`: `## Digest` carries more than one `- Map:` bullet, most plausibly from a Logseq Sync merge. `--apply` refuses to write (exit 2) until one remains.
- **remediation:** delete all but one `- Map:` line with Edit — either copy is fine to keep, since the surviving one gets recomputed on the next `--apply` — then rerun `brain digest <page> --apply`. Never let a bulk pass guess which copy to keep.

## `oversized-digest`
- **severity:** data-quality
- **enforced-at:** compose, scan
- **auto-fixable:** safe-only
- **detection:** `brain digest <page>` prints `over:` lines, and `brain lint` reports `oversized-digest`: the `## Digest` section over 800 bytes, or `focus::` / `next::` / `open::` over 120 bytes.
- **remediation:** the safe subset is **compose-time only** — `brain-save` recompresses its own composed digest before writing it: drop the free slot first, then shorten Binding and Hazard; **never drop the Map**. At **scan** time this rule is **report-only**: trimming content already on disk is never safe to automate, because the excess may be the only place something is recorded. Same scoping discipline as `malformed-property`.

## Post-write verify (scoped)

After all writes, check every file written (`brain check <files>`, or the check step of `brain save-finish`). It lists the mechanical findings on lines added since the baseline, then the digest findings for the page, which are measured over the **whole** page and may predate the save, then one `check <file>: N new (E error, W warn), P pre-existing` line per file, then one `fix <rule>:` hint per rule that fired. It exits 1 on any new error-tier finding. Fix a mechanical error with Edit and re-check that file; fix a digest error with `brain digest <page> --apply`, never by hand-editing the Map, and never on a line a rotation moved verbatim (`references/rotation.md`). Warn-tier findings go in the confirmation to the user. Pre-existing findings belong to brain-doctor: mention them, don't silently fix them. Also check backtick parity on every file written (see "After repair — verify"): no lint rule catches a broken inline-code span.

## After repair — verify

- `brain lint <files changed>`; expect zero for the classes fixed (minus intentional forward-references).
- Per-file backtick parity: every file should have an **even** number of `` ` `` characters (odd = a broken inline-code span introduced by the fix).
```
for f in pages/*.md journals/*.md; do c=$(grep -o '`' "$f" | wc -l); [ $((c%2)) -ne 0 ] && echo "ODD: $f"; done; true
```

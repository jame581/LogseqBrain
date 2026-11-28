---
name: brain-init
description: >
  Set up the Claude Brain Logseq graph (first-time) or add a new project page.
  Triggers: "init brain", "setup brain", "init brain project <name>", "add
  project to brain". Don't fire for loads, saves, or status checks — those are
  handled by brain-load, brain-save, and brain-status.
---

# Brain Init

Initialize the Claude Brain Logseq graph or add a new project page to an existing graph.

## Prerequisites

Resolve the graph path per `skills/_shared/path-resolution.md`. If the resolved folder is empty or missing core files, this skill performs first-time setup (below). Otherwise it adds a new project to the existing graph. The helper (below) is required from step 4 on.

## Running the helper

- Bash: `sh "<this skill's base directory>/../_shared/bin/brain" <command> …`
- PowerShell-only Windows: `& "$(Split-Path (Split-Path (Get-Command git).Source))\bin\bash.exe" "<base>/../_shared/bin/brain" <command> …`
- Neither works: stop and say *"logseq-brain needs Git for Windows (Git Bash) — https://git-scm.com/download/win"*.
- In Cowork, always pass `--graph <connected folder>`. Elsewhere pass `--graph` only when the graph is not configured. It may go anywhere on the line. On exit 2 with `graph not resolved`, follow `skills/_shared/path-resolution.md`, then pass `--graph`.
- Put text arguments in single quotes; a `'` inside becomes `'\''`. In double quotes the shell runs backticks and expands `$`.
- Exit 0 clean, 1 findings (act on them), 2 error (act on its reason; don't retry blindly). Quote every `coverage:` line. Never recompute a figure it printed. Its `graph:` line is the folder for your own Read, Edit and Write calls.

## First-Time Graph Setup

If the graph folder is empty or missing core files, initialize it:

1. Create `logseq/config.edn` with minimal Logseq config:

```clojure
{:meta/version 1
 :preferred-format "Markdown"
 :journal/page-title-format "yyyy-MM-dd"
 :journal/file-name-format "yyyy_MM_dd"}
```

2. Create `pages/Index.md` — the master index page:

```markdown
type:: index
description:: Master index of Claude's brain — all projects and key pages

- ## Projects
  - _No projects yet. Use "init brain project [name]" to add one._
- ## Quick Links
  - [[Meta]] — preferences, working style, conventions
  - [[Decisions]] — cross-project decision log
```

3. Create `pages/Meta.md` — for storing user preferences and conventions:

```markdown
type:: meta
last-updated:: {{today}}

- ## User Preferences
  - _Add preferences as they emerge from working sessions._
- ## Conventions
  - _Add naming conventions, coding style preferences, etc._
- ## Tools & Stack
  - _Add commonly used tools, languages, frameworks._
```

4. Create `pages/Decisions.md` — cross-project decision log:

```markdown
type:: decisions
last-updated:: {{today}}

- ## Decision Log
  - _Decisions that span multiple projects or are general in nature._
```

5. Create the `journals/` directory with a `.gitkeep` file to ensure it persists in version control. Use `mkdir -p` via Bash or create `journals/.gitkeep` with the Write tool. This directory must exist before brain-save can write journal entries — do not skip this step.

Replace `{{today}}` with the current date in `yyyy-MM-dd` format.

Confirm to the user that the graph is ready and they can open it in Logseq.

After confirmation, run `brain activity 'initialized the graph'`.

## Adding a New Project

When the user wants to add a project (e.g., "add MyProject to brain", "init brain project GameDev"):

1. Determine the project name from the user's request. Then **check it doesn't exist yet:** run `brain digest Projects/<ProjectName>`. Any exit other than 2 with `page not found` means the page exists: never overwrite it. Say so and offer "load <ProjectName>" instead, or a different name. A `did you mean:` line naming `Projects/<ProjectName>` in another case means the same. Other `did you mean:` names only resemble it (a substring match), so continue.

2. Ask the user for a brief description and any initial context for the project (tech stack, repo location, key info) — gather this **before** writing the page. The template (`references/templates.md`) uses the same description in three places: `focus::`, the Digest Identity bullet, and `## Overview`. If the description exceeds **120 bytes**, use a short form for `focus::` (the digest property cap — see `skills/_shared/digest.md`) and keep the full text in `## Overview` and the Digest Identity bullet.

3. Create the project page at `pages/Projects___<ProjectName>.md` using the template from `references/templates.md`, substituting the gathered description into `focus::`, the Digest Identity bullet, and `## Overview`. The triple underscore `___` is how Logseq represents the `/` namespace separator in filenames — so this page will appear as `Projects/ProjectName` in the Logseq sidebar.

4. **`brain digest Projects/<ProjectName> --apply`** — replaces the template's `- Map: pending` line with the measured Map. Its report must say `map: ok`.

5. **Confirm no template placeholder survives.** Step 4's report saying `map: ok` is the explicit gate for the Map placeholder — do not proceed to this step if it didn't, since a failed or skipped step 4 leaves the literal word `pending` in the `- Map:` bullet (`references/templates.md`), which isn't `{{…}}` syntax and the grep below won't catch it. Then check for **this template's two remaining placeholders specifically**, not for `{{` in general:
   ```bash
   grep -cE '\{\{(today|project_description)\}\}' "pages/Projects___<ProjectName>.md"
   ```
   must return `0`. A bare `{{` search would be wrong twice over: `{{query}}` and `{{embed}}` are legitimate Logseq macros that `code-in-braces` explicitly whitelists, and a user's project description may contain `{{` of its own — matching either would send you "replacing" content that was never a placeholder. If it doesn't, find and replace the remaining placeholder before continuing — a literal `{{...}}` left in the graph is a `code-in-braces` violation, exactly the kind of format break this plugin exists to prevent.

6. Update `pages/Index.md` — add a link to the new project under the Projects section:
   - `[[Projects/<ProjectName>]] — <brief description>`

Confirm the project page was created and remind the user they can now use "save to brain" during work sessions and "load [project]" to restore context.

After confirmation, run `brain activity 'created project [[Projects/<ProjectName>]]'`.

## Add a task page

"Add a task page for <ID>" (or an offer from brain-load / brain-save): follow `skills/_shared/task-pages.md` § Create a task page. Template: `references/templates.md`.

## Date Format

Always use `yyyy-MM-dd` format for dates (e.g., `2026-04-12`). This matches Logseq's journal format and sorts correctly.

## Important Notes

- With `:property-pages/enabled? true` (Logseq's default) every property key becomes a page. Mention that brain-doctor can offer turning it off; never edit `logseq/config.edn` during init without the user's yes.
- See `CLAUDE.md` "Logseq format invariants" for namespace separators, bullet format, properties, link syntax, and date format.
- When creating the `journals/` directory, use Bash (`mkdir -p`) or the Write tool to ensure it exists — do not skip this step.
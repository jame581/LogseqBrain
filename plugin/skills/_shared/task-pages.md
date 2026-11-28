# Task Pages

Task pages are `pages/Tasks___<ID>.md` (shown as `Tasks/<ID>`). A **task ID** is `^[A-Za-z][A-Za-z0-9]*-[0-9]+$`, upper-cased before lookup (`crmgm-2070` becomes `CRMGM-2070`). The tracker is not inferred from the ID. Topic-named task pages (`Tasks/PROD-DEPLOY-2026-03`) resolve as before; creation is offered by ID shape only.

## Create a task page

Only after the user said yes to *"No page for <ID> yet (N links in M files). Create one?"*, or to the offer after a save that linked a missing task page. Never write a task page unasked.

1. **Context.** `brain links Tasks/<ID> --context 1`. It is bounded; quote its `coverage:` line.
2. **Draft the stub** from that context and the session. `project::` comes from the pages that link the task; ask when several projects do. One `## Summary` bullet. Show the draft and write only on yes.
3. **Write it.** `Write` the new file `pages/Tasks___<ID>.md` (never overwrite an existing one), then `brain digest Tasks/<ID> --apply` (its report must say `map: ok`) and `brain check pages/Tasks___<ID>.md`. Fix what `check` reports. Then `brain activity 'created task [[Tasks/<ID>]]'`.

## Template

`brain-init/references/templates.md` § Task Page Template. Replace `<…>`, dates `yyyy-MM-dd`; values obey `skills/_shared/logseq-format.md` and the 120-byte property cap in `skills/_shared/digest.md`.

- Later saves add `## Plan`, `## Done` and `## Open` after `## Summary`, only when there is content. A plan stays a pointer when the full plan lives in an external task folder (`task-folder::`). A `## Session Log` appears only when a save writes one.
- Optional page-top keys: `tracker:: jira | youtrack | linear | other`, `url::`.
- Don't write `jira::` on new pages: `task-id::` holds the ID. Existing `jira::` lines stay.

# Session Log Rotation

Keeps hot project and task pages lean. Suggestion-only: brain-save proposes, the user confirms, nothing moves without a yes. The helper does the move; the model writes nothing.

## Trigger

The `Session Log` row of the section table `brain save-begin` printed (brain-save step 2) is over **32768 B**. Don't call `sections` or `save-begin` again for a fresh figure: that resets the baselines `save-finish` checks against. An explicit request skips this trigger. Suggest: "The Session Log is <size>. Move the oldest entries to `[[<Page>/SessionArchive]]`?" Act on a yes only.

## Cut rule

The helper chooses: it moves the oldest whole dated entries (a date bullet and all its children) until the section is about 16 KB, and always keeps at least 5 dated entries. It never splits an entry. If the dry run says `nothing to rotate`, tell the user and stop.

## Commands

Run after `brain save-finish`: `rotate --apply` resets the page's baselines.

1. `brain rotate <page>`: dry run. Show its `plan:` line. Exit 2 is a refusal (a log that looks newest-first, or mixed indentation): report it and stop.
2. `brain rotate <page> --apply`: moves the entries verbatim, creates or updates the archive, adds the `Older entries:` marker once, remaps the Map and checks both files. Exit 2 means it refused before the move and wrote nothing: report the reason (a non-bullet `## Session Log` heading, a depth mismatch with the archive, an archive without `## Archived Session Log`, a page with two `- Map:` lines, a rerun after an interrupted rotation, the page changed meanwhile, a newest-first log, mixed indentation, fenced code that would need its indentation converted, or an unclosed fence in the archive) and stop. If it instead fails with `the entries were moved, but the Map was not remapped`, the move stands: fix the reason it names, then run `brain digest <page> --apply`.

Never edit an entry while archiving it. A finding on a moved line is content the rotation carried over: report it and leave it for brain-doctor.

## Exclusions

Archive pages (`type:: session-archive`) are excluded from brain-load brief mode, brain-status project listing and staleness checks. Cross-graph search still reaches them.

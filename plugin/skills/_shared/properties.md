# Property vocabulary

One key per meaning, so a property query finds every instance. These are all the keys the plugin writes or accepts. `brain lint` and `brain check` read the machine-readable source, `lib/properties.txt`, and warn `unknown-property-key` for any other `key::`; the table below is generated from it.

- Before writing a `key::`, look it up here. Reuse the listed key; never invent a near-synonym.
- A synonym row names the canonical key: write that one.
- No key fits: put the fact in prose, not in a property.
- Where: `page-top` is the property block at the top of a page, `session` a Session Log entry's children, `plan` a Current Plan pointer, `decision` a decision entry, `logseq` Logseq's own keys, valid anywhere.
- Legacy keys stay valid in existing pages; never write them.

<!-- vocab:begin -->
| Key | Where | State | Meaning |
|---|---|---|---|
| `type::` | page-top | written | page kind: project, task, decision log, index |
| `status::` | page-top | written | lifecycle state (project active\|paused\|done, task active\|blocked\|done) |
| `task::` | page-top | written | task an archive page belongs to |
| `created::` | page-top | written | creation date, yyyy-MM-dd |
| `last-updated::` | page-top | written | date of the last save, yyyy-MM-dd |
| `focus::` | page-top | written | digest: what the page is about right now |
| `next::` | page-top | written | digest: the next step |
| `open::` | page-top | written | digest: open items, separated by a middle dot |
| `open-checked::` | page-top | written | date open items were last re-asked |
| `digest-updated::` | page-top | written | date the digest was last refreshed |
| `project::` | page-top | written | owning project page |
| `projects::` | page-top | written | projects a cross-project entry touches |
| `task-id::` | page-top | written | task tracker ID |
| `tracker::` | page-top | written | tracker the task ID belongs to |
| `url::` | page-top | written | link to the task in its tracker |
| `task-folder::` | page-top | written | folder holding the full task plan |
| `parent-task::` | page-top | written | parent task page |
| `related-task::` | page-top | written | related task page |
| `blocked-by::` | page-top | written | what blocks this page |
| `tags::` | page-top | written | Logseq tags |
| `alias::` | page-top | written | Logseq alias |
| `source::` | page-top | written | where the page content came from |
| `jira::` | page-top | legacy (accepted, never written) | legacy tracker ID; task-id replaces it |
| `next-action::` | page-top | legacy (accepted, never written) | legacy name of next |
| `files-modified::` | session | written | files a session changed |
| `skills-used::` | session | written | skills a session used |
| `related-tickets::` | session | written | tickets a session touched |
| `open-questions::` | session | written | questions a session left open |
| `commits::` | session | written | commits a session made |
| `status::` | plan | written | lifecycle state (project active\|paused\|done, task active\|blocked\|done) |
| `estimate::` | plan | written | plan estimate |
| `task-folder::` | plan | written | folder holding the full task plan |
| `summary::` | plan | written | one-line plan summary |
| `context::` | decision | written | why the decision came up |
| `alternatives::` | decision | written | options considered |
| `rationale::` | decision | written | why this option won |
| `superseded-by::` | decision | written | decision that replaced this one |
| `supersedes::` | decision | written | decision this one replaced |
| `collapsed::` | logseq | written | Logseq: block folded |
| `id::` | logseq | written | Logseq: block UUID |
| `title::` | logseq | written | Logseq: page title override |
| `heading::` | logseq | written | Logseq: heading level |
| `icon::` | logseq | written | Logseq: page icon |
| `template::` | logseq | written | Logseq: template name |
| `template-including-parent::` | logseq | written | Logseq: template keeps parent block |
| `public::` | logseq | written | Logseq: publish flag |
| `filters::` | logseq | written | Logseq: graph view filters |
| `exclude-from-graph-view::` | logseq | written | Logseq: hide from graph view |
| `background-color::` | logseq | written | Logseq: block highlight color |
| `created-at::` | logseq | written | Logseq: block creation timestamp |
| `updated-at::` | logseq | written | Logseq: block update timestamp |
| `last-modified-at::` | logseq | written | Logseq: last modification timestamp |
| `custom-id::` | logseq | written | Logseq: custom block ID |
| `query-table::` | logseq | written | Logseq: query shown as a table |
| `query-properties::` | logseq | written | Logseq: query table columns |
| `query-sort-by::` | logseq | written | Logseq: query table sort column |
| `query-sort-desc::` | logseq | written | Logseq: query table sort order |
| `ls-type::` | logseq | written | Logseq: PDF annotation block |
| `hl-type::` | logseq | written | Logseq: PDF highlight kind |
| `hl-page::` | logseq | written | Logseq: PDF highlight page |
| `hl-stamp::` | logseq | written | Logseq: PDF area highlight stamp |
| `hl-color::` | logseq | written | Logseq: PDF highlight color |
| `card-last-interval::` | logseq | written | Logseq: flashcard review state |
| `card-repeats::` | logseq | written | Logseq: flashcard review state |
| `card-ease-factor::` | logseq | written | Logseq: flashcard review state |
| `card-next-schedule::` | logseq | written | Logseq: flashcard review state |
| `card-last-reviewed::` | logseq | written | Logseq: flashcard review state |
| `card-last-score::` | logseq | written | Logseq: flashcard review state |
| `logseq.*::` (any key starting `logseq.`) | logseq | written | Logseq: namespaced built-ins (logseq.order-list-type, logseq.color, …) |

| Synonym | Use instead |
|---|---|
| `blockers::` | `blocked-by::` |
| `blocks::` | `blocked-by::` |
| `files-touched::` | `files-modified::` |
| `commit::` | `commits::` |
| `open-thread::` | `open::` |
| `related::` | `related-task::` |
| `why::` | `rationale::` |
| `resume-here::` | `next::` |
<!-- vocab:end -->

# UI design rules (fork layer)

Source: the task-view proposal ("Vorschlag D") built for the household instance — live mockup:
<https://demo.daheem.de/vikunja-taskview-d/>. Since upstream 2.9 the task detail view already has the
two-column layout with an always-visible right property panel, so the fork does not reintroduce a
layout: it carries the **remaining decisions** from the proposal over to the rest of the UI.

## Ground rules

1. **UI only.** No changes to `pkg/` (Go), database migrations, API routes, request/response shapes,
   Pinia stores' data model or the task model/types. Files under `frontend/src/components`,
   `frontend/src/views`, `frontend/src/styles` and locale strings only.
2. **Small, rebase-friendly diffs.** Prefer a new rule in a fork stylesheet or a `:class` binding over
   rewriting a template; comment blocks with `FORK:` so `git rebase` conflicts are recognisable.
3. **Reuse tokens.** Colours, radii, shadows come from `styles/custom-properties/*`
   (`--grey-*`, `--primary`, `--border`, `--shadow-*`). Light and dark mode both come from there.
4. **No new UI libraries.** Icons: FontAwesome (`Icon` component); inputs: existing base components.

## Design rules

### Task detail — property rail
- Desktop: two columns, content left, property rail right (~320 px), separated by a 1px hairline
  (`var(--grey-300)`); rail sticky on scroll.
- Order: **status + priority side by side** as two bordered field boxes; below that **assignees**,
  **labels**, then **dates** stacked in one list row per field (due, start, end, reminders, repeat).
- **Unset properties are hidden** — no "Not set" placeholder rows. They are reachable through a
  `+ field` control below the list (menu of the hidden fields, today `percent-done`, `color`,
  `reminders`, `repeat`).
- Only a curated subset gets a permanent row; everything else lives in the `+ field` menu.
- Rows are label-left / value-right, hairline between rows, hover highlights the label.

### Section headings in the content column
- Uppercase, small, letter-spaced label + count (`Teilaufgaben 2/4`).
- The add action is a `+` at the **far right end of the heading** (subtasks, related tasks,
  attachments, comments). No separate add buttons in the body.
- Inline add: a single line that looks like the list it adds to, not a dialog.

### Labels
- Visible directly on mobile as well (no collapse/toggle).
- Small chips (`--grey-100` background, 24px height, 6px radius), dot/colour from the label.

### Task header
- No status/bucket chip above the title (it lives in the property rail).
- id, title, meta line (project + bucket), actions top-right; the 3-dot menu keeps a fixed position
  regardless of title length.

### Typography & spacing
- Quicksand (already the app font), title 26px/600, body 14–15px, meta 12.5–13px.
- Radii: 4px controls, 6–9px boxes/chips, 10px popovers.

## Rollout inventory (`frontend/src`)

| Area | Files | State |
| --- | --- | --- |
| Task detail | `views/tasks/TaskDetailView.vue`, `components/tasks/partials/{TaskPropertyRow,Heading,Comments,Attachments,RelatedTasks}.vue` | to do |
| Task create / quick add | `components/tasks/{AddTask,TaskForm}.vue`, `components/input/*` | to do |
| Task list views | `views/tasks/ShowTasks.vue`, `components/tasks/partials/{SingleTaskInProject,ChecklistSummary}.vue`, `components/project/views/{ProjectList,ProjectKanban}.vue` | started: small-caps section/bucket headings, labels hidden in the list on mobile (`SingleTaskInProject.vue`) |
| Projects overview | `views/project/{ListProjects,ProjectView,ProjectInfo}.vue` | to do |
| Labels / teams / settings | `views/labels/*`, `views/user/settings/*`, `views/admin/*` | later |
| Login / share pages | `views/user/{Login,Register}.vue`, `components/tasks/partials/LinkShare*` | later |

Each slice is its own commit on `ui`; a slice is done when it builds (`pnpm run build`) and its unit
tests pass (`pnpm run test`).

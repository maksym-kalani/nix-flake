---
name: vikunja-ticket-creation
description: Use when managing board tasks. Default to Vikunja API.
when_to_use: User mentions Vikunja, todo.laufin.xyz, “борда”, “тікети”, “create a ticket”, “add a task”, or Homelab/Kanban board.
---

# Vikunja ticket creation (todo.laufin.xyz)

## When to Use

Use for board requests such as “додай на борду”, task creation, comments, relations, moves and completion/status changes. Resolve the destination from the active project and conversation first. An established repository-local Kanban file is a contextual destination, not an unspecified personal-board request; update it in the requested repository change rather than creating unrelated external tickets. Default genuinely unspecified personal-board work to Vikunja Homelab, not Hermes Kanban; respect an explicitly named destination.

Maksym hosts a Vikunja instance at **https://todo.laufin.xyz**. The agent has its own account on that instance and is shared into projects (e.g. Homelab).

## Hard rule: API only

**Always use the Vikunja REST API for every operation, including reading/searching tickets, listing boards, creating, updating, moving, labeling, and verifying tasks. Never use the browser UI or browser automation for Vikunja.**

## Account

- URL: `https://todo.laufin.xyz`
- Username: read `VIKUNJA_USERNAME` from the environment.
- Password: read `VIKUNJA_PASSWORD` from the environment.
- Optionally set `VIKUNJA_ENV_FILE` to a private dotenv file. Exported values take precedence.
- Keep that file outside the repository with mode `0600`. Never put credentials in Nix configuration or the Nix store.
- If credentials are missing, stop and request local configuration. Never request secret values in chat or guess credentials.
- Never place either value in this skill, command arguments, logs, or chat output.

## Key URLs

- Login: `https://todo.laufin.xyz/login`
- Homelab project (Kanban view): `https://todo.laufin.xyz/projects/2/8`
  - Path is `/projects/<projectId>/<viewId>` — `2` is Homelab, `8` is the Kanban view.
- Direct task link: `https://todo.laufin.xyz/tasks/<taskId>` (e.g. `/tasks/100`).

Current boards: Homelab (project 2, Kanban view 8), Inbox (project 8, list view 29), Voice Assistant (project 9, Kanban view 36), and AI & Agents (project 10, Kanban view 40). Homelab remains the unspecified destination. For explicitly categorized tasks, use AI & Agents for agent/tool integrations and Voice Assistant for that dedicated project; host names and task types are labels, not columns.

Homelab, AI & Agents, and Voice Assistant use **Ідеї**, **Готово до роботи**, **У роботі**, **Завершено**, **Скасовано**. The user removed Очікує and Перевірка from those boards; do not recreate them. Inbox uses **Нерозібране**. Discover other projects' actual workflows rather than imposing these columns on them. Re-read project views/buckets before writes. Default new work to the project's idea/backlog bucket, never infer readiness or progress. See `references/project-board-reorganization.md` for preservation checks, permission boundaries, and reliable pagination.

## Unrolld ticket descriptions

For tasks in the resolved **Unrolld** project only, read [the Unrolld standard](references/unrolld-ticket-standard.md) and [its three templates](references/unrolld-ticket-templates.md) before drafting titles or descriptions. Other projects retain the existing procedures below.

- Use the feature, technical-task, or bug template with the corresponding `Фіча`, `Техборг`, or `Баг` type label.
- When Maksym requests requirements only, keep the description to the user goal, observable business rules, acceptance criteria, and agreed exclusions. Omit implementation plans, API routes, response-field names, serialization values, database design, implementation-specific algorithms, and technical-design sections. Express missing or empty results in user terms rather than prescribing serialized values such as `null`. Preserve required provenance and template structure; a template does not authorize adding implementation details.
- Always show the complete proposed title and description, the type, and proposed type-label changes. Wait for explicit approval before writing. A direct create request starts drafting and does not waive this gate. Retain explicit approval of unchanged text across interruptions; a later instruction about bucket placement changes placement only and does not require another content-approval round.
- When editing an Unrolld description, reformat the complete description to its template before approval. Do not reformat neighbouring tickets. Preserve unrelated fields and existing metadata.
- For a requested column-wide rewrite, freeze the exact view-scoped API task-ID set first. Keep other columns and manual ordering unchanged. Before publication, recheck membership and content so concurrent work is not overwritten.
- Recover migrated requirements from the original documents and relevant commit diffs before rewriting. Follow [the historical-source rewrite procedure](references/repository-task-migration.md#rewriting-tickets-after-migration). If only a backlog idea exists, state that detailed requirements remain undiscussed and no PRD exists; do not invent details to complete the template. A missing PRD alone does not establish that no discussion occurred.
- When parallel ticket drafting is requested, assign one subagent per ticket rather than thematic groups. Give each worker the exact API ID, shared source revisions, approved standard, and a unique draft path. Keep board writes with the coordinator, reconcile returned IDs against the scope manifest, and present every full draft for approval.
- Use English ASD-STE100 prose and noun-phrase titles of at most 80 characters without `FE:`/`BE:` prefixes. Follow the PRD-backed summary or full-description rule.
- Use acceptance criteria without a separate Tests section. Open questions must be unresolved questions already raised in our conversation; do not generate them.
- Always end with Source; include an applicable PRD link immediately above it without duplicating the same source link. A real conversation attribution is valid when no source URL exists.

This description standard changes no project routing, API transport, completion workflow, or permission boundary. Adopting it does not authorize existing-ticket migration or label creation.

## Creating a ticket — the procedure

When this conversation already has a task for the same planned service, treat follow-up questions about hosting, CI or deployment as refinements of that task. A later «заведи задачу про це» does not by itself request another ticket for the same work. Update the existing task with the settled details unless the user explicitly requests a separate task or describes clearly distinct work. Preserve the user's intended one-task scope instead of splitting research and implementation automatically.

1. Resolve the destination project, its current Kanban view and intended bucket through the API; unspecified new work defaults to Ідеї. Search the complete paginated project inventory for plausible duplicates using the subject's names and aliases, not only the proposed exact title; inspect matches before creating another task. Save the full inventory locally and initially display only API ID, board index, title, status and short matching excerpts. Rank subject-specific matches ahead of generic terms such as OAuth or password: long implementation descriptions mention these incidentally, so a keyword hit alone does not establish a duplicate. Read full descriptions only for plausible candidates rather than flooding tool output with unrelated specifications.
2. Separate task instructions from adjacent diagnostic context before drafting. A product link supplied to answer an earlier compatibility question remains research input; its proximity to a board request does not authorize copying it into the task. Include the explicitly requested repository/source link and task-relevant details; preserve a supplied list or specification when the user intends it for the ticket. Put included URLs in the description, never the title. Create the task with this scoped description. Immediately save the returned API task ID in a private local receipt before label/bucket operations, so a later failure can be resumed without creating a duplicate.
3. Add the existing **Hermes** label to each newly created task; do not create another label with the same name or alter labels on unrelated existing tasks.
4. Set view-scoped bucket membership through the dedicated task-bucket endpoint.
5. Read back the exact task's content and labels, then independently verify its membership in the intended view/bucket. Report only verified creation. Resume incomplete post-creation steps by the saved API ID; see `references/api-reference.md`.

## Migrating repository tasks to Vikunja

- Freeze a source-to-ticket manifest before writes. Reuse matching task IDs, keep detailed stories distinct from overview tickets, and classify work with the requested feature/technical-debt labels.
- Preserve acceptance checks, settled decisions, dependencies and deferred scope. Verify current delivery evidence before replacing stale tracker statuses; an open PR does not establish merged completion.
- Keep superseded/cancelled work separate from completed implementation. Verify cancellation labels and view membership; a configured done bucket can set `done=true` when a task is moved into it.
- Delete task sources only after complete API readback proves content and workflow coverage. Preserve PRDs, SDDs and decision records; update repository links and authoring instructions to the external tracker.

Follow `references/repository-task-migration.md` for the ordered migration, content-preservation audit and repository-cleanup gates.

## Turning existing research into a task

1. Reuse the findings and primary-source links already present in the conversation or report; do not restart the research, network audit or implementation merely to record a task. Preserve the observation date and distinguish historical configuration from current state.
2. Scale the description to the requested capture. For a simple idea, record the goal, essential established constraints and the requested repository link without inflating it into a procurement specification. Include detailed model/firmware, verified starting state and shortcut limitations when they materially affect implementation or migration. A link or local report path supplements necessary context; it does not replace it. Keep an assessment of a newly supplied product separate from the board write unless the user asks to preserve that assessment.
3. When asked to describe alternatives, put them in one task unless separate tasks were requested. Give each its mechanism, prerequisites, advantages, risks, compatibility evidence and open questions. Make choosing one approach an explicit decision; do not turn alternatives into a requirement to implement both.
4. Preserve evidence strength: model-level support is not a tested individual device, an unverified compatibility candidate is not a guaranteed solution, and a research finding is not a completed migration. Carry uncertainty into the ticket instead of silently resolving it.
5. For an implementation or migration specification, add an ordered execution plan, rollback preparation and observable acceptance criteria; for a brief idea capture, keep the next step and intended outcome concise. For an offline-device migration, test real commands and fresh telemetry with WAN blocked, then after restarts and an appropriate offline interval; cached state alone is not acceptance. Flag disruptive pairing, firmware or hardware work for agreement before execution. Creating the ticket does not authorize those actions.
6. Scope the task to the requested subject; include adjacent systems only as dependencies or boundaries, not as additional unrelated work. Use readable rich-text headings and lists with source URLs in the description.

## API workflow

Use `https://todo.laufin.xyz/api/v1/` and re-read `GET /api/v1/docs.json` when schemas or permissions matter. Load `references/api-reference.md` for the authenticated Python transport and create, label, move, comment, and completion recipes.

- Keep authentication in-process. Load dotenv values, prefer exported overrides, and never print settings, login responses, headers, or bearer requests.
- Put the client in a readable file and run `uv run --with requests --with python-dotenv python <script.py>` under the active command-approval policy. If `uv` is missing on NixOS, prefix the command with `nix shell nixpkgs#uv -c`. Include every third-party import explicitly, including `--with markdown` for Markdown conversion. Verify dependencies in the actual executing interpreter.
- Create tasks with PUT, update them with POST using the complete preserved payload, and create comments with PUT. Save each returned task ID before follow-up writes.
- Resolve existing labels from the inventory; never create duplicate Hermes labels.
- Set membership through `POST /projects/<project_id>/views/<view_id>/buckets/<bucket_id>/tasks` with explicit `task_id`, `bucket_id`, and `project_view_id`. The task's ordinary `bucket_id` field does not prove view membership.
- Read back content and labels from the exact task, then independently verify membership and positions through the complete paginated view. A successful write response alone does not establish completion.

## Repository task migration

For complete Markdown/backlog migration, deduplication, status preservation and source-file cleanup, follow `references/repository-task-migration.md`.

## Project creation and bulk task moves

- Create a top-level project with `PUT /api/v1/projects` and a body such as `{"title":"Voice Assistant","description":"..."}`. Vikunja 2.3 automatically creates List, Gantt, Table, and manual Kanban views; read `GET /projects/<id>/views` and use the returned Kanban view ID rather than guessing it.
- Task listings are paginated and the practical page size is 50. Follow `X-Pagination-Total-Pages` or request pages until an empty page; a first page containing exactly 50 tasks is not a complete inventory.
- `GET /projects/<project>/views/<view>/tasks` returns **bucket objects**, each containing paginated tasks. Its `X-Pagination-Total-Pages` can describe bucket pagination, not all nested task pages: a header of 1 can coexist with more tasks on page 2. For complete inventories, use paginated `GET /projects/<project>/tasks?expand=buckets`, then group tasks by `buckets[].id` and verify the union against the full task-ID set. Do not filter by `bucket_id` to recover membership: it may be 0 outside a view. For exact view readback, compare collected nested task counts with bucket `count` and continue pages until all counts match.
- Move a task between projects by reading the full task with `GET /tasks/<id>`, changing only `project_id`, removing the old `bucket_id`, and sending the full object to `POST /tasks/<id>`. This preserves descriptions, labels, assignees, attachments, dates, and done state while avoiding partial-update field wipes.
- After moving, place the task in the destination Kanban view with `POST /projects/<project>/views/<view>/buckets/<bucket>/tasks`. Preserve completion semantics: unfinished tasks go to the normal backlog/to-do bucket and completed tasks to the done bucket.
- Verify bulk moves programmatically: every requested ID has the destination `project_id`, none remains in the source project, every ID appears in the destination project, important task fields match the pre-move snapshot, and every task appears in the intended destination bucket.

## Selecting an existing task before editing

- A ticket number shown on a board is the project-scoped `index` / `identifier`, not necessarily the API task `id`. For a request such as “Homelab #129”, enumerate that project's tasks and match `index == 129` (or its exact identifier), confirm title/context, then use the returned API ID. Never treat `GET /tasks/129` as the requested board ticket merely because it exists; different projects may reuse the same index.
- For requests to add a link to an existing task, enumerate plausible project tasks and compare their full titles, descriptions, and project context; do not select the first lexical match for a broad term such as HASS. Integration titles may use `ha` rather than `hass`.
- When the request concerns voice/assistant integration, inspect the Voice Assistant project before generic Homelab HASS tasks. Confirm the chosen task is unfinished and inspect its view-scoped bucket if closure is ambiguous; `done: false` alone does not establish that a task is in an active column. Ask only if multiple candidates remain genuinely plausible.
- If a link was added to the wrong task, remove only the exact paragraph inserted by the agent, preserving all pre-existing content and other fields, then add it to the correct task. Read back both exact task IDs before reporting the correction.

## Completion with deferred follow-up

When Maksym explicitly asks to mark the main task done while cleanup or a retry is deferred, apply that board decision now; do not make it wait for the follow-up or automatically reopen it when the continuation runs. Resolve the exact task and current view first, preserve all unrelated fields, then verify both `done`/`done_at` and membership in the completed bucket. If both are already correct, avoid redundant writes and duplicate comments and say that the existing state was verified. Keep the deferred technical work and its acceptance gates explicit in the continuation: board completion is not evidence that pending cleanup executed.

## Linking related tasks

Use native relations when a new task clearly belongs with existing board work. Resolve each board index to its actual API task ID first; do not confuse the two. Inspect the instance's `GET /docs.json` schema before unfamiliar relation kinds.

- Create a neutral link with `PUT /tasks/<task_id>/relations` and explicit JSON `{"task_id": <task_id>, "other_task_id": <other_api_id>, "relation_kind": "related"}`. Use dependency kinds only when their direction and intended dependency are established; a related infrastructure task is not automatically a blocker.
- Verify by reading both exact task IDs: each must include the other in `related_tasks.related`. Ensure pre-existing title, description, status, labels and other relevant fields on the original tasks stayed unchanged. A successful relation-write response is not readback verification.

## Prioritizing and sorting an existing backlog

- Freeze the authorized ticket-ID set before auditing or editing. When a request concerns rejected PRs and their tickets, restrict content changes to those associated tickets. A project-wide inventory can locate them and provide ordering context; it does not authorize rewriting the rest of the board. On a scope correction, restore only your own exact non-target edits, guard against concurrent changes, and verify the rollback before continuing.
- When sorting a subset, write positions only for its authorized task IDs and preserve every other task's current membership, position, and relative order. Check proposed positions against the entire view, including other buckets: duplicate positions can trigger server recalculation of neighbouring tasks outside the target bucket. Use globally unoccupied gaps, re-read the full view, and undo only verified collateral position changes if a collision occurs. Treat a request to put one task at the top as a single-task position change, preserving its approved content and all other tasks. Follow the top-of-bucket recipe in `references/api-reference.md`; verify that the task is the first item in the requested bucket without changing priority.

- Retrieve the latest agreed feature order before choosing priorities. For a request to restore the previous order, reuse the confirmed decisions and prior ordering manifest; interview Maksym only when consequential priorities remain unresolved. Group work into product increments and place related technical debt alongside the feature it supports. Insert returned tasks into those increments using confirmed dependencies; preserve the relative order of unaffected items. Distinguish prerequisites from neutral relations. Preserve deferred work and current Doing/Done states unless their changes were requested.
- Snapshot all tasks and the complete view, including current positions. Create an exact source-to-order manifest; every original ToDo item must be ordered or have an explicitly agreed disposition. Reordering changes manual position, not priority, due dates, task descriptions or assignees.
- Read the instance schema, then use `POST /tasks/<api_id>/position` with explicit `task_id`, `project_view_id`, and `position`. Positions are view-scoped; ordinary project task listings report zero and cannot verify the visible order. Leave numeric gaps for future insertions.
- Verify actual displayed ordering through the paginated view endpoint sorted by `position` ascending. Bucket task objects can have empty `buckets`; derive view membership from their enclosing bucket, and independently check expanded project tasks. Compare complete task ID sets, all preserved fields, and unchanged Doing/Done ordering.
- Save receipts as positions are applied. An idempotent position write may return a transient HTTP 500; inspect the live position, skip already-correct writes and use a small bounded retry for transient errors. Do not retry permission failures or recreate tasks to repair sorting.
- For a user-confirmed duplicate, preserve its content and original ID, create native `duplicateof`/`duplicates` relations, and verify both ends. Move it to cancellation with the existing cancellation label; keep `done=false` so duplication does not imply delivered implementation. Record the consolidation reason in a verified comment.
- Put tests in each feature's acceptance criteria. Keep a separate test ticket only for a named gap in already implemented behavior, with finite scope and an observable closing condition. An indefinite umbrella covering all future feature contracts remains unhelpful even when described as incremental.
- During backlog-quality audits, compare each in-scope ticket with the actual current integration-branch source, tests, and latest explicit product/design decisions. A rejected PR, historical passing tests, or an old tracker delivery claim does not establish accepted implementation. Distinguish actionable feature ideas from pure overviews, redundant wrappers and unscoped maintenance. A feature can be useful before its design is complete. Generic index or standards work needs a concrete query, defect, bounded code gap or measurable outcome.
- When PRs are rejected, return their mapped tasks to the requested ToDo column and verify membership before continuing the audit. Remove active pending-review claims when rewriting; retain the rejected PR only as historical context. Rewrite useful tasks around the remaining observable gap, current evidence, bounded acceptance, and explicit exclusions. Keep original IDs, comments, attachments, and unrelated metadata. Preserve existing Done and cancelled items unless changing them was authorized.
- Resolve superseded requirements before retaining migrated checklists. Follow the latest explicit decision even when an older repository specification still describes the discarded design; identify that documentation mismatch without inventing new approval. Separate ordinary transaction atomicity from stronger cross-request ordering, automatic retries, and universal coordination. A decision to defer the stronger guarantee must survive in affected acceptance criteria and dependencies, or future workers will reconstruct the rejected complexity.
- Before removing an overview, inspect its full notes, comments and related tasks. Transfer unique planning input to the correct retained story without promoting historical sketches into approved requirements. For a request to delete one named ticket and check for similar ones, delete that exact ticket and report other candidates; do not silently broaden deletion to useful content.
- After consolidation is authorized, freeze a fresh task/view snapshot and an item-level transfer manifest. Every source note needs a retained destination or an explicit obsolete-item disposition. Preserve comments and attachments before deletion; historical planning caveats must survive transfer. Scope generic performance checks to named feature queries rather than creating another global checklist.
- Update retained tasks using complete preserved payloads. Read back all descriptions and reciprocal relations before deleting the source overviews. Save a receipt after each deletion and verify GET 404. Finally compare the entire remaining ID set, exact allowed content/relationship deltas, all protected fields, comments, view membership, manual ordering and positions. Check for dead links to removed tasks.

## API pitfalls

- **Nullable collections:** newly created tasks can return `labels: null`; nested bucket `tasks` can also be null. Iterate `task.get("labels") or []` / `bucket.get("tasks") or []`. Persist the created task ID before post-creation operations, then resume that ID after a client-side exception instead of creating another task.

- **Task creation = PUT** — `POST /projects/<id>/tasks` returns 405. Use `PUT` instead.
- **Task update = POST** — `POST /tasks/<id>` updates. Vikunja uses opposite verbs from REST convention.
- **Comment creation = PUT** — `PUT /tasks/<id>/comments` with `{"comment": text}` creates a comment and returns its `id`; `POST` on that path returns 405. HTML markup (`<p>`, `<strong>`) renders. Read back the exact comment via `GET /tasks/<id>/comments/<comment_id>` before reporting.
- **Completion uses the ordinary task update** — read the full current task, change only `done`, then send the preserved full payload to `POST /tasks/<task_id>`; do not use a guessed `/done` endpoint or rely on a partial payload preserving fields. Read back `done`, `done_at` and preserved task fields, then independently verify the intended view-scoped bucket.
- **Partial updates wipe fields** — always include `title` and `description` in update calls or they get reset to empty.
- **Multiple duplicate "Hermes" labels** — previous browser-based runs created duplicates (IDs 4,5,6,7). The original is ID 4. Don't create new ones; always use ID 4.
- **Bucket not set at creation** — `bucket_id` in the initial `PUT` is ignored. Set membership through `POST /projects/<project_id>/views/<view_id>/buckets/<bucket_id>/tasks` with explicit `task_id`, `bucket_id`, and `project_view_id`, then verify by reading the view-scoped tasks.

# Vikunja board reorganization

## Current layout and task routing

- Homelab: project 2, Kanban view 8. Default for an unspecified “на борду”.
- Inbox: project 8, Нерозібране list view 29; fallback Kanban view 32 with only bucket 26.
- AI & Agents: project 10, Kanban view 40, Активні list view 37, Скасовано list view 41. Agent integrations, skills, MCP and memory work.
- Voice Assistant: project 9, Kanban view 36, Активні list view 33, Скасовано list view 42. Keep dedicated voice-project tasks here even when they target Aigis.

The three working boards use five status buckets, in this order. The user removed Очікує and Перевірка; do not recreate them:

| Status | Homelab view 8 | AI view 40 | Voice view 36 |
| --- | --- | --- | --- |
| Ідеї | 2 | 34 | 29 |
| Готово до роботи | 14 | 37 | 41 |
| У роботі | 18 | 35 | 30 |
| Завершено | 10 | 36 | 31 |
| Скасовано | 13 | 40 | 44 |

IDs above are convenience metadata, not a substitute for fresh discovery. New Services and belial are no longer columns. New tasks default to Ідеї; readiness/doing require evidence. All doing buckets have a local limit of 2. The user's global two-task WIP rule is documented, not automatically enforced across projects by those local limits.

Host/type labels: aigis=9, belial=10, morgana=11, home-assistant=12, network=13, nix=14, backup=15, security=16, media=17, new-service=18, research=19, скасовано=20. Preserve existing labels including original Hermes=4. The cancellation label is separate from done: do not mark historical rejected tasks completed or reactivate them merely to simplify filtering.

## Safe procedure

1. Authenticate without printing credentials or JWT. Read `GET /docs.json`, project owners, project `X-Max-Permission`, users, views, and buckets.
2. Snapshot full tasks, views, bucket membership and sharing to a restrictive-permission file before writes. Do not rely on a scratch TTL for a recovery artifact that may be needed later; keep a durable local snapshot when the operation can be interrupted.
3. Enumerate all tasks with pagination on `/projects/<id>/tasks?expand=buckets&expand=comment_count`; derive membership from expanded buckets.
4. Empty a category bucket by moving its tasks to the intended state before repurposing it as a workflow bucket. Rename/reorder existing bucket IDs where possible to preserve membership and links.
5. Preserve full task objects when moving projects; change `project_id`, omit stale `bucket_id`/`buckets`, POST `/tasks/<id>`, then set the destination bucket through the view-scoped task-bucket endpoint. Existing comments, attachments, relations and task IDs should not be recreated.
6. Share a project created by HermesAgent with the exact existing user `maksym`, permission 2, and read back the sharing. A project owned by HermesAgent is not automatically visible to Maksym. Existing unrelated grants must remain unchanged.
7. Read back every write. At completion, verify the entire original ID set, exact intended project/bucket membership, titles, descriptions, done/done_at, priorities/dates/repeats, attachments, assignees, relations, original labels, and comment counts.
8. Before deleting a column, refresh actual membership through project tasks with `expand=buckets`. Delete only after confirming it is empty, or move its tasks safely before deletion. Re-read the bucket list after every DELETE and verify all task IDs, fields and surviving memberships afterward. Keep project workflow descriptions and current skill/memory metadata aligned with intentional column removals; historical migration snapshots are not the desired current layout.

## Permissions and view settings

On the inspected instance, Read & Write permission 1 can rename/create/update buckets, move tasks, add labels and update the project description, but **creating or updating project views requires Admin permission 2**. An HTTP 403 is a blocker, not permission to elevate the account or use another user's credentials. Verify the allowed work, clearly report the remaining blocker, and ask the project owner to grant the needed permission. Homelab is owned by maksym and HermesAgent has permission 1 unless explicitly upgraded; do not assume its daily active filter was completed.

For an authorized view update, preserve the full view object; set `default_bucket_id` to Ідеї, `done_bucket_id` to Завершено, explicit position and filter. The done bucket changes done semantics, so do not point it at Скасовано.

An active list filter is `done = false && labels not in <cancelled-label-id>`, with `filter_include_nulls = true` so unlabelled tasks remain visible. Verify its exact returned ID set against tasks that are not done and not cancellation-labelled. A cancelled list uses `labels in <cancelled-label-id>`. Full Kanban retains all five states; cancelled tasks are excluded from the separate daily active list, not deleted or falsely completed.

## Pagination pitfall

Kanban `/views/<view>/tasks` paginates tasks inside each returned bucket, while its pagination headers can count only buckets. Never conclude an inventory is complete because `X-Pagination-Total-Pages` is 1. Use direct project tasks with `expand=buckets` to get a trustworthy inventory, or keep fetching view pages until each bucket's collected unique task count equals its `count`. A query `filter=bucket_id = N` can return no matches despite populated buckets; actual membership is view-scoped.

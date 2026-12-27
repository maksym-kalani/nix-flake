# Vikunja API reference

Keep credentials and bearer headers out of argv, shell variables printed by tracing, and tool output. Resolve the requested task, project, view, bucket, and any requested labels before using their IDs below.

## Authenticated Python transport

Put the client in a readable Python file. Under the active command-approval policy, run it with `uv run --with requests --with python-dotenv python <script.py>`. Include `--with markdown` when the client imports Markdown conversion. An isolated uv interpreter does not inherit packages from another Python process; include every imported third-party dependency explicitly.

```python
import os
from pathlib import Path
import requests
from dotenv import dotenv_values

env_file = os.environ.get("VIKUNJA_ENV_FILE")
file_settings = dotenv_values(Path(env_file).expanduser()) if env_file else {}
settings = {**file_settings, **os.environ}
base = "https://todo.laufin.xyz/api/v1"
session = requests.Session()

def api(method, path, **kwargs):
    response = session.request(method, base + path, timeout=30, **kwargs)
    response.raise_for_status()
    return response.json() if response.content else None

token = settings.get("VIKUNJA_API_TOKEN")
if not token:
    required = ("VIKUNJA_USERNAME", "VIKUNJA_PASSWORD")
    missing = [key for key in required if not settings.get(key)]
    if missing:
        raise RuntimeError("Set VIKUNJA_API_TOKEN or configure: " + ", ".join(missing))
    login = api("POST", "/login", json={
        "username": settings["VIKUNJA_USERNAME"],
        "password": settings["VIKUNJA_PASSWORD"],
    })
    token = login["token"]
session.headers["Authorization"] = "Bearer " + token
```

Never print settings, login responses, session headers, or token-bearing requests. Prefer exported values over dotenv values. Reuse this session for all operations and follow pagination for inventory reads.

## Create a task

Task creation uses PUT; ordinary updates use POST.

```python
task = api("PUT", f"/projects/{project_id}/tasks", json={
    "title": title,
    "description": description,
    "done": False,
})
task_id = task["id"]
verified = api("GET", f"/tasks/{task_id}")
assert verified["title"] == title and verified["description"] == description
```

For requested or project-required labels, resolve each existing label ID, attach it with `PUT /tasks/<task_id>/labels` using `{"label_id": <label_id>}`, and verify the labels in the task readback.

### Resume a partially completed creation

1. Immediately after the create response, save a private local receipt containing the returned API task ID and the resolved project/view/bucket IDs. Do this before adding labels or moving buckets; task creation and these follow-up operations are separate writes.
2. If a later operation fails, read `GET /tasks/<saved_api_id>` and confirm the project and intended content. Add only missing labels or membership, then repeat the normal content-and-view readback. Do not rerun task creation to repair a label or bucket failure.
3. If the create response itself was lost or timed out, search the destination project's complete paginated inventory for the intended title and distinguishing description before retrying the create. An uncertain response is not proof that the task was never written.

Keep receipts free of credentials. Use the API task ID for recovery and direct task URLs; retain the separate project-scoped index for the human-facing task number.

## Set Kanban membership

Use the dedicated view-scoped endpoint rather than updating the task's generic `bucket_id`:

```python
api("POST", f"/projects/{project_id}/views/{view_id}/buckets/{bucket_id}/tasks", json={
    "task_id": task_id,
    "bucket_id": bucket_id,
    "project_view_id": view_id,
})
```

Read the paginated `GET /projects/<project_id>/views/<view_id>/tasks` result and locate the exact task inside the intended bucket. A task object's generic `bucket_id` can remain zero; neither that field nor the write response proves view membership. Use the complete-inventory recipe in `SKILL.md` when verifying multiple tasks or declared totals.

## Place one task first in a bucket

1. Resolve the task from its creation receipt or exact project inventory. After an interruption, resume the same task instead of creating another.
2. Snapshot the complete view with `sort_by=position` and `order_by=asc`. Merge nested task pages by task ID until each bucket's collected size equals its declared `count`. Compare the union with the complete project inventory; stop and refresh on concurrent membership changes.
3. Set the requested bucket through the dedicated membership endpoint. Refresh the view before choosing the position.
4. Choose a finite, nonzero position below the destination bucket's first task, unoccupied anywhere in the view. For a nonempty view, a tested conservative choice is half the global minimum when positive, otherwise the global minimum minus 65536. Exclude the target task when calculating that minimum. This changes only the target and avoids collisions with other buckets.
5. Read the live position schema, then write only the target's view position:

```python
api("POST", f"/tasks/{task_id}/position", json={
    "task_id": task_id,
    "project_view_id": view_id,
    "position": new_position,
})
```

6. Re-read the exact task and complete sorted view. Assert that the target is the first item in the intended bucket. Verify its approved description, labels, and unfinished state when applicable. Compare every other task's bucket, numeric position, relative order, and protected fields with the snapshot. Report success only after these checks; moving buckets alone does not establish top placement.

## Add and verify a comment

```python
created = api("PUT", f"/tasks/{task_id}/comments", json={"comment": comment_html})
comment_id = created["id"]
assert api("GET", f"/tasks/{task_id}/comments/{comment_id}")["comment"] == comment_html
```

Comment creation uses PUT. HTML paragraphs render; never include credentials in comments.

## Complete an existing task without wiping fields

1. Resolve the task by project-scoped index and context, then read its full current object and current view membership.
2. Save a private pre-edit snapshot. If it is not already done, preserve the full payload and change only `done`:

```python
import copy

before = api("GET", f"/tasks/{task_id}")
if not before["done"]:
    payload = copy.deepcopy(before)
    payload["done"] = True
    api("POST", f"/tasks/{task_id}", json=payload)
after = api("GET", f"/tasks/{task_id}")
assert after["done"] and not after["done_at"].startswith("0001-")
for field in ("title", "description", "project_id", "labels", "assignees", "priority", "due_date"):
    assert after.get(field) == before.get(field)
```

3. Move it to the current completed bucket only if needed, then independently verify view membership. Skip redundant writes and comments if completion and membership were already correct.

Do not use a guessed `/done` endpoint or send only `{"done": true}`: partial task updates can reset unrelated fields. Explicitly deferred follow-up remains separate from a user-requested completed board status.

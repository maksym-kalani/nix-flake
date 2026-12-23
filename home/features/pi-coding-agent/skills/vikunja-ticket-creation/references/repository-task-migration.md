# Migrate repository task files to Vikunja

## Inventory and mapping

1. Pin the actual repository base. Read its instructions, every task-only Markdown file, the full local board, and the complete paginated destination project. Keep private before snapshots and a durable recovery receipt outside the repository.
2. Enumerate every actionable board row and every live task file in a manifest. Map each to an existing API task ID or an explicit new task. Preserve existing IDs, comments, attachments, dates, priorities, assignees and historical completion. Keep broad epics when they contain additional journeys; avoid duplicating the same actionable scope. Reusing a broad task for a specific story requires preserving its other scope explicitly.
3. Treat retained PRD/SDD and decision registers as specifications. They remain in the repository unless their removal is requested. Resolve stale task-file status against fresh PR metadata. Open reviewed implementation stays pending merge; removed historical tasks must not be recreated as pending merely because other documents still reference their IDs.

## Migration and verification

1. Allocate tasks first and immediately save each returned ID. On uncertain creation, search the complete inventory before retrying. Render complete descriptions only after all destination IDs exist, so dependencies can use direct task links.
2. Preserve all required-work and acceptance items, decisions, exclusions and deferred requirements. Convert relative Markdown links using each source file's directory. Coverage copied from a board has the board's link base, which may differ from the task-file base. Use immutable source links as provenance; the live task itself must retain actionable content.
3. Reuse or create the requested category labels, plus the original Hermes label on new tasks. A superseded or rejected task belongs in a cancellation state and must not imply implementation completion. If its board lacks that state, preserve other buckets and add a clear cancellation bucket when migration requires it.
4. Read back every exact task, then enumerate the complete project with expanded view-scoped buckets. Verify exact ID-set equality, titles, full descriptions, status, intended labels, preserved fields and membership. Verify both ends of native relations. Compare each original checklist item to normalized rendered HTML text; matching counts alone can hide lost requirements. Reconcile every source board row through the manifest.

## Rewriting tickets after migration

1. Resolve the requested project, view, and column through the API. Freeze the exact task IDs, descriptions, comments, labels, membership, and positions. A column rewrite does not authorize changes to other columns or sorting.
2. Find the original document revision from migration provenance or the commit that removed the repository tracker. Use `git log --all -- <source-path>` to locate relevant changes, then `git show <revision>:<source-path>` to recover the source. Read deciding diffs with `git show <revision> -- <source-path>`; commit subjects alone do not establish requirements.
3. Compare the original task, current PRD/SDD, current integration-branch behaviour, and later explicit decisions. Record each source revision and what it establishes. Keep historical sketches distinct from approved requirements, and rejected implementation distinct from delivered behaviour.
4. Classify the evidence before drafting. Preserve settled requirements when a PRD covers them. For a backlog-only idea, retain its stated journey and identify missing detailed discussion and PRD. When historical planning exists, identify its unapproved status instead of claiming the topic was never discussed. Without reliable discussion evidence, state the evidence limit rather than asserting absence.
5. Treat a missing PRD as a limit on established requirements. The full-description rule preserves all agreed scope; it does not authorize selecting routes, permissions, limits, state transitions, or architecture. Do not generate an Open questions list from gaps; apply the project's explicit question rule.
6. If parallel drafting is requested, give each ticket its own worker and output artifact. Share an immutable source pack and the writing standard. Workers draft only; the coordinator verifies identity, source coverage, format, and the exact returned ID set. Stop superseded grouped assignments when scheduling changes, and do not treat their late results as new authorization.
7. Present complete proposed titles, descriptions, types, and label changes through the project's approval gate. Preserve unrelated fields. Re-read live content and membership before any approved write, then verify exact text, protected metadata, and unchanged non-target ordering.

## Repository cleanup

1. Delete task-only files only after migration verification. Update links in README, AGENTS, retained specifications and hidden tracked authoring skills/templates. Hidden files are excluded from default search results; include the full Git-tracked inventory in the stale-reference scan.
2. Verify the deleted-file set, allowlisted documentation edits, unchanged code/dependencies and absence of newly broken links against the pinned base. Preserve unrelated historical broken links as explicit baseline limitations.
3. Follow repository publication gates. When restore blocks formatting on an unchanged vulnerable dependency, reproduce the same failure on clean base. Do not suppress audit or change dependencies within a documentation-only migration. Obtain an explicit narrow exception or dependency-repair scope before committing against a mandatory failed gate; disclose the blocker in the PR. Formatting with --no-restore is separate evidence and does not make restore, build or CI pass.
4. Read back the published PR's exact base/head, body and file set. Inspect checks and report queued, failed and passed separately. A migration PR does not remove files from the base branch until merged.

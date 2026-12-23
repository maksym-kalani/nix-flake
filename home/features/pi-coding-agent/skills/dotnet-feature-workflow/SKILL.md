---
name: dotnet-feature-workflow
description: Guides .NET feature development from approved product and design docs through Luna implementation and independent live API QA. Use for docs-first .NET features, PRD or SDD alignment, or requests to implement with Luna and verify a running API.
---

# .NET feature workflow

The main agent owns the docs, user decisions, scenario list, and test environment. One Luna subagent implements; a separate, fresh Luna subagent writes and runs the live API checks. Follow the repository's conventions without imposing a solution layout, framework, database, or test stack.

## 1. Align the docs and get the go-ahead

- Read the feature request, repository instructions, related code, and existing product and design docs. Identify gaps, contradictions, and existing decisions that already cover the feature.
- Keep product requirements (PRD) about observable behavior and acceptance criteria. Keep the software design (SDD) about architecture, contracts, and technical decisions. Use the repo's equivalent docs if it uses other names; reference existing decisions instead of restating them.
- Ask the user about unresolved product, architectural, and technical choices. Show the viable options, trade-offs, and a recommendation; don't turn a recommendation into a decision. Update the docs with the user's answers and get approval. If requirements change later, realign the docs, implementation brief, and cases before accepting the result.
- Wait for an explicit implementation go-ahead after the docs and decisions are aligned. That go-ahead also authorizes the later QA launch; do not ask again just to start QA. It does not authorize Git publication or other unrelated actions.

## 2. Launch implementation and name QA scenarios in parallel

- Load the `pi-subagents` skill for delegation. Resolve Luna using the available model list rather than pinning a model ID here. Use Luna for both roles; if unavailable or ambiguous, ask rather than substituting another model.
- Launch one asynchronous Luna implementation subagent. Hand it the working directory and ref, approved docs, scope, edit and Git permissions, expected automated tests and repo checks, and what to report. Give it ownership of implementation and test edits. Ask it to stop for unresolved decisions and return changed files, checks run, and blockers.
- While Luna implements, list scenario names from the approved acceptance criteria. Name the happy path, relevant negative cases and boundaries, and regressions. Leave requests, setup steps, and assertions to Luna QA.

## 3. Run independent QA against the finished build

- Wait until Luna finishes and review the changes and build/test results. Do not launch QA against a moving or stale build. If the feature has no live API surface, agree on an alternative with the user rather than inventing an endpoint or silently skipping verification.
- The main agent starts the completed .NET API and required dependencies using the repo's workflow. Use a local, isolated environment with disposable data and test credentials, never production or shared development data. Confirm readiness and that the running API is from the intended code before handoff.
- Launch a fresh Luna QA subagent with the scenario names, approved docs, ref, base URL, and test-data boundaries. Have QA turn each scenario into runnable `curl` checks with any fixture setup, expected status and body or state change, follow-up requests, and reset steps. Expectations come from the approved docs, not the live response; QA should ask the main agent about gaps.
- Have QA run the checks against the real API and report pass/fail/blocked for each scenario, with redacted evidence and reproducible requests for failures. In-process tests do not substitute for live checks. QA may use the disposable test data but should not edit implementation or docs. Keep QA scripts outside the worktree unless the user asks to keep them in the repo.

## 4. Fix, retest, and report

- Separate implementation failures from environment blockers and unclear requirements. Send confirmed bugs back to the implementation agent with the failed case and evidence; ask the user about contract ambiguities instead of weakening the case. Rebuild and restart the API from the fixed code, reset test data as needed, and have QA rerun the failed and affected cases. Keep the implementation and QA roles separate.
- Report the docs and implementation state, automated checks, live pass/fail/blocked totals, and any remaining gaps. Call the feature verified only when the required checks and cases passed against the final code. Stop the services and remove the disposable resources the main agent created. Stage, commit, push, or open a PR only as authorized.

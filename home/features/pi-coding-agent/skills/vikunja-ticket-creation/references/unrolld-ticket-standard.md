# Unrolld ticket description standard

This standard applies only to Unrolld tasks in Vikunja. Other projects retain the existing skill procedures.
It adapts the user-provided `assist-jira-ticket.zip` with Maksym's approved choices.

Read [the templates](unrolld-ticket-templates.md) before composing a description.
The main skill remains authoritative for API transport, identity resolution, preservation, and verification.

## Scope

Use three description types:

| Description type | Type label |
|---|---|
| Feature | `Фіча` |
| Technical task | `Техборг` |
| Bug | `Баг` |

The type is not a title prefix. These templates require neither epics nor parent tasks.
Use existing task relations when the requested work establishes them. Do not invent a task hierarchy.
Resolve labels from the current inventory. Ask before creating a missing label.
Retain the main skill's existing Hermes-label rule for new tasks.
Preserve unrelated labels. Show proposed type-label changes in the approval preview.

## Approval before writing

1. Resolve the exact project and authorized task set.
2. Read the supplied requirements and any existing governing documents.
3. Select the corresponding template and prepare the complete proposed text.
4. Show the full title, description, type, and proposed type-label changes.
5. Wait for Maksym's explicit approval before writing.
6. Write only the approved change, then perform the main skill's readback checks.

A request to create a task starts drafting. It does not waive the text-approval step.
If a substantive change becomes necessary after approval, show the revised text before writing.
Do not create tasks or labels merely to test the workflow.

## Existing tasks

When editing a description, convert the entire description to its corresponding template before requesting approval.
Preserve requirements, accepted decisions, relevant historical evidence, and explicit exclusions.
Show the complete replacement description. Do not append a second competing description beneath the original.
A title-only request does not authorize rewriting the description.
Do not reformat neighbouring tasks or migrate the board automatically.
Preserve task IDs, comments, attachments, relations, status, manual position, dates, priority, and assignees unless separately authorized.

## Requirement sources

The source can be our conversation, supplied materials, or a governing document.
A separate document is required only when it exists and applies to the work.
Read relevant existing documents. Do not invent document paths or links.
Treat later explicit decisions as authoritative over superseded wording. Identify conflicts without deciding unresolved product questions.
Keep the task within the requested capability or technical gap.

### Restatement level

There are two levels:

- With a covering PRD, summarize the relevant rules and journeys.
  Leave exact field limits, vocabulary values, and numeric caps in the PRD.
- Without a covering PRD, include the complete agreed requirements in the ticket.
  Do not omit a requirement when no other specification carries it.

Apply the level to the ticket's actual scope, including a single capability within a larger feature.
A bug retains exact expected and observed behaviour even when a PRD exists.
Do not invent values to complete a full-level description. Ask about missing consequential requirements.

## Titles

Use an English noun phrase of at most 80 characters.
Use no `FE:` or `BE:` prefix and no type prefix.
A bug title names the incorrect behaviour.
Preserve technical identifiers and proper names accurately.

Examples:

- `Public profile avatars and links`
- `Atomic registration and normalized-email uniqueness`
- `Usable recovery tokens for deleted accounts`

## Language and structure

Follow the original skill's ASD-STE100 writing rules:

- Limit instruction sentences to 20 words and descriptive sentences to 25 words.
- Use active voice and a named subject.
- Give one instruction per sentence.
- Use one consistent term for each concept.
- Prefer the simplest exact word.
- Limit a paragraph to six sentences.

Preserve code, identifiers, paths, operation names, and exact quoted messages.
A word-count check alone does not establish complete ASD-STE100 compliance.

Use the template's named headings in their specified order.
Keep descriptions concise. Omit empty optional blocks instead of writing `None`.
Use prose for Description and User story, numbered lists for Steps, and bullets for the remaining blocks.
Use the existing Vikunja transport to preserve headings, lists, links, and inline code in rich text.
Do not copy Jira-specific `contentFormat`, ADF, custom fields, connector calls, or project constants.

## Acceptance criteria

Describe observable required outcomes and the conditions that violate them.
Keep each criterion focused on one rule.
Keep the criteria at the selected restatement level.
Do not add separate Tests, Test plan, or test-case lists.
Do not populate descriptions with test IDs, test method inventories, or verification command transcripts.
For bugs, describe the observable result that establishes resolution.
This writing rule does not remove implementation verification required by the repository.

## Open questions

Include this optional block only for unresolved questions already raised in our conversation.
A document-only question does not qualify unless our conversation raised it too.
Do not generate questions to fill the template.
Do not reopen answered questions or convert deferred work into a new question.
If no qualifying question remains, omit the heading.

## Provenance footer

Always end the description with `Source:`.
Use a real source link with meaningful link text when one exists.
Otherwise, use a short source attribution, such as `Source: Discussion with Maksym`.
Do not invent a conversation URL, document, date, or approval record.

Put `PRD:` directly before `Source:` when a PRD covers the work.
Omit `PRD:` when no PRD applies or when `Source:` already links that same PRD.
Use actual repository and document links. Use a section anchor when it identifies the relevant deciding text.
Do not retain the original employer's Jira projects, Bitbucket paths, or field IDs.

## Pre-write checklist

Before showing the draft, verify:

1. The project is Unrolld, and every targeted task is within the authorized set.
2. The title follows the noun-phrase rule and the 80-character limit.
3. The selected template contains its required blocks in order.
4. Empty optional blocks and separate test sections are absent.
5. The description follows the PRD-backed or full restatement rule.
6. Acceptance criteria state observable outcomes without invented requirements.
7. Open questions are unresolved and were already raised in our conversation.
8. The provenance footer contains only real links or accurate source attribution.
9. Proposed type labels match the selected template; unrelated metadata remains unchanged.
10. The English prose follows the stated ASD-STE100 rules.

Before writing, verify explicit approval of the complete proposed text.
After writing, read the exact task and verify the approved text and authorized metadata changes.
Verify view membership independently. A successful API response alone does not establish completion.

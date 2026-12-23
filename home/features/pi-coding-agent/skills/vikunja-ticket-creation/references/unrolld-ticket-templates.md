# Unrolld ticket templates

Use these templates only with [the Unrolld standard](unrolld-ticket-standard.md).
Replace placeholders with agreed requirements. Optional blocks appear only when they have relevant content.
Do not publish unresolved placeholders. Show the complete draft and wait for approval before writing.

## Feature

Type label: `Фіча`.
Required blocks: Description, User story, Acceptance criteria, and the Source footer.
Optional blocks: Out of scope, Design, Related tasks, and qualifying Open questions.
Keep the description focused on the user's problem and business outcome.

```markdown
### Description
{The problem, the intended user, and the outcome.}

### User story
As a {role}, I want {capability} so that {benefit}.

### Acceptance criteria
- {An observable business rule and its failure boundary.}

### Out of scope
- {Excluded work, when relevant.}

### Design
- {An existing design reference, when available.}

### Related tasks
- {A confirmed relation or dependency, when relevant.}

### Open questions
- {An unresolved question already raised in our conversation.}

PRD: {when applicable}
Source: {a real link or a short source attribution}
```

## Technical task

Type label: `Техборг`.
Required blocks: Description, Acceptance criteria, Technical notes, and the Source footer.
Optional blocks: Out of scope, Related tasks, and qualifying Open questions.
A technical task requires no parent story or frontend/backend title prefix.
Technical notes identify the target and relevant design constraints without inventing affected files.

```markdown
### Description
{The technical gap and the intended outcome.}

### Acceptance criteria
- {An observable technical requirement and its failure boundary.}

### Technical notes
- {The target repository or component and relevant constraints.}

### Out of scope
- {Excluded work, when relevant.}

### Related tasks
- {A confirmed relation or dependency, when relevant.}

### Open questions
- {An unresolved question already raised in our conversation.}

PRD: {when applicable}
Source: {a real link or a short source attribution}
```

## Bug

Type label: `Баг`.
Required blocks: Steps, Expected, Actual, Acceptance criteria, and the Source footer.
Optional blocks: Preconditions, Scope, and qualifying Open questions.
Use exact expected and observed behaviour even when a PRD exists.

```markdown
### Preconditions
- {The required starting state, when relevant.}

### Steps
1. {An action and its input.}

### Expected
- {The required behaviour.}

### Actual
- {The observed behaviour.}

### Acceptance criteria
- {The observable condition that confirms the defect is resolved.}

### Scope
- {Affected and unaffected cases, when known.}

### Open questions
- {An unresolved question already raised in our conversation.}

PRD: {when applicable}
Source: {a real link or a short source attribution}
```

## Shared conditions

- Keep the order of blocks that remain after optional blocks are omitted.
- Include no Tests, Test plan, or separate test-case list.
- Include Open questions only for unresolved questions already raised in our conversation.
- Always end with Source. Put an applicable PRD link immediately before it.
- Omit the PRD line when Source already links that same PRD.
- With a covering PRD, summarize requirements without repeating exact limits, values, or numeric caps.
- Without a covering PRD, retain the complete agreed requirements.
- Use existing links or accurate source attribution. Never invent provenance.

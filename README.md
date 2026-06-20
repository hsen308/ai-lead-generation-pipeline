# AI Lead-Generation Pipeline

A sanitized architecture case study for a system I built to turn cold local-business research into relevant, reviewable outreach.

This repository intentionally documents the system design rather than publishing production code, prospect data, private prompts, credentials, or client information.

## Problem

Manual prospecting is slow and generic outreach is easy to ignore. The system reduces repetitive research and demo setup while keeping a human in control of what is sent.

## Workflow

```mermaid
flowchart LR
  A[Research local businesses] --> B[Normalize lead records]
  B --> C[Generate a tailored demo brief]
  C --> D[Build and deploy a personalized demo]
  D --> E[Draft an assisted outreach message]
  E --> F[Human review]
  F --> G[Outreach]
```

### Research

Collect publicly available business details relevant to qualification, then normalize them into structured lead records.

### Demo generation

Use the normalized record to prepare a business-specific content brief and generate a deployable website demo without copying private material.

### Human review

Review the business details, generated demo, wording, and destination before any outreach is sent.

### Outreach

Send the approved demo link with a concise message that explains why the example is relevant to that business.

## Design principles

- Keep structured data separate from presentation templates.
- Make every generated artifact traceable to one lead record.
- Require human review before external communication.
- Prefer deterministic validation around AI-generated output.
- Store secrets outside source control.

## Technology areas

Python · JavaScript · Structured files · Web automation · AI-assisted content generation · Static deployment

## Privacy and safety

- No prospect list or personal contact data is included.
- No credentials, tokens, cookies, or private prompts are included.
- No automated message-sending code is published.
- Examples remain conceptual and cannot contact anyone.

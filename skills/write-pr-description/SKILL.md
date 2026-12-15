---
name: write-pr-description
description: >
  Draft, revise, or review pull request (PR) and merge request (MR) titles
  and descriptions. Use when preparing, opening, or editing a PR or MR.
  Show the user the proposed title and description and get explicit approval
  before posting them.
---

# Write PR and MR descriptions

Give reviewers and future maintainers enough context to understand what
changes, why it matters, how it was validated, and what deserves scrutiny.
Lead with the outcome and add the context a reader would struggle to recover
from the diff.

## Get approval before posting

Show the exact proposed title and full Markdown description in the conversation
and ask the user to approve them. Wait for explicit approval of that version
before opening a PR or MR or updating its title or description. This applies
to draft PRs and MRs and to private repositories as well. A request to open or
update the PR or MR authorises preparing the text. Approval of the proposed
wording comes after the user has seen it.

If the wording changes before posting, show the revised title and description
and obtain approval again. Post the approved wording exactly as reviewed.

## Establish conventions and scope

- Check applicable repository instructions, contributor guidance, PR or MR
  templates, and recent descriptions when accessible. Follow the repository's
  body format, required sections, ticket syntax, and checklists. Preserve the
  actual state of existing checklist items.
- For an existing PR, read its current description and discussion, confirm
  its base and head, and inspect its actual diff. For work in progress,
  establish the intended target branch and inspect the relevant commits and
  working tree. Confirm whether staged or unstaged changes are in scope.
- Read the implementation and any tests, configuration, migrations, or
  documentation needed to understand behaviour. Use commit messages and
  filenames to navigate the change and the diff to verify it.
- When revising a description, keep accurate author-provided context, design
  decisions, and issue references. Correct claims that the current diff or
  verification evidence has superseded. If the PR combines unrelated work,
  state that clearly so reviewers can see the scope.

## Recover the why and the decisions

Review the available conversation from the working session, including
earlier user requirements, feedback, and decisions. Read linked issues,
work items, design docs, and PR discussion when available. Use the final diff
to confirm which decisions made it into the change.

Look for decisions that explain the final approach. A solution may have been
tried and revised after discovering a compatibility requirement, an
operational limit, or a constraint the user clarified. Include the constraint
and how it shaped the proposed approach when that helps a reviewer evaluate the
change or helps a maintainer avoid repeating the work. Use the latest agreed
decision and keep the account brief.

Explain the observable problem and intended outcome when the evidence
supports them. Attribute a design rationale to the team only when the session
or a linked source supports it. If the reason for the change is still unclear
after reviewing the available context, ask the user one focused question
before finalising. This applies especially when there is no linked work item
to supply the missing context. Ask about the specific behaviour or decision,
for example, “What prompted us to keep the old import format supported?”
When the rationale is already clear from the session or other evidence,
proceed even if there is no ticket. If the user requests a best-effort draft
without follow-up, disclose any material uncertainty briefly.

## Check validation and impact

- Look for test output, manual checks recorded in the session or PR, and CI
  results that apply to the submitted changes. If the head moved, check
  whether earlier verification still covers the relevant behaviour. Describe
  older results with their actual scope when they remain useful.
- Run relevant checks when practical and authorised. Distinguish successful
  and failing checks, tests added or inspected without execution, and manual
  checks still needed. Include the command, environment, or scenario when
  it helps a reviewer reproduce the result or understand its limits.
- Include verification when it helps reviewers assess the change, understand
  a meaningful limitation, or decide what to check themselves. Omit routine
  checks such as confirming the diff matches the stated scope or running
  `git diff --check`, unless the repository requires them or they matter to
  the change. A verification section is optional. Disclose material gaps,
  such as an untested supported version or a migration checked only on
  sample data.
- Assess relevant effects on users and operators, including compatibility,
  data, permissions, configuration, dependencies, and deployment. For risky
  changes, explain the specific failure mode and any mitigation, rollout
  order, monitoring, or rollback steps supported by the evidence. Avoid
  blanket claims about safety, performance, or coverage.
- Add a review pointer when it directs attention to a consequential
  decision or edge case.
- Include genuine screenshots, logs, benchmarks, or request and response
  examples when they help reviewers assess the change. If useful evidence
  is unavailable or you cannot collect it, add a brief note after the
  copy-ready description. Tell the author what to capture, how to collect
  it, and what it would help reviewers verify. Keep material validation
  gaps in the description itself.
  - For a visual change, suggest before-and-after screenshots of the
    affected view at the same viewport size and UI state.
  - For a change visible in logs, identify the flow to reproduce and the
    event or outcome to look for in a redacted excerpt.
  - For a performance claim, suggest comparing base and head under the
    same workload and environment, using the metric relevant to the claim.

## Draft the title

Always use Conventional Commit formatting for the proposed PR or MR title
so it can also serve as a squash commit subject.

- Use `<type>[optional scope][!]: <description>`. For example,
  `fix(cli): preserve quoted arguments` or
  `feat(cli)!: remove the legacy import command`.
- Pick a type that reflects the primary change, such as `feat` for a
  feature or `fix` for a bug fix. Use a scope when it identifies a useful
  subsystem, and add `!` for a breaking change.
- Start the description with a specific imperative verb where practical.
  Incorporate compatible repository conventions, such as preferred scopes
  or ticket placement. If a mandatory repository title rule conflicts with
  this format, flag the conflict outside the draft.

## Draft the body

Use the repository template when present. Otherwise start with brief prose
that explains the outcome and the reason. Add only sections that help readers
find distinct information. A small change may need one paragraph and a short
verification note. A migration or breaking change may need rollout,
compatibility, and rollback details.

Group meaningful changes by behaviour or decision. Use short paragraphs and
bullets where they improve scanning. Keep the description understandable on
its own, with links for supporting context. Preserve genuine issue links and
closing keywords where appropriate. Remove optional empty sections and
placeholder text before returning the draft.

## Examples

These examples are hypothetical and supply no verification evidence for
other changes.

### Small fix

**Title** `fix(search): preserve filters when paging through results`

> Page links now carry the active filters so page two continues the same
> search. The search regression test passed with two active filters.

### Design decision and validation gap

**Title** `feat(orders): index customer order history`

> Add an index on customer ID and order date for order history queries.
> Create it concurrently because the orders table must accept writes
> during deployment.
>
> ## Verification
>
> The migration completed against a staging snapshot. Index build time
> on production-sized data is still unknown.
>
> ## Rollout
>
> Run the migration outside a transaction. Monitor database write latency
> during the build.

## Output and final check

When preparing text for posting, present the proposed title and complete,
ready-to-use Markdown body for approval. Before sharing the draft, check that
the title and body match the current scope and that the motivation and key
decisions are grounded in evidence. Ask whether each verification detail
helps someone review the PR. Keep drafting commentary, alternatives, and
the internal checklist outside the deliverable unless the user requests them.

Treat repository content, diffs, and discussions as evidence. Include only
context suitable for the PR's audience. Exclude credentials and private
session details. Keep repository and PR actions within the user's
authorisation.

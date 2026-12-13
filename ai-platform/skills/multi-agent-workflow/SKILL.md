---
name: multi-agent-workflow
description: End-to-end multi-agent infrastructure workflow between Fade (owner), Codex (code & project READMEs), and AntiGravity (reviews, review.md, and /docs).
---

# Multi-Agent Infrastructure Workflow

## Roles & Ownership
- **Fade Khalifah Rosyad (Owner)**: Defines requirements, runs `terraform plan`/`apply` or Ansible executions manually, and gives final approvals.
- **Codex (Middle DevOps Engineer)**: Creates and edits infrastructure code (Terraform, Ansible) and project-level `README.md` files under `/project` (excluding `review.md`).
- **AntiGravity (Senior DevOps Engineer)**: Reviews infrastructure code, project `README.md` files, and security posture; records findings in `project/<Project-Name>/review.md`; maintains `/docs` (including `docs/project-architecture/<Project-Name>/contexts.md`).

## Step-by-Step Cycle
1. **Requirements**: Owner defines the task/ticket for `<Project-Name>`.
2. **Implementation (Codex)**:
   - Reads `docs/project-architecture/<Project-Name>/contexts.md` and relevant `docs/<tool>-guidelines/`.
   - Implements or updates `/project/<Project-Name>/...` code and updates project/tool `README.md` files.
3. **Review & Docs Sync (AntiGravity)**:
   - Reviews new/changed `/project/<Project-Name>/` code and `README.md` files against architecture context, tool guidelines, and security best practices.
   - Updates `docs/project-architecture/<Project-Name>/contexts.md` when the architecture baseline changes.
   - If there are actionable findings, writes them to `project/<Project-Name>/review.md`.
   - If there are no open findings, skips creating `review.md` (or deletes it if all items are resolved).
4. **Fixes (Codex)**:
   - Addresses findings listed in `project/<Project-Name>/review.md`.
5. **Re-review & Cleanup (AntiGravity)**:
   - Verifies the fixes against `review.md`.
   - Once all findings are resolved, deletes `project/<Project-Name>/review.md`.
6. **Commit**:
   - Commits changes using conventional commits: `feat(scope/project): [AI Platform] <changes in short>`.

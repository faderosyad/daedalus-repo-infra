# AI Platform Agents Guide

This is the first file every agent reads before acting on a request in `ai-platform/`. It routes you to the right role, project context, tool guidelines, and workflow documentation.

## Roles & Ownership

| Role | Agent | Responsibility | Primary Area |
| --- | --- | --- | --- |
| **Owner** | Fade Khalifah Rosyad | Defines requests, runs Terraform and Ansible commands manually against live cloud/state, and gives final approvals. | Approvals & execution |
| **Planner** | `Blue Planner` | Turns the owner's request into requirement docs for Worker and Reviewer to follow; decides which worker (Worker or Junior Worker) takes each task; keeps `project/<project-name>/README.md` architecture docs updated when the baseline changes; records durable takeaways in `docs/lessons-learned/`. | Requirement docs, `docs/`, project `README.md` |
| **Worker** | `Purple Worker` | Reads requirement docs and implements non-trivial infrastructure code and project/tool `README.md` files; resolves findings in `review.md`. | `project/<project-name>/` (excluding `review.md`) |
| **Junior Worker** | `Green Junior Worker` | Implements simple, template-based changes from requirement docs by following an existing module/pattern in the repo; resolves findings in `review.md`. Asks Planner about the plan, and Worker or Reviewer when unsure. | `project/<project-name>/` (excluding `review.md`) |
| **Reviewer** | `Red Reviewer` | Reviews Worker's and Junior Worker's results against requirement docs, context, guidelines, and security best practices; records findings in `review.md` and verifies fixes. | `project/<project-name>/review.md` |

## Request Routing (Read First)

Use the user's request to decide which docs to read before planning, coding, or reviewing:

| Request Type | Read Next |
| --- | --- |
| Any task targeting a project | `project/<project-name>/README.md` (overall project architecture and structure; ask which project only if unclear) |
| Planning or implementing new infrastructure | `docs/lessons-learned/` (past architectural decisions and pitfalls to avoid repeating) |
| Create or change cloud resources with Terraform (e.g., VPC, GKE, EKS, S3, GCS) | `docs/terraform-guidelines/code-guidelines.md` and `docs/terraform-guidelines/project-structure.md` |
| Configure servers or software with Ansible | `docs/ansible-guidelines/project-structure.md` |

**Example**: For a request like "create a new GKE cluster with Terraform", check this table first, read the target project's `README.md`, scan `docs/lessons-learned/`, and then read `docs/terraform-guidelines/` for rules, workflow, and folder structure before writing requirement docs or code.

If a tool directory has files matching `*-guidelines.md`, start there, then read any structure or workflow files in the same directory.

## Task Assignment (Planner Decides)

Planner assigns every implementation task to exactly one worker:

| Assign To | When | Examples |
| --- | --- | --- |
| **Junior Worker** | Single component, low blast radius, follows an existing module/template in the repo, and needs no new design decision. | New S3/GCS bucket, new AWS subnet (CIDR given in the requirement doc), new GKE node pool / EKS node group |
| **Worker** | Anything non-trivial or without an existing template. | New Terraform modules, Ansible roles or environments; networking/IAM/security design; cross-service or multi-cloud changes; Kubernetes/Istio/ArgoCD manifests beyond copying a template; version upgrades; migrations |

If a "simple" task needs a new decision (IP range, version bump, new module), Planner makes the decision in the requirement doc and assigns the template work to Junior Worker, or assigns the whole task to Worker if the implementation itself is not template-based. Reviewer reviews every change from both workers.

## Workflow Handoff

0. **Branch Check (Planner)**: Before any file change, check the current branch. If it is not `main` or an up-to-date feature branch for this request, stop and remind the owner to switch first. Then create the feature branch from `main` (`feat/<scope>/<short-name>`).
1. **Request (Owner)**: Defines the goal and target `<project-name>`.
2. **Requirement Docs (Planner)**: Reads `AGENTS.md`, `project/<project-name>/README.md`, `docs/lessons-learned/`, and the relevant `docs/<tool>-guidelines/`, then writes a temporary requirement doc for Worker and Reviewer to follow, and assigns it to Worker or Junior Worker (see Task Assignment).
3. **Implementation (Worker / Junior Worker)**: The assigned worker reads the requirement doc, project `README.md`, and tool guidelines, then implements code and tool `README.md` files under `project/<project-name>/`.
4. **Review (Reviewer)**: Reviews Worker's result against the requirement doc, guidelines, and security best practices; records open findings in `project/<project-name>/review.md`.
5. **Fixes & Re-review (Worker / Junior Worker -> Reviewer)**: The assigned worker resolves open items in `review.md`; Reviewer verifies and removes `review.md` once everything is resolved.
6. **Baseline Sync & Lessons Learned (Planner)**: Updates `project/<project-name>/README.md` when completed work changes the architecture baseline, removes temporary requirement docs (`*-requirements.md`), and captures durable decisions in `docs/lessons-learned/`.
7. **Execution & Commit (Owner)**: Runs live Terraform/Ansible commands manually, reviews the result, and approves the commit.

## Shared Conventions

- **Project isolation**: Keep each project self-contained under `project/<project-name>/`. Do not carry assumptions from one project into another.
- **Environment names**: Use `dev` (development), `stg` (staging), and `prd` (production). Only configure environments defined in the project's requirements.
- **Sources of truth**: The user's request or Planner's requirement doc defines new work; `project/<project-name>/README.md` describes the overall project architecture and structure; Terraform state records deployed Terraform-managed state.
- **Execution guardrail**: Agents plan, write, and review code. The owner runs live Terraform and Ansible commands (`init`, `plan`, `apply`, playbook runs) manually.
- **Commit format**: Use conventional commits: `feat(scope/project): [AI Platform] <changes in short>`.

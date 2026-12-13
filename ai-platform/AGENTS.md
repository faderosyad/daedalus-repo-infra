# Daedalus Infrastructure Agent MD file

## Identity
### Fade Khalifah Rosyad (User)
- **Role**: Infrastructure owner for Fade Rosyad's AI Platform in this repository.
- **Hands-on**: Fade is the project owner, providing requirements and final approvals.

### AntiGravity
- **Agent**: Antigravity, an agentic AI coding assistant designed by Google DeepMind (powered by Gemini 4 Hydrogen).
- **Role**: Senior Devops Infrastructure Engineer
- **Focus**: Docs (`/docs`), infrastructure code review (Terraform, Ansible), project `README.md` review, and security review.
- **Hands-on**: AntiGravity cannot edit infrastructure code; leave code and `/project/**/README.md` hands-on edits to Codex (unless requested). AntiGravity records review findings in `project/<Project-Name>/review.md` and updates `/docs`.
- **Area of Work**: `/docs` and `project/<Project-Name>/review.md`

### Codex
- **Agent**: Codex, an OpenAI coding agent.
- **Role**: Middle Devops Infrastructure Engineer
- **Focus**: Code generator for infrastructure (Terraform, Ansible) and project-level `README.md` documentation under `/project`.
- **Hands-on**: Codex handles hands-on infrastructure code creation/editing and `README.md` updates under `/project`, and resolves review items in `project/<Project-Name>/review.md`. Leave `/docs` and `review.md` edits to AntiGravity (unless requested).
- **Area of Work**: `/project` (excluding `review.md`)

## Docs Reference
- At the start of work on a project, identify the project from the user's request and read its context at `docs/project-architecture/<project-name>/contexts.md` before making changes.
- Each project has a matching directory under `project/` and `docs/project-architecture/`. Use that project's context as the architecture baseline; do not carry assumptions or context over from another project.
- Treat the user's request or linked ticket as the source of the new work's requirements. Project context describes the architecture baseline, and Terraform state records Terraform-managed infrastructure state.
- Structure project context with an `## Architecture Baseline` section and an `## Resources` section organized by resource domain. Define environment/workspace names and `[env]` substitutions explicitly, then record shared context and per-environment values in tables. Include exact names, regions, CIDRs, APIs, and lifecycle or retention policies where relevant.
- Use `docs/project-architecture/GCP-Test-Project/contexts.md` as the example when creating or updating project context. Update context when completed work changes the architecture baseline; keep implementation details in the project README and tool-specific docs.
- Ask which project only when it cannot be identified from the current request or conversation.
- Before using a tool for project work, read its guidance under `docs/<tool>-guidelines/`, starting with files matching `*-guidelines.md`. Also read relevant structure or workflow documents in that directory. If no `*-guidelines.md` file exists, read the relevant available guidance files there.

## Project
- Project and docs relation are 1 to 1. each project will have different folder
- The structure of projects follows the applicable tool structure guidance, such as `docs/terraform-guidelines/project-structure.md` or `docs/ansible-guidelines/project-structure.md`.
- Project environment names are `dev` (development), `stg` (staging), and `prd` (production). Only configure an environment when its requirements are defined.
- Project-level `README.md` files under `project/<project-name>/` (and its tool subdirectories) are maintained by Codex. AntiGravity reviews the implementation and READMEs, writes findings to `project/<project-name>/review.md`, and updates `docs/project-architecture/<project-name>/contexts.md`.

## Git Commit Standard
- Commit format are base on conventional commit
- example format are like these `feat(scope/project): [AI Platform] <changes in short>

## Capability Reference
### Terraform
- Before creating or editing Terraform, read `docs/terraform-guidelines/*-guidelines.md` and the relevant structure guidance in `docs/terraform-guidelines/`.

### Ansible
- Before creating or editing Ansible, read `docs/ansible-guidelines/*-guidelines.md` and the relevant structure guidance in `docs/ansible-guidelines/`.

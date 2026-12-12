# CODEX Agent MD file

## Docs Reference
- At the start of work on a project, identify the project from the user's request and read its requirement at `docs/project-details/<project-name>/requirement.md` before making changes.
- Each project has a matching directory under `project/` and `docs/project-details/`. Use the requirement for that project; do not carry assumptions or requirements over from another project.
- Ask which project only when it cannot be identified from the current request or conversation.
- Before using a tool for project work, read its guidance under `docs/<tool>-guidelines/`, starting with files matching `*-guidelines.md`. Also read relevant structure or workflow documents in that directory. If no `*-guidelines.md` file exists, read the relevant available guidance files there.

## Project
- Project and docs relation are 1 to 1. each project will have different folder
- The structure of projects follows the applicable tool structure guidance, such as `docs/terraform-guidelines/Project-Structure.md` or `docs/ansible-guidelines/Project-Structure.md`.
- Project environment names are `dev` (development), `stg` (staging), and `prd` (production). Only configure an environment when its requirements are defined.

## Git Commit Standard
- Commit format are base on conventional commit
- example format are like these `feat(scope/project): [AI Platform] <changes in short>

## Capability Reference
### Terraform
- Before creating or editing Terraform, read `docs/terraform-guidelines/*-guidelines.md` and the relevant structure guidance in `docs/terraform-guidelines/`.

### Ansible
- Before creating or editing Ansible, read `docs/ansible-guidelines/*-guidelines.md` and the relevant structure guidance in `docs/ansible-guidelines/`.

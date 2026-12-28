# Fade Rosyad AI Platform

A personal infrastructure lab inside the Daedalus repository where I explore building, managing, and reviewing cloud infrastructure alongside a team of AI teammates.

## The Journey

The goal here is simple: treat AI agents like a real SRE engineering team while keeping a clear human-in-the-loop guardrail. I focus on setting direction, planning through markdown docs, and deciding what ships. My AI teammates handle planning requirements, writing infrastructure code, and reviewing each other's work. To keep things safe, all live cloud and remote-state commands (`terraform init/plan/apply`, Ansible runs) are still executed manually by me.

## Tooling & Workflow

Everything runs inside **OpenBot**, which lets multiple specialized agents collaborate in a shared project channel instead of relying on one catch-all prompt:

- **Planning first**: Every request starts with clear requirements grounded in the project's docs and tool guidelines.
- **Separated roles**: Different agents plan, implement, and review so mistakes are caught before anything hits the cloud.
- **Peer review across models**: Using a different model family for review gives a genuine second pair of eyes on code structure, effectiveness, formatting, and credentials.

```mermaid
flowchart LR
    Owner["Fade (Owner)<br/>Request & manual apply"] --> Planner["SRE Planner<br/>Requirement docs"]
    Planner --> Worker["SRE Worker<br/>Code & tool READMEs"]
    Worker --> Reviewer["SRE Reviewer<br/>Review & review.md"]
    Reviewer -->|Fixes needed| Worker
    Reviewer -->|Approved| Owner
```

## Meet the Team

| Role | Name | Focus | Platform | Current Model |
| --- | --- | --- | --- | --- |
| **Owner** | Fade Khalifah Rosyad | Requirements, approvals, and manual cloud execution | Human | — |
| **Planner** | `SRE Planner` | Principal SRE; turns requests into requirement docs and keeps project architecture docs updated | OpenBot (Antigravity) | Gemini Neon (Medium) |
| **Worker** | `SRE Worker` | Senior SRE; implements Terraform, Ansible, Kubernetes, and related tooling from requirement docs | OpenBot (Antigravity) | Gemini Helium (Medium) |
| **Reviewer** | `SRE Reviewer` | Senior SRE; reviews code effectiveness, structure, security/credentials, and formatting | OpenBot (Codex) | GPT-6 Luna (Medium) |

*Note: Models reflect the current OpenBot setup and may evolve as this lab grows.*

## Current Projects

- **[faderosyad-aws](project/faderosyad-aws/README.md)** — AWS infrastructure in `ap-southeast-3` (`dev`, `stg`, `prd`) with VPC networking and private S3 buckets.
- **[GCP-Test-Project](project/GCP-Test-Project/README.md)** — GCP infrastructure in `asia-southeast2` (`dev`, `prd`) with project setup, networking, GCS buckets, Pritunl VPN, and HAProxy VMs.

## Where to Go Next

- **[AGENTS.md](AGENTS.md)** — Entry point for agents: role ownership, request routing, workflow handoff, and shared conventions.
- **[Terraform Guidelines](docs/terraform-guidelines/code-guidelines.md)** — Conventions, variable patterns, workspaces, remote state, and AWS/GCP rules (plus [project-structure.md](docs/terraform-guidelines/project-structure.md)).
- **[Ansible Structure](docs/ansible-guidelines/project-structure.md)** — Standard layout for Ansible playbooks, roles, and inventories.

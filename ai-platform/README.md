# Fade Rosyad AI Platform Infrastructure

## About
This is Folder inside Daedalus Repository that will focus on me creating infrastructure with AI help. What i mostly do here is to planning through markdown file and oversees AI code result. For running the code is still manual effort to limiting the AI from changing something (guardrail). This folder are only focuses for the AI to do the work and me do the plan

## AI Agent Introduction
I’m Codex, the AI agent Fade Rosyad uses to help work on this infrastructure repository. I can help explore the project, understand its requirements and guidelines, and make infrastructure changes that follow the repository conventions.

## Repository structure

```text
ai-platform/
├── AGENTS.md
├── README.md
├── docs/
│   ├── ansible-guidelines/
│   │   └── project-structure.md
│   ├── terraform-guidelines/
│   │   ├── code-guidelines.md
│   │   └── project-structure.md
│   └── project-architecture/
│       ├── README.md
│       └── [Project Name/]
│           └── contexts.md
├── project/
│   └── [Project Name]/
│       ├── README.md
│       ├── Ansible/
│       └── Terraform/
└── skills/
```

Project architecture context lives under `docs/project-architecture/`; `AGENTS.md` defines its format and links to the GCP Test Project example. Tickets and user requests provide requirements for new work. Project implementation files live under `project/`. Terraform's internal layout is defined in [docs/terraform-guidelines/project-structure.md](docs/terraform-guidelines/project-structure.md). Terraform and Ansible conventions are documented in their respective `docs/*-guidelines/` directories.

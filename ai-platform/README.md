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
│   │   └── Project-Structure.md
│   ├── terraform-guidelines/
│   │   ├── Code-Guidelines.md
│   │   └── Project-Structure.md
│   └── project-details/
│       └── [Project Name/]
│           └── requirement.md
├── project/
│   └── [Project Name]/
│       ├── README.md
│       ├── Ansible/
│       └── Terraform/
│           └── [Resource Name]/
│               ├── README.md
│               ├── main.tf
│               ├── outputs.tf
│               ├── providers.tf
│               ├── terraform.tf
│               └── variables.tf
└── skills/
```

Project requirements live under `docs/project-details/`, while project implementation files live under `project/`. Terraform and Ansible layout conventions are documented in their respective `docs/*-guidelines/` directories.

# CODEX Agent MD file

## Docs Reference
- Look into docs folder to get reference about the contexts
- In docs folder there is many reference of the project. there will be `[index] [project name]` folder there
- Each folder have their own requirement. always asking what project that user want to work on

## Project
- Project and docs relation are 1 to 1. each project will have different folder
- The structure of all project is the same. you could refer to `/docs/[Tools]-Project-Structure.md` folder to look into the standard

## Git Commit Standard
- Commit format are base on conventional commit
- example format are like these `feat(scope/project): [AI Platform] <changes in short>

## Capability Reference
### Terraform
- Always use public provider as possible
- Always pin down the version of the resources that will be use
- After finish the terraform file, always run `terraform fmt` to tidy up its formatting
- After that please run the `tterraform plan -no-color > plan.txt` and summarize the result

### Ansible
- Always use public official collection as possible
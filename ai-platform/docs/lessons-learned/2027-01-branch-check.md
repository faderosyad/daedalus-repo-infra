# Lessons Learned: Check the Branch Before Any Change (2027-01)

- **Project**: All projects in `ai-platform/` (team workflow)
- **Scope**: An `AGENTS.md` update was written while the working copy was on an unrelated feature branch (`feat/terraform/fade-homelabs-network-setup`) and had to be redone on a branch created from `main`.

## Key Decisions & Why

1. **Verify the current branch before doing anything**
   - Agents share the owner's working copy, so work lands on whatever branch is checked out. On the wrong branch, changes get mixed into an unrelated PR or lost when the owner switches branches.
   - **Decision**: Before any file change, Planner runs `git branch --show-current` and `git status`. If the branch is not `main` or the feature branch for this request, or if there are unrelated uncommitted changes, Planner **stops and reminds the owner to switch branches** before going further.

2. **Start every request from a fresh branch off `main`**
   - **Decision**: Once on an up-to-date `main`, Planner creates the feature branch using the naming convention `feat/<scope>/<short-name>` (for example, `feat/ai-platform/agents-team-routing`) before writing requirement docs or handing off to workers.

## Checklist for Future Tasks

- Check the current branch and `git status` first. If it's the wrong branch, remind the owner and wait.
- `main` is up to date (`git pull --ff-only`) before branching.
- Feature branch created with `feat/<scope>/<short-name>` before any edit.
- Workers and Reviewer confirm they are on the same feature branch before implementing or reviewing.

# Lessons Learned: AI S3 Bucket on `faderosyad-aws` (2026-12)

- **Project**: `faderosyad-aws` (`ap-southeast-3`, workspaces `dev`, `stg`, `prd`)
- **Branch**: `feat/ai-platform/faderosyad-aws-ai-bucket`
- **Scope**: Added private bucket `faderosyad-ai-bucket-[env]` to `Terraform/s3/` with the pinned public module `terraform-aws-modules/s3-bucket/aws` (`5.18.0`), alongside the existing hand-written `faderosyad-bucket-openbot-[env]` resources.

## Key Decisions & Why

1. **New resources use pinned modules; legacy stacked resources stay as-is**
   - `Terraform/s3/` already had `faderosyad-bucket-openbot-[env]` built from stacked `aws_s3_bucket_*` resources.
   - Refactoring it into a module would need `moved` blocks or state moves on a live bucket for no functional gain.
   - **Decision**: Leave existing resources untouched and add only the new bucket via `module "ai_bucket"` in the same root. Modules and plain resources can live together in one root; migrate legacy resources only in a dedicated, owner-approved change.

2. **Reuse the existing workspace guard instead of adding a second one**
   - The root already validates the workspace in `aws_s3_bucket.main`'s `lifecycle.precondition`.
   - **Decision**: Add `contains(keys(var.ai_bucket_name), local.environment)` to that existing condition and set `depends_on = [aws_s3_bucket.main]` on the module, so `default` or unknown workspaces fail before the module is planned.

3. **Owner override: `force_destroy = true` in all workspaces**
   - The `faderosyad-aws` S3 baseline is `force_destroy = false`.
   - **Decision**: The owner explicitly asked for `force_destroy = true` in `dev`, `stg`, and `prd` for this bucket. Document such overrides as owner decisions in the plan, project `README.md`, and `Terraform/README.md` so Reviewer does not flag them as findings.

4. **"No retention / no deletion policy" maps to explicit empty module inputs**
   - **Decision**: Use `object_lock_enabled = false`, `versioning = {}`, and `lifecycle_rule = []`. In `s3-bucket` `5.18.0`, empty `versioning` and `lifecycle_rule` values create no versioning or lifecycle configuration.

5. **Private baseline in module form (`s3-bucket` `5.18.0`)**
   - All four public access block inputs `true`, `control_object_ownership = true` + `object_ownership = "BucketOwnerEnforced"`, `server_side_encryption_configuration` with `sse_algorithm = "AES256"`, and `attach_deny_insecure_transport_policy = true` (replaces a hand-written TLS policy document).
   - Outputs used: `s3_bucket_id`, `s3_bucket_arn`, `s3_bucket_bucket_regional_domain_name`.
   - Adding the module needed no new provider, so `hashicorp/aws = "6.75.0"` and the existing `.terraform.lock.hcl` stayed unchanged.

## Checklist for Future Bucket Tasks

- Confirm per-workspace naming (`<name>-dev/-stg/-prd`) because S3 names are globally unique.
- Ask the owner about versioning, retention, lifecycle, and `force_destroy` before planning; record any deviation from the baseline as an owner override.
- For a new bucket in an existing root, add a module and extend the existing workspace guard; do not refactor legacy resources in the same change.

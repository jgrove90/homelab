# Remote state on the TrueNAS RustFS (S3-compatible) instance.
# Credentials come from AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY (terraform/env.sh, git-ignored).
# The bucket has versioning enabled, so a bad state write can be rolled back.
# The state holds the machine secrets and kubeconfig: keep the bucket private.
terraform {
  backend "s3" {
    bucket         = "terraform-state"
    key            = "homelab/terraform.tfstate"
    region         = "us-east-1" # required by the backend, ignored by RustFS
    endpoints      = { s3 = "https://nas.alarlab.dev:30292" }
    use_path_style = true
    use_lockfile   = true # S3 conditional writes; verified working on RustFS (412 on 2nd write)

    # Not AWS: skip the AWS-only checks
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
  }
}

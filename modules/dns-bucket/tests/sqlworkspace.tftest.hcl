mock_provider "google" { alias = "target" }
mock_provider "google" { alias = "source" }

variables {
  pm_name              = "pm-test"
  pm_namespace         = "tenant"
  parent_zone_name     = "example.test."
  custom_dns_zone_id   = "existing-zone"
  custom_dns_zone_name = "example.test."
  bucket_location      = "us-west1"
}

run "default_off" {
  command = plan
  assert {
    condition     = length(google_storage_bucket.sqlworkspace) == 0 && output.sqlworkspace_bucket == ""
    error_message = "Existing callers must not provision a SQLWorkspace bucket."
  }
}

run "private_regional_bucket" {
  command = apply
  variables {
    sqlworkspace_project_id = "service-project"
    enable_sqlworkspace     = true
    additional_tags         = { Team = "Compute" }
  }
  assert {
    condition = (
      output.sqlworkspace_bucket == "rw-pm-test-${substr(sha256(jsonencode(["service-project", "us-west1", "tenant", "pm-test"])), 0, 16)}" &&
      google_storage_bucket.sqlworkspace[0].project == "service-project" &&
      google_storage_bucket.sqlworkspace[0].location == "us-west1" &&
      google_storage_bucket.sqlworkspace[0].uniform_bucket_level_access &&
      google_storage_bucket.sqlworkspace[0].public_access_prevention == "enforced" &&
      !google_storage_bucket.sqlworkspace[0].force_destroy &&
      google_storage_bucket.sqlworkspace[0].labels["team"] == "compute" &&
      length(google_storage_bucket.sqlworkspace[0].encryption) == 0
    )
    error_message = "Expected a private regional bucket with a stable, project-specific name."
  }
}

run "customer_managed_key" {
  command = plan
  variables {
    sqlworkspace_project_id      = "service-project"
    enable_sqlworkspace          = true
    bucket_encryption_kms_key_id = "projects/service-project/locations/us-west1/keyRings/test/cryptoKeys/bucket"
  }
  assert {
    condition     = one(google_storage_bucket.sqlworkspace[0].encryption).default_kms_key_name == var.bucket_encryption_kms_key_id
    error_message = "Honor the configured customer-managed encryption key."
  }
}

run "reject_missing_service_project" {
  command = plan
  variables {
    enable_sqlworkspace = true
  }
  expect_failures = [google_storage_bucket.sqlworkspace[0]]
}

mock_provider "google" {
  mock_resource "google_compute_address" {
    defaults = { address = "10.0.0.12" }
  }
  mock_resource "google_sql_database_instance" {
    defaults = { psc_service_attachment_link = "projects/sql-producer/regions/us-west1/serviceAttachments/db" }
  }
}
mock_provider "random" {}

variables {
  pm_name    = "pm-test"
  project    = "service-project"
  region     = "us-west1"
  network    = "projects/host-project/global/networks/shared"
  subnetwork = "projects/host-project/regions/us-west1/subnetworks/nodes"
  labels     = {}
}

run "private_postgres_and_operator_credentials" {
  command = apply

  assert {
    condition = (
      startswith(google_sql_database_instance.meta.name, "sqlworkspace-") &&
      google_sql_database_instance.meta.database_version == "POSTGRES_16" &&
      !google_sql_database_instance.meta.settings[0].ip_configuration[0].ipv4_enabled &&
      google_sql_database_instance.meta.settings[0].ip_configuration[0].ssl_mode == "ENCRYPTED_ONLY" &&
      one(google_sql_database_instance.meta.settings[0].ip_configuration[0].psc_config).psc_enabled &&
      toset(one(google_sql_database_instance.meta.settings[0].ip_configuration[0].psc_config).allowed_consumer_projects) == toset([var.project])
    )
    error_message = "Cloud SQL must accept encrypted connections through PSC from the service project."
  }

  assert {
    condition = (
      google_compute_address.endpoint.project == var.project &&
      google_compute_address.endpoint.address_type == "INTERNAL" &&
      google_compute_address.endpoint.subnetwork == var.subnetwork &&
      google_compute_forwarding_rule.endpoint.network == var.network &&
      google_compute_forwarding_rule.endpoint.target == google_sql_database_instance.meta.psc_service_attachment_link &&
      google_compute_forwarding_rule.endpoint.ip_address == google_compute_address.endpoint.id
    )
    error_message = "The service-project endpoint must connect the GKE subnet to this instance."
  }

  assert {
    condition = (
      output.instance_name == google_sql_database_instance.meta.name &&
      output.connection.host == google_compute_address.endpoint.address &&
      output.connection.port == "5432" &&
      output.connection.database == "postgres" &&
      output.connection.username == "postgres" &&
      output.connection.password == google_sql_database_instance.meta.root_password &&
      google_sql_database_instance.meta.settings[0].backup_configuration[0].point_in_time_recovery_enabled
    )
    error_message = "Consumers must receive valid private credentials for the provisioned instance."
  }
}

# Copyright 2023 StreamNative, Inc.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

resource "random_id" "suffix" {
  byte_length = 6
}

locals {
  name = "sqlworkspace-${substr(var.pm_name, 0, 37)}-${random_id.suffix.hex}"
}

resource "google_sql_database_instance" "meta" {
  name                = local.name
  project             = var.project
  region              = var.region
  database_version    = "POSTGRES_16"
  root_password       = random_password.provisioner.result
  deletion_protection = false

  settings {
    edition     = "ENTERPRISE"
    tier        = "db-custom-1-3840"
    user_labels = var.labels

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
    }

    ip_configuration {
      ipv4_enabled = false
      ssl_mode     = "ENCRYPTED_ONLY"

      psc_config {
        psc_enabled               = true
        allowed_consumer_projects = [var.project]
      }
    }
  }
}

resource "google_compute_address" "endpoint" {
  name         = local.name
  project      = var.project
  region       = var.region
  address_type = "INTERNAL"
  subnetwork   = var.subnetwork
  labels       = var.labels
}

resource "google_compute_forwarding_rule" "endpoint" {
  name                  = local.name
  project               = var.project
  region                = var.region
  network               = var.network
  ip_address            = google_compute_address.endpoint.id
  load_balancing_scheme = ""
  target                = google_sql_database_instance.meta.psc_service_attachment_link
}

resource "random_password" "provisioner" {
  length  = 32
  special = false
}

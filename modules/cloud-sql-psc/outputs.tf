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

output "instance_name" {
  description = "Unique instance name. Changes when the database is replaced with a new name."
  value       = google_sql_database_instance.meta.name
}

output "connection" {
  description = "Private PostgreSQL connection details for the provisioner."
  sensitive   = true
  value = {
    host     = google_compute_address.endpoint.address
    port     = "5432"
    username = "postgres"
    password = random_password.provisioner.result
    database = "postgres"
  }
  depends_on = [google_compute_forwarding_rule.endpoint]
}

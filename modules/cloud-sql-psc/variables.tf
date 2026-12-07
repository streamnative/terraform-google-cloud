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

variable "pm_name" {
  description = "PoolMember name used in the instance and PSC endpoint names."
  type        = string
}

variable "project" {
  description = "GCP service project that owns the database and consumer endpoint."
  type        = string
}

variable "region" {
  description = "GCP region shared by the instance and endpoint."
  type        = string
}

variable "network" {
  description = "Consumer VPC resource path, including the network host project."
  type        = string
}

variable "subnetwork" {
  description = "Regional GKE node subnet resource path, including the network host project."
  type        = string
}

variable "labels" {
  description = "GCP labels for the Cloud SQL instance and the reserved endpoint address."
  type        = map(string)
}

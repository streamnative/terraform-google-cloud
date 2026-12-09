# Cloud SQL PostgreSQL over Private Service Connect

Creates a PostgreSQL 16 instance and a regional PSC endpoint on the caller’s GKE node subnet. Supply the service project, region, PoolMember name, labels, and full network and subnetwork paths. For Shared VPC, use the host project in the network paths. Enable the Cloud SQL Admin API in the service project before provisioning.

The sensitive `connection` output contains the private host, port, username, password and database. Clients must use TLS. The caller stores these values in its own secret and initializes PostgreSQL roles. `instance_name` identifies the database for initialization after replacement.

Automated backups and point-in-time recovery are enabled. Terraform can destroy the instance. Export data needed after teardown before destroying the module.

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
  backend "gcs" {
    bucket = "my-project-75420-tfstate" # must match $BUCKET
    prefix = "cloudsql/dev"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_sql_database_instance" "db" {
  name                = "sqlserver-dev-01"
  region              = var.region
  database_version    = "SQLSERVER_2022_EXPRESS"
  root_password       = var.db_root_password
  deletion_protection = true # set true for production

  settings {
    edition           = "ENTERPRISE" # Cloud SQL edition, not the SQL Server edition
    tier              = "db-custom-1-3840"
    availability_type = "ZONAL"
    disk_size         = 20
    deletion_protection_enabled = true    # GCP level
    backup_configuration {
      enabled    = true
      start_time = "20:00" # UTC
    }

    ip_configuration {
      ipv4_enabled = true # no authorized networks, so connect via Auth Proxy
    }
  }
}

resource "google_sql_database" "appdb" {
  name     = "appdb"
  instance = google_sql_database_instance.db.name
}

output "connection_name" {
  value = google_sql_database_instance.db.connection_name
}

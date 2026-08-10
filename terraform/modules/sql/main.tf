resource "google_sql_database_instance" "db" {
  name             = "${var.name}-db"
  database_version = "POSTGRES_15"
  region           = var.region
  settings {
    tier = "db-f1-micro"
  }
  deletion_protection = false
}

resource "google_sql_database" "database" {
  name     = "votes"
  instance = google_sql_database_instance.db.name
}

resource "google_sql_user" "users" {
  name     = "vote"
  instance = google_sql_database_instance.db.name
  password = var.db_password
}

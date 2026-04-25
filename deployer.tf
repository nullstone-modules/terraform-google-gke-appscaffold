locals {
  max_deployer_name_len = 30 - length("deployer--${var.resource_suffix}")
  deployer_name         = "deployer-${substr(var.block_ref, 0, local.max_deployer_name_len)}-${var.resource_suffix}"
}

resource "google_service_account" "deployer" {
  account_id   = local.deployer_name
  display_name = "Deployer for ${var.app_name}"
}

resource "google_project_iam_member" "deployer_developer_access" {
  project = var.project_id
  role    = "roles/container.developer"
  member  = "serviceAccount:${google_service_account.deployer.email}"
}

resource "google_service_account_iam_binding" "deployer_impersonators" {
  service_account_id = google_service_account.deployer.id
  role               = "roles/iam.serviceAccountTokenCreator"
  members            = [for email in var.op_impersonater_emails : "serviceAccount:${email}"]
}

resource "google_artifact_registry_repository_iam_member" "deployer_pull_image" {
  count = local.create_repository ? 1 : 0

  project    = google_artifact_registry_repository.this[0].project
  location   = google_artifact_registry_repository.this[0].location
  repository = google_artifact_registry_repository.this[0].repository_id
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.deployer.email}"
}

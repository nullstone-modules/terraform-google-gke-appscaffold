locals {
  max_app_name_len = 30 - length("-${var.resource_suffix}")
  app_name_id      = "${substr(var.block_ref, 0, local.max_app_name_len)}-${var.resource_suffix}"
}

resource "google_service_account" "app" {
  account_id   = local.app_name_id
  display_name = "Service Account for Nullstone App ${var.app_name}"
}

# Allows the app SA to mint OAuth tokens for itself — needed, for example, to
# generate signed URLs for GCS bucket objects from within the workload.
resource "google_service_account_iam_member" "app_generate_token_self" {
  service_account_id = google_service_account.app.id
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:${google_service_account.app.email}"
}

resource "google_artifact_registry_repository_iam_member" "app_pull_image" {
  count = local.create_repository ? 1 : 0

  project    = google_artifact_registry_repository.this[0].project
  location   = google_artifact_registry_repository.this[0].location
  repository = google_artifact_registry_repository.this[0].repository_id
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.app.email}"
}

# Workload identity: allow the k8s ServiceAccount (<namespace>/<ksa>) to
# impersonate this GCP SA. The caller owns the KSA resource.
locals {
  k8s_sa_principal = "serviceAccount:${var.project_id}.svc.id.goog[${var.kubernetes_namespace}/${var.kubernetes_service_account_name}]"
}

resource "google_service_account_iam_member" "app_workload_identity" {
  service_account_id = google_service_account.app.id
  role               = "roles/iam.workloadIdentityUser"
  member             = local.k8s_sa_principal
}

# Allows the k8s SA to mint OAuth tokens for this GCP SA — used for signed URLs
# and similar token-issuing flows from within the workload.
resource "google_service_account_iam_member" "app_generate_token_k8s" {
  service_account_id = google_service_account.app.id
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.k8s_sa_principal
}

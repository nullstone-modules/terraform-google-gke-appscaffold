locals {
  resource_name     = "${var.block_ref}-${var.resource_suffix}"
  create_repository = var.image_url == ""
}

resource "google_artifact_registry_repository" "this" {
  count = local.create_repository ? 1 : 0

  location      = var.region
  repository_id = local.resource_name
  format        = "DOCKER"
  docker_config {
    immutable_tags = true
  }
  labels = var.repo_labels
}

locals {
  repository_url = local.create_repository ? "${google_artifact_registry_repository.this[0].location}-docker.pkg.dev/${google_artifact_registry_repository.this[0].project}/${google_artifact_registry_repository.this[0].name}/${var.app_name}" : var.image_url
}

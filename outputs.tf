output "repository_id" {
  value       = local.create_repository ? google_artifact_registry_repository.this[0].repository_id : ""
  description = "The repository ID of the artifact registry repository. Empty string when var.image_url is set (scaffold does not manage a repo)."
}

output "repository_name" {
  value       = local.create_repository ? google_artifact_registry_repository.this[0].name : ""
  description = "The fully-qualified resource name of the artifact registry repository. Empty string when var.image_url is set."
}

output "repository_url" {
  value       = local.repository_url
  description = "The image URL (without tag). When var.image_url is blank, this is the managed AR repo URL; otherwise it mirrors var.image_url."
}

output "app_service_account" {
  value = {
    id    = google_service_account.app.id
    name  = google_service_account.app.name
    email = google_service_account.app.email
  }
  description = "The app runtime service account. The k8s ServiceAccount in <namespace>/<ksa> impersonates this SA via workload identity; capability-layer bindings (e.g. secretmanager.secretAccessor) should target its email."
}

output "image_pusher" {
  value = {
    project_id  = var.project_id
    email       = google_service_account.image_pusher.email
    id          = google_service_account.image_pusher.id
    impersonate = true
  }
  description = "Service account with artifactregistry.writer/reader on the repo. Impersonatable by the Nullstone agent."
}

output "deployer" {
  value = {
    project_id  = var.project_id
    email       = google_service_account.deployer.email
    id          = google_service_account.deployer.id
    impersonate = true
  }
  description = "Service account with container.developer and (when a repo is managed) artifactregistry.reader. Impersonatable by the Nullstone agent."
}

output "log_reader" {
  value = {
    project_id  = var.project_id
    email       = google_service_account.log_reader.email
    id          = google_service_account.log_reader.id
    impersonate = true
  }
  description = "Service account with logging.viewer. Impersonatable by the Nullstone agent."
}

output "metrics_reader" {
  value = {
    project_id  = var.project_id
    email       = google_service_account.deployer.email
    impersonate = true
  }
  description = "Service account with monitoring.viewer. Aliased to the deployer SA; callers provide their own PromQL metric mappings."
}

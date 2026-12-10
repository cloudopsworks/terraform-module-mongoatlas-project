##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

# Tests run against a mocked provider: no Atlas credentials are needed, so they run in CI.

mock_provider "mongodbatlas" {
  mock_resource "mongodbatlas_project" {
    defaults = {
      id = "000000000000000000000001"
    }
  }

  mock_data "mongodbatlas_roles_org_id" {
    defaults = {
      org_id = "000000000000000000000000"
    }
  }

  # The alert data source marks notification secrets (api_token, webhook_secret,
  # webhook_url, ...) as sensitive, so all_alert_configurations must be declared
  # sensitive. An empty result keeps the mock independent of the provider's
  # notification schema, which grows between provider releases; without
  # sensitive = true the output is not sensitive and the assertion below fails.
  mock_data "mongodbatlas_alert_configurations" {
    defaults = {
      results = []
    }
  }
}

variables {
  name            = "test"
  organization_id = "000000000000000000000000"
  org = {
    organization_name = "example"
    organization_unit = "devops"
    environment_type  = "testing"
    environment_name  = "test"
  }
}

run "alert_configurations_output_is_sensitive" {
  # Mocked apply: the alert data source depends on the project ID, so OpenTofu
  # defers it to apply. Every provider call is mocked; no credentials needed.
  command = apply

  assert {
    condition     = length(output.all_alert_configurations) == 0
    error_message = "all_alert_configurations should expose the (empty) alert configurations read from the project."
  }

  assert {
    condition     = issensitive(output.all_alert_configurations)
    error_message = "all_alert_configurations carries notification secrets and must be marked sensitive."
  }
}

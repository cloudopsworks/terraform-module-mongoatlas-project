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

  # The data source marks notification secrets (api_token, webhook_secret, ...)
  # as sensitive, so any output that exposes the results must be sensitive too.
  mock_data "mongodbatlas_alert_configurations" {
    defaults = {
      results = [
        {
          alert_configuration_id  = "000000000000000000000002"
          project_id              = "000000000000000000000001"
          id                      = "000000000000000000000002"
          created                 = "2026-01-01T00:00:00Z"
          updated                 = "2026-01-01T00:00:00Z"
          event_type              = "OUTSIDE_METRIC_THRESHOLD"
          enabled                 = true
          severity_override       = null
          matcher                 = []
          metric_threshold_config = []
          threshold_config        = []
          output                  = []
          notification = [
            {
              type_name                   = "WEBHOOK"
              webhook_url                 = "https://hooks.example.com/atlas"
              webhook_secret              = "not-a-real-secret"
              api_token                   = null
              channel_name                = null
              datadog_api_key             = null
              datadog_region              = null
              delay_min                   = 0
              email_address               = null
              email_enabled               = null
              integration_id              = null
              interval_min                = 60
              microsoft_teams_webhook_url = null
              mobile_number               = null
              notifier_id                 = null
              ops_genie_api_key           = null
              ops_genie_region            = null
              roles                       = null
              service_key                 = null
              sms_enabled                 = null
              team_id                     = null
              team_name                   = null
              username                    = null
              victor_ops_api_key          = null
              victor_ops_routing_key      = null
            }
          ]
        }
      ]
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
    condition     = length(output.all_alert_configurations) == 1
    error_message = "all_alert_configurations should expose the alert configurations read from the project."
  }

  assert {
    condition     = issensitive(output.all_alert_configurations)
    error_message = "all_alert_configurations carries notification secrets and must be marked sensitive."
  }
}

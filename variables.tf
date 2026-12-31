variable "mssql_job_agents" {
  description = <<EOT
Map of mssql_job_agents, attributes below
Required:
    - database_id
    - location
    - name
Optional:
    - sku
    - tags
    - identity (block):
        - identity_ids (required)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    database_id = string
    location    = string
    name        = string
    sku         = optional(string)
    tags        = optional(map(string))
    identity = optional(object({
      identity_ids = set(string)
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        can(regex("^[^?<>*%&:\\/?]{0,127}[^?<>*%&:\\/?. ]$", v.name))
      )
    ])
    error_message = "must not contain any of ?<>*%&:\\/?, must not end with a space or a period and can't have more than 128 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        can(regex("^(/[^/]+/[^/]+)+$", v.database_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        v.identity == null || (contains(["UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        v.identity == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        v.sku == null || (contains(["JA100", "JA200", "JA400", "JA800"], v.sku))
      )
    ])
    error_message = "must be one of: \"JA100\", \"JA200\", \"JA400\", \"JA800\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_agents : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


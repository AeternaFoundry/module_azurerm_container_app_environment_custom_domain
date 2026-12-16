variable "container_app_environment_custom_domains" {
  description = <<EOT
Map of container_app_environment_custom_domains, attributes below
Required:
    - certificate_blob_base64
    - certificate_password (or both of the two fields below)
    - certificate_password_key_vault_id (with certificate_password_key_vault_secret_name, reads certificate_password from Key Vault instead)
    - certificate_password_key_vault_secret_name (with certificate_password_key_vault_id, reads certificate_password from Key Vault instead)
    - container_app_environment_id
    - dns_suffix
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    certificate_blob_base64                    = string
    certificate_password                       = optional(string)
    certificate_password_key_vault_id          = optional(string)
    certificate_password_key_vault_secret_name = optional(string)
    container_app_environment_id               = string
    dns_suffix                                 = string
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_custom_domains : (
        v.certificate_password != null || (v.certificate_password_key_vault_id != null && v.certificate_password_key_vault_secret_name != null)
      )
    ])
    error_message = "must set certificate_password, or both certificate_password_key_vault_id and certificate_password_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_custom_domains : (
        (v.certificate_password_key_vault_id == null) == (v.certificate_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both certificate_password_key_vault_id and certificate_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_custom_domains : (
        can(regex("^(/[^/]+/[^/]+)+$", v.container_app_environment_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_custom_domains : (
        can(base64decode(v.certificate_blob_base64))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_custom_domains : (
        length(v.dns_suffix) > 0
      )
    ])
    error_message = "must not be empty"
  }
}


variable "resource_monitors" {
  description = <<EOF
  Map of Resource Monitors to create.
  - credit_quota: The number of credits allocated monthly.
  - notify_triggers: List of percentages at which to send alerts (e.g. [75, 90]).
  - suspend_trigger: Percentage at which to suspend the warehouse.
  - suspend_immediate_trigger: Percentage at which to suspend immediately (kills running queries).
  EOF
  type = map(object({
    credit_quota              = number
    notify_triggers           = optional(list(number), [75, 90])
    suspend_trigger           = optional(number, 100)
    suspend_immediate_trigger = optional(number, 110)
  }))
  default = {}
}

variable "warehouses" {
  description = <<EOF
  Map of Snowflake Warehouses to create. 
  Key is the warehouse name.
  
  Parameters:
  * `size`: Warehouse size (X-Small, Small, Medium, Large, X-Large, etc.)
  * `auto_suspend`: Minutes of inactivity before warehouse suspends automatically (default 10).
  * `auto_resume`: Boolean, whether it automatically starts when a query is submitted (default true).
  * `min_cluster_count`: Minimum clusters for Enterprise edition multi-cluster warehouses.
  * `max_cluster_count`: Maximum clusters for auto-scaling.
  * `scaling_policy`: STANDARD or ECONOMY.
  * `resource_monitor`: Name of the resource monitor to attach.
  * `comment`: Description of the warehouse.
  EOF
  type = map(object({
    size              = string
    auto_suspend      = optional(number, 10)
    auto_resume       = optional(bool, true)
    min_cluster_count = optional(number, 1)
    max_cluster_count = optional(number, 1)
    scaling_policy    = optional(string, "STANDARD")
    resource_monitor  = optional(string, null)
    comment           = optional(string, "Managed by Terraform")
  }))
}

variable "environment" {
  description = "Environment prefix (e.g., dev, prod) to be appended to resources."
  type        = string
}

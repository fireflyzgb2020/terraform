output "warehouse_names" {
  description = "List of created warehouse names"
  value       = [for wh in snowflake_warehouse.warehouses : wh.name]
}

output "warehouse_objects" {
  description = "Full map of warehouse resources for advanced dependency injection"
  value       = snowflake_warehouse.warehouses
}

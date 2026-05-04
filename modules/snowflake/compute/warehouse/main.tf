locals {
  # 规范化命名：将环境前缀添加到 Resource Monitor 名称中
  rm_map = { 
    for name, config in var.resource_monitors : 
    "${upper(var.environment)}_${upper(name)}_RM" => config 
  }
  
  # 规范化命名：将环境前缀添加到 Warehouse 名称中
  wh_map = { 
    for name, config in var.warehouses : 
    "${upper(var.environment)}_${upper(name)}_WH" => merge(config, {
      # 如果传入了 rm，则拼装上环境前缀去匹配
      mapped_rm = config.resource_monitor != null ? "${upper(var.environment)}_${upper(config.resource_monitor)}_RM" : null
    })
  }
}

# ==========================================
# 1. 创建资源监视器 (Resource Monitors)
# ==========================================
resource "snowflake_resource_monitor" "monitors" {
  for_each = local.rm_map

  name         = each.key
  credit_quota = each.value.credit_quota
  frequency    = "MONTHLY"

  # 配置告警触发器
  notify_triggers           = each.value.notify_triggers
  suspend_trigger           = each.value.suspend_trigger
  suspend_immediate_trigger = each.value.suspend_immediate_trigger
}

# ==========================================
# 2. 创建计算仓库 (Warehouses)
# ==========================================
resource "snowflake_warehouse" "warehouses" {
  for_each = local.wh_map

  # 显式依赖：必须先有 Monitor 才能绑定到 Warehouse
  depends_on = [snowflake_resource_monitor.monitors]

  name           = each.key
  warehouse_size = each.value.size
  
  # 成本控制核心参数
  auto_suspend = each.value.auto_suspend * 60 # 转换为秒，Snowflake API要求是秒，但我们让用户输入分钟更人性化
  auto_resume  = each.value.auto_resume
  
  # 并发控制参数 (针对 Enterprise 版本的多集群特性)
  min_cluster_count = each.value.min_cluster_count
  max_cluster_count = each.value.max_cluster_count
  scaling_policy    = each.value.scaling_policy

  # 绑定资源监视器 (使用 lookup 容错或直接引用)
  resource_monitor = each.value.mapped_rm

  comment = each.value.comment
}

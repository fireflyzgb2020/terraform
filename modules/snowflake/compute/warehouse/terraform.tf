terraform {
  required_version = ">= 1.3.0"
  required_providers {
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = ">= 0.85.0" # 请根据实时情况使用最新版本，0.85+有较大重构
    }
  }
}

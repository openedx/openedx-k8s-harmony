variable "environment" {
  type        = string
  description = "The AWS project environment. (for example: production, staging, development, etc.)"
}

variable "database_cluster_name" {
  type        = string
  description = "The name of the database cluster"
}

variable "database_engine" {
  type        = string
  description = "Database engine name"
  default     = "mysql"
}

variable "database_engine_version" {
  type        = string
  description = "Database engine version"
  default     = "8.4"
}

variable "database_cluster_instance_size" {
  type        = string
  description = "Database instance size"
  default     = "db.t3.micro"
}

variable "database_min_storage" {
  type        = number
  description = "The minimum storage assigned to the database instance"
  default     = 15
}

variable "database_max_storage" {
  type        = number
  description = "The maximum storage assigned to the database instance"
  default     = 30
}

variable "database_storage_type" {
  type        = string
  description = "The storage type for the database instance (for example: gp2, gp3, io1, io2)"
  default     = null
}

variable "database_iops" {
  type        = number
  description = "The amount of provisioned IOPS. Only valid for storage types io1, io2, and gp3"
  default     = null
}

variable "database_storage_throughput" {
  type        = number
  description = "The throughput in MiB/s for the database instance. Only valid for storage type gp3"
  default     = null
}

variable "database_availability_zone" {
  type        = string
  description = "The AZ for the RDS instance"
  default     = null
}

variable "database_backup_retention_period" {
  type        = number
  description = "The retention period for the database backups in days"
  default     = 35
}

variable "database_ca_cert_identifier" {
  type        = string
  description = "The CA certificate identifier if any"
  default     = null
}

variable "database_storage_alarm_threshold" {
  type        = number
  description = "The threshold for database storage usage that triggers the alarm in bytes"
  default     = 1000000000
}

variable "database_storage_alarm_period" {
  type        = number
  description = "Evaluation periods for the usage in seconds"
  default     = 300
}

variable "database_storage_alarm_evaluation_periods" {
  type        = number
  description = "The number of periods that need to violate the threshold before alarming"
  default     = 1
}

variable "database_storage_alarm_alarm_actions" {
  type        = list(string)
  description = "List of ARNs of actions to execute when the RDS storage alarm is triggered"
  default     = []
}

variable "is_database_storage_encrypted" {
  type        = bool
  description = "Whether the database storage is encrypted in rest"
  default     = true
}

variable "is_auto_minor_version_upgrade_enabled" {
  type        = bool
  description = "Whether automatic minor version upgrades are enabled"
  default     = false
}

variable "is_auto_major_version_upgrade_enabled" {
  type        = bool
  description = "Whether automatic major version upgrades are enabled"
  default     = false
}

variable "is_database_storage_alarm_enabled" {
  type        = bool
  description = "Whether database storage alarms are enabled"
  default     = true
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC to use for the RDS cluster"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for the RDS subnet group"
}

variable "additional_vpc_security_group_ids" {
  type        = list(string)
  description = "Additional VPC security group IDs to associate with the public read replica, in addition to the module-managed security group."
  default     = []
}

variable "is_public_read_replica_enabled" {
  type        = bool
  description = "Whether to create a publicly accessible read replica in the public subnets, intended for external analytics and reporting."
  default     = false
}

variable "read_replica_instance_class" {
  type        = string
  description = "Instance class for the public read replica. If null, the primary instance class is inherited."
  default     = null
}

variable "database_option_group_name" {
  type        = string
  description = "Name of the DB option group to associate with the instance and its read replica. If null, the engine's default option group is used."
  default     = null
}

variable "database_cloudwatch_logs_exports" {
  type        = list(string)
  description = "Log types to export to CloudWatch for the instance and its read replica (for MySQL: audit, error, general, slowquery)."
  default     = []
}

variable "database_cloudwatch_logs_retention_in_days" {
  type        = number
  description = "Retention in days for the CloudWatch log groups of the exported database logs. 0 means the logs never expire."
  default     = 0
}

variable "tags" {
  type        = map(string)
  description = "A map of tags to add to all resources"
  default     = {}
}

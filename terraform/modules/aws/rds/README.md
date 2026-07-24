## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.7 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.62 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.9 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.62 |
| <a name="provider_random"></a> [random](#provider\_random) | ~> 3.9 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_log_group.rds](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_cloudwatch_metric_alarm.rds_storage_alarm](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_db_instance.rds_instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance) | resource |
| [aws_db_instance.rds_read_replica](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance) | resource |
| [aws_db_subnet_group.rds_public_subnet_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [aws_db_subnet_group.rds_subnet_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [aws_kms_key.rds_encryption](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_security_group.rds_security_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [random_password.rds_root_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_string.rds_final_snapshot_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |
| [random_string.rds_root_username](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |
| [aws_subnets.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/subnets) | data source |
| [aws_vpc.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_vpc_security_group_ids"></a> [additional\_vpc\_security\_group\_ids](#input\_additional\_vpc\_security\_group\_ids) | Additional VPC security group IDs to associate with the public read replica, in addition to the module-managed security group. | `list(string)` | `[]` | no |
| <a name="input_database_availability_zone"></a> [database\_availability\_zone](#input\_database\_availability\_zone) | The AZ for the RDS instance | `string` | `null` | no |
| <a name="input_database_backup_retention_period"></a> [database\_backup\_retention\_period](#input\_database\_backup\_retention\_period) | The retention period for the database backups in days | `number` | `35` | no |
| <a name="input_database_ca_cert_identifier"></a> [database\_ca\_cert\_identifier](#input\_database\_ca\_cert\_identifier) | The CA certificate identifier if any | `string` | `null` | no |
| <a name="input_database_cloudwatch_logs_exports"></a> [database\_cloudwatch\_logs\_exports](#input\_database\_cloudwatch\_logs\_exports) | Log types to export to CloudWatch for the instance and its read replica (for MySQL: audit, error, general, slowquery). | `list(string)` | `[]` | no |
| <a name="input_database_cloudwatch_logs_retention_in_days"></a> [database\_cloudwatch\_logs\_retention\_in\_days](#input\_database\_cloudwatch\_logs\_retention\_in\_days) | Retention in days for the CloudWatch log groups of the exported database logs. 0 means the logs never expire. | `number` | `0` | no |
| <a name="input_database_cluster_instance_size"></a> [database\_cluster\_instance\_size](#input\_database\_cluster\_instance\_size) | Database instance size | `string` | `"db.t3.micro"` | no |
| <a name="input_database_cluster_name"></a> [database\_cluster\_name](#input\_database\_cluster\_name) | The name of the database cluster | `string` | n/a | yes |
| <a name="input_database_engine"></a> [database\_engine](#input\_database\_engine) | Database engine name | `string` | `"mysql"` | no |
| <a name="input_database_engine_version"></a> [database\_engine\_version](#input\_database\_engine\_version) | Database engine version | `string` | `"8.0"` | no |
| <a name="input_database_iops"></a> [database\_iops](#input\_database\_iops) | The amount of provisioned IOPS. Only valid for storage types io1, io2, and gp3 | `number` | `null` | no |
| <a name="input_database_max_storage"></a> [database\_max\_storage](#input\_database\_max\_storage) | The maximum storage assigned to the database instance | `number` | `30` | no |
| <a name="input_database_min_storage"></a> [database\_min\_storage](#input\_database\_min\_storage) | The minimum storage assigned to the database instance | `number` | `15` | no |
| <a name="input_database_option_group_name"></a> [database\_option\_group\_name](#input\_database\_option\_group\_name) | Name of the DB option group to associate with the instance and its read replica. If null, the engine's default option group is used. | `string` | `null` | no |
| <a name="input_database_storage_alarm_alarm_actions"></a> [database\_storage\_alarm\_alarm\_actions](#input\_database\_storage\_alarm\_alarm\_actions) | List of ARNs of actions to execute when the RDS storage alarm is triggered | `list(string)` | `[]` | no |
| <a name="input_database_storage_alarm_evaluation_periods"></a> [database\_storage\_alarm\_evaluation\_periods](#input\_database\_storage\_alarm\_evaluation\_periods) | The number of periods that need to violate the threshold before alarming | `number` | `1` | no |
| <a name="input_database_storage_alarm_period"></a> [database\_storage\_alarm\_period](#input\_database\_storage\_alarm\_period) | Evaluation periods for the usage in seconds | `number` | `300` | no |
| <a name="input_database_storage_alarm_threshold"></a> [database\_storage\_alarm\_threshold](#input\_database\_storage\_alarm\_threshold) | The threshold for database storage usage that triggers the alarm in bytes | `number` | `1000000000` | no |
| <a name="input_database_storage_throughput"></a> [database\_storage\_throughput](#input\_database\_storage\_throughput) | The throughput in MiB/s for the database instance. Only valid for storage type gp3 | `number` | `null` | no |
| <a name="input_database_storage_type"></a> [database\_storage\_type](#input\_database\_storage\_type) | The storage type for the database instance (for example: gp2, gp3, io1, io2) | `string` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | The AWS project environment. (for example: production, staging, development, etc.) | `string` | n/a | yes |
| <a name="input_is_auto_major_version_upgrade_enabled"></a> [is\_auto\_major\_version\_upgrade\_enabled](#input\_is\_auto\_major\_version\_upgrade\_enabled) | Whether automatic major version upgrades are enabled | `bool` | `false` | no |
| <a name="input_is_auto_minor_version_upgrade_enabled"></a> [is\_auto\_minor\_version\_upgrade\_enabled](#input\_is\_auto\_minor\_version\_upgrade\_enabled) | Whether automatic minor version upgrades are enabled | `bool` | `false` | no |
| <a name="input_is_database_storage_alarm_enabled"></a> [is\_database\_storage\_alarm\_enabled](#input\_is\_database\_storage\_alarm\_enabled) | Whether database storage alarms are enabled | `bool` | `true` | no |
| <a name="input_is_database_storage_encrypted"></a> [is\_database\_storage\_encrypted](#input\_is\_database\_storage\_encrypted) | Whether the database storage is encrypted in rest | `bool` | `true` | no |
| <a name="input_is_public_read_replica_enabled"></a> [is\_public\_read\_replica\_enabled](#input\_is\_public\_read\_replica\_enabled) | Whether to create a publicly accessible read replica in the public subnets, intended for external analytics and reporting. | `bool` | `false` | no |
| <a name="input_read_replica_instance_class"></a> [read\_replica\_instance\_class](#input\_read\_replica\_instance\_class) | Instance class for the public read replica. If null, the primary instance class is inherited. | `string` | `null` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Private subnet IDs for the RDS subnet group | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to add to all resources | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC to use for the RDS cluster | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_connection_endpoint"></a> [cluster\_connection\_endpoint](#output\_cluster\_connection\_endpoint) | The endpoint URL on which the database cluster is accessible |
| <a name="output_cluster_host"></a> [cluster\_host](#output\_cluster\_host) | The hostname of the database cluster |
| <a name="output_cluster_port"></a> [cluster\_port](#output\_cluster\_port) | The port on which the database cluster is waiting for client connections |
| <a name="output_database_cluster_arn"></a> [database\_cluster\_arn](#output\_database\_cluster\_arn) | The unique resource ID of the database cluster |
| <a name="output_database_cluster_id"></a> [database\_cluster\_id](#output\_database\_cluster\_id) | The unique resource ID of the database cluster |
| <a name="output_database_cluster_root_password"></a> [database\_cluster\_root\_password](#output\_database\_cluster\_root\_password) | Database root user password |
| <a name="output_database_cluster_root_user"></a> [database\_cluster\_root\_user](#output\_database\_cluster\_root\_user) | Database root user |
| <a name="output_read_replica_host"></a> [read\_replica\_host](#output\_read\_replica\_host) | The hostname of the public read replica, or null when the replica is not enabled. |

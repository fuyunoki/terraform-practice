locals {
  name_prefix = "${var.service_name}-${var.env}"
  create_db   = var.is_platform_resource
}

resource "aws_db_subnet_group" "main" {
  count = local.create_db ? 1 : 0

  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = var.subnet_ids
}

resource "aws_rds_cluster_parameter_group" "main" {
  count = local.create_db ? 1 : 0

  name   = "${local.name_prefix}-cluster-pg"
  family = "aurora-mysql8.0"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  # NOTE: スロークエリログは開発環境の調査用。本番では I/O 負荷になるため既定で無効。
  parameter {
    name  = "slow_query_log"
    value = var.enable_slow_query_log ? "1" : "0"
  }
}

# NOTE: 消すとデータが戻らないので、destroy が出る変更は apply 前に止める。
#       これに引っかかったら「本当に消してよいのか」を必ず人に確認すること。
resource "aws_rds_cluster" "main" {
  count = local.create_db ? 1 : 0

  cluster_identifier              = "${local.name_prefix}-cluster"
  engine                          = "aurora-mysql"
  engine_version                  = var.engine_version
  database_name                   = "appdb"
  master_username                 = "admin"
  manage_master_user_password     = true
  db_subnet_group_name            = aws_db_subnet_group.main[0].name
  vpc_security_group_ids          = [var.db_security_group_id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.main[0].name
  storage_encrypted               = true
  kms_key_id                      = var.kms_key_arn
  backup_retention_period         = var.backup_retention_period
  preferred_backup_window         = "17:00-18:00"
  deletion_protection             = var.enable_deletion_protection
  skip_final_snapshot             = !var.enable_deletion_protection

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_rds_cluster_instance" "writer" {
  count = local.create_db ? 1 : 0

  identifier          = "${local.name_prefix}-writer"
  cluster_identifier  = aws_rds_cluster.main[0].id
  instance_class      = var.instance_class
  engine              = aws_rds_cluster.main[0].engine
  engine_version      = aws_rds_cluster.main[0].engine_version
  publicly_accessible = false
}

resource "aws_rds_cluster_instance" "reader" {
  count = local.create_db ? var.reader_instance_count : 0

  identifier          = "${local.name_prefix}-reader-${count.index + 1}"
  cluster_identifier  = aws_rds_cluster.main[0].id
  instance_class      = var.instance_class
  engine              = aws_rds_cluster.main[0].engine
  engine_version      = aws_rds_cluster.main[0].engine_version
  publicly_accessible = false
}

resource "aws_ssm_parameter" "db_endpoint" {
  count = local.create_db ? 1 : 0

  name  = "${var.parameter_store_prefix}/RDS/ENDPOINT"
  type  = "String"
  value = aws_rds_cluster.main[0].endpoint
}

resource "aws_ssm_parameter" "db_password" {
  count = local.create_db ? 1 : 0

  name  = "${var.parameter_store_prefix}/RDS/PASSWORD"
  type  = "SecureString"
  value = "__dummy_value__"

  lifecycle {
    ignore_changes = [value]
  }
}

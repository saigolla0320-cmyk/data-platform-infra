resource "aws_redshiftserverless_namespace" "this" {
  namespace_name = "${var.project}-${var.environment}"

  # admin creds come from a secret, never hardcoded. see the .tfvars example.
  admin_username       = var.admin_username
  admin_user_password  = var.admin_password
  db_name              = var.database_name
  default_iam_role_arn = var.namespace_role_arn
  iam_roles            = [var.namespace_role_arn]

  tags = var.tags
}

resource "aws_redshiftserverless_workgroup" "this" {
  namespace_name = aws_redshiftserverless_namespace.this.namespace_name
  workgroup_name = "${var.project}-${var.environment}-wg"

  # serverless bills by RPU-hour. dev stays tiny, prod gets room to breathe.
  base_capacity = var.environment == "prod" ? 128 : 8

  # keep it private. access goes through the VPC, not the public internet.
  publicly_accessible = false

  tags = var.tags
}

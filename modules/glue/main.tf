resource "aws_glue_catalog_database" "this" {
  name = "${var.project}_${var.environment}"
}

resource "aws_glue_crawler" "raw" {
  name          = "${var.project}-${var.environment}-raw-crawler"
  role          = var.glue_role_arn
  database_name = aws_glue_catalog_database.this.name

  s3_target {
    path = "s3://${var.raw_bucket}/"
  }

  # run nightly. raw data lands through the day, we catalog it once overnight
  # rather than crawling on every drop which got expensive fast.
  schedule = "cron(0 2 * * ? *)"

  schema_change_policy {
    update_behavior = "UPDATE_IN_DATABASE"
    delete_behavior = "LOG"
  }
}

resource "aws_glue_job" "transform" {
  name     = "${var.project}-${var.environment}-transform"
  role_arn = var.glue_role_arn

  command {
    name            = "glueetl"
    script_location = "s3://${var.scripts_bucket}/glue/transform.py"
    python_version  = "3"
  }

  # G.1X is plenty for our volumes. bumping workers helped way more than
  # bumping worker type when we were tuning this.
  worker_type       = "G.1X"
  number_of_workers = var.environment == "prod" ? 10 : 2
  glue_version      = "4.0"

  default_arguments = {
    "--job-language"        = "python"
    "--enable-metrics"      = "true"
    "--enable-job-insights" = "true"
    "--TempDir"             = "s3://${var.scripts_bucket}/glue/tmp/"
  }

  # TODO: wire up job bookmarks once the transform is idempotent
}

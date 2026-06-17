<p align="center">
  <img src="assets/banner.svg" alt="data-platform-infra" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/terraform-1.5+-7b42bc?style=flat-square&logo=terraform&logoColor=white" alt="terraform">
  <img src="https://img.shields.io/badge/cloud-AWS-ff9900?style=flat-square&logo=amazonaws&logoColor=white" alt="aws">
  <img src="https://img.shields.io/badge/ci-GitHub%20Actions-2088ff?style=flat-square&logo=githubactions&logoColor=white" alt="ci">
  <img src="https://img.shields.io/badge/license-MIT-9aa3b2?style=flat-square" alt="license">
</p>

<h1 align="center">data-platform-infra</h1>

<p align="center"><i>The whole AWS data platform as code: S3 lake, Glue, Redshift, IAM, and a plan-on-PR / apply-on-merge pipeline.</i></p>

---

## The story

I'd seen one too many data platforms where the infrastructure was a pile of things
someone clicked together in the AWS console two years ago, and nobody could tell you
why a bucket had the policy it had or recreate the setup if it got nuked. The cloud
bill had mystery line items. Spinning up a second environment meant a week of clicking
and praying it matched prod.

This is the opposite of that. Every bucket, role, Glue job, and Redshift workgroup is
defined in Terraform, split into small modules, and wired together per environment. A
pull request shows you exactly what will change before it changes. Merging to main
applies it. Standing up a new environment is copying a folder and flipping one value.

It's built around AWS because that's where I did most of this kind of work, but the
module structure would map cleanly to GCP or Azure.

## What it provisions

| Module | Resources |
|--------|-----------|
| `data_lake` | Three S3 buckets (raw / processed / curated) with encryption, versioning on raw only, public access blocked, and a Glacier lifecycle rule on old raw data. |
| `glue` | Catalog database, a nightly crawler over the raw bucket, and a parameterized ETL job sized per environment. |
| `iam` | A least-privilege Glue role scoped to just the project buckets, not the blanket AWS-managed policy. |
| `warehouse` | Redshift Serverless namespace + workgroup, private, capacity tuned by environment. |

## How it's laid out

```
modules/          reusable building blocks, no environment specifics
  data_lake/
  glue/
  iam/
  warehouse/
environments/     one folder per environment, wires the modules together
  dev/
  prod/
.github/workflows/
  plan.yml        runs on every PR
  apply.yml       runs on merge to main, dev then prod
```

The split is the important part. Modules know nothing about dev vs prod. The
environment folders pass in the sizing (dev gets 2 Glue workers and 8 Redshift RPUs,
prod gets 10 and 128). Same code, different knobs.

## The pipeline

```
open a PR        ->   terraform fmt + validate + plan   (you see the diff)
merge to main    ->   apply to dev   ->   manual approval   ->   apply to prod
```

Plan runs on every pull request so a reviewer sees the actual resource changes, not
just the code diff. Apply only happens after merge, hits dev first, then waits on a
manual approval gate before touching prod.

## Running it

```bash
cp backend.hcl.example backend.hcl        # point at your state bucket
cp terraform.tfvars.example terraform.tfvars

make init ENV=dev
make plan ENV=dev
make apply ENV=dev
```

The Makefile just wraps the `terraform -backend-config` commands so I stop fat-fingering
them. `make fmt` and `make validate ENV=dev` are there too.

## Challenges and learnings

**State and secrets were the two things I had to get right before anything else.**
Remote state in S3 with DynamoDB locking, and the Redshift password coming from an env
var (`TF_VAR_redshift_admin_password`) sourced from a secret rather than living in a
`.tfvars` file. Get either of these wrong and you've either got teammates clobbering
each other's state or a database password sitting in git forever. Everything else was
downhill after these two.

**Least privilege took real effort and was worth it.** The easy path is attaching the
AWS-managed `AWSGlueServiceRole`, but it grants S3 access to everything in the account.
I scoped the role down to just the project buckets. More lines of policy, but it means
the Glue job literally cannot read a bucket it has no business reading.

**Keeping plan green on a repo with no AWS creds.** I wanted the CI to be useful even
on a fresh clone with no secrets. So `fmt`, `init -backend=false`, and `validate` always
run, and the actual `plan` step only fires if AWS credentials are present. Reviewers on
a credential-less fork still get syntax and validation feedback instead of a red X they
can't fix.

**Versioning everything was a mistake at first.** I had versioning on all three buckets,
then realized processed and curated get fully rebuilt from raw on every run, so
versioning them was just paying to store regenerable data. Now only raw is versioned.
Small thing, but it's the kind of default that quietly inflates a storage bill.

## Stack

Terraform, AWS (S3, Glue, Redshift Serverless, IAM), GitHub Actions, remote state in
S3 with DynamoDB locking. A Makefile for the day-to-day.

## License

MIT.

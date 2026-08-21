# AWS Infrastructure-as-Code Deployment

Deploys the [AI-Powered Wireframe-to-Code Generator](https://github.com/maviyaali/Wireframe-to-code)
onto a self-managed, multi-tier AWS environment — provisioned entirely with Terraform.

## Architecture

```
                        Internet
                           |
                    [Internet Gateway]
                           |
                 ┌─────────────────────┐
                 │   VPC (10.0.0.0/16) │
                 │                     │
   Public subnet │  [EC2: app server] │  <- Docker container, port 3000
   10.0.1.0/24   │        |            │
                 │   [NAT Gateway]     │
                 │        |            │
  Private subnet │  [RDS: Postgres]    │  <- only reachable from EC2 SG
  10.0.2.0/24 &  │                     │
  10.0.3.0/24    └─────────────────────┘
```

- **Public subnet**: one EC2 instance (Ubuntu 22.04, t2.micro) running the app in Docker.
- **Private subnet** (two AZs, required for an RDS subnet group): a Postgres RDS instance,
  reachable only from the EC2 security group — never exposed to the internet.
- **NAT Gateway**: lets the private subnet reach the internet for package updates without
  being publicly reachable itself.
- **Security groups**: EC2 allows 22 (from your IP only), 80, and 3000. RDS allows 5432
  from the EC2 security group only.

## Prerequisites

- AWS account (Free Tier is enough) + an IAM user with programmatic access (not root)
- [Terraform](https://terraform.io/downloads) >= 1.5
- AWS CLI, configured via `aws configure`
- An existing EC2 key pair in your target region (Console → EC2 → Key Pairs)

## Usage

```bash
git clone <this-repo>
cd aws-terraform-deploy

cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: your IP (curl ifconfig.me), key pair name, DB password

terraform init
terraform plan
terraform apply
```

Once applied, Terraform prints the EC2 public IP — visit `http://<ip>:3000`.

To tear everything down and avoid ongoing charges:

```bash
terraform destroy
```

## Cost note

This is free-tier friendly for compute (t2.micro) and storage (db.t3.micro, 20GB), but the
**NAT Gateway is not free** (~$0.045/hr + data processing). Don't leave this running for
more than a demo session — run `terraform destroy` when you're done.

## CI/CD

`.github/workflows/terraform.yml` runs `terraform fmt -check`, `validate`, and `plan` on
every push, using `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `TF_VAR_DB_PASSWORD`
stored as GitHub repository secrets (Settings → Secrets and variables → Actions).

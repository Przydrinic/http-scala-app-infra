# http-scala-app-infra

Terraform + GitHub Actions that deploy [`http-scala-app`](https://github.com/Przydrinic/http-scala-app)
(a Scala / http4s geolocation service) to **AWS ECS Fargate** behind an **Application Load Balancer**.

## Architecture

```
                 Internet
                    │
             ┌──────▼──────┐   :80 (or :443 + redirect when an ACM cert is set)
             │     ALB     │   /metrics is blocked with a 404 at the edge
             └──────┬──────┘
                    │ :8080, only from the ALB security group
   ┌────────────────▼─────────────────────────── ECS Fargate task ──┐
   │  app (http4s + OTel Java agent)  ──OTLP :4318──►  ADOT collector │
   │        ▲  /metrics scraped every 30s ───────────────┘   │       │
   └────────┼────────────────────────────────────────────────┼───────┘
            │                                                 ├──► AWS X-Ray (traces)
     api.country.is                                           └──► CloudWatch metrics (EMF)
                                      app logs ──► CloudWatch Logs (/ecs/<name>/app)
```

* **Network:** VPC with 2 public subnets across 2 AZs and **no NAT gateway**, to keep costs down. Tasks
  get a public IP for outbound traffic, but their security group only accepts traffic from the ALB.
* **Compute:** ECS Fargate (Fargate Spot in `dev`) with CPU target-tracking autoscaling, a deployment
  circuit breaker with automatic rollback, and ECS Exec enabled for debugging.
* **Images:** ECR with immutable tags (the git SHA), scan-on-push, and a lifecycle policy.
* **Observability:** this replaces the docker-compose Jaeger/Prometheus/Grafana stack with an AWS Distro
  for OpenTelemetry sidecar. Only a few metrics are turned into (billed) CloudWatch metrics:
  request count by status, active requests, latency sum/count, and JVM heap.
* **CI auth:** GitHub OIDC everywhere; no long-lived AWS keys.

## Repository layout

```
bootstrap/                 one-time, applied from a laptop (local state)
                           S3 state bucket, GitHub OIDC provider, CI roles for this repo
modules/
  network/                 VPC, public subnets, IGW
  ecr/                     image repository + lifecycle
  alb/                     ALB, target group, listeners, SG
  ecs-service/             cluster, task def (app + ADOT sidecar), service, autoscaling, IAM, logs
  github-deploy-role/      least-privilege OIDC role for the *app* repo's deploy job
envs/dev/                  the dev environment (remote state in S3, native locking)
  tests/                   `terraform test` with a mocked AWS provider (runs without credentials)
```

## How the two repos work together

| Repo | Owns | Pipeline |
|---|---|---|
| `http-scala-app-infra` | all AWS resources | PR → fmt/validate/test + `plan` posted as a PR comment. `main` → `apply` (GitHub environment `dev`) |
| `http-scala-app` | the code and the image | PR → `sbt test` + Docker build. `main` → push `:<sha>` to ECR → new task-definition revision → ECS rolling deploy → write the tag to SSM |

**Image tag handoff:** the app pipeline writes the deployed tag to the SSM parameter
`/<name>/image-tag`. Terraform builds the task definition from that parameter, so an infra apply never
rolls the app back to an older image. If an infra apply runs after an app deploy, it may register a new
task-definition revision with the *same* image. That triggers a harmless rolling restart.

## Setup (once)

Prerequisites: Terraform `1.17.2` (see `.terraform-version`) and AWS admin credentials on your machine.

1. **Bootstrap**
   ```sh
   cd bootstrap
   terraform init
   terraform apply          # -var github_org=... if different
   terraform output
   ```
2. **Configure this repo** in GitHub (Settings → Secrets and variables → Actions → *Variables*):
   `TF_STATE_BUCKET`, `AWS_PLAN_ROLE_ARN`, `AWS_APPLY_ROLE_ARN` (from the bootstrap outputs).
   Create an environment named **`dev`**. Adding yourself as a required reviewer gives you a manual approval gate.
3. **Create the environment.** Push to `main`, or run the *Terraform* workflow manually. From a laptop instead:
   ```sh
   cd envs/dev
   terraform init -backend-config="bucket=<state_bucket>"
   terraform apply
   ```
   The first apply starts the ECS service with the placeholder image tag `bootstrap`, which doesn't exist,
   so its tasks fail to start until the app is deployed in step 5. This is expected.
4. **Configure the app repo.** Create an environment named **`dev`** in `http-scala-app` and add the
   variables from `terraform output github_app_repo_variables`. Also add `APP_URL` (`terraform output app_url`),
   which enables the post-deploy smoke test.
5. **Deploy the app.** Push to `main` in `http-scala-app`, or re-run its *CI/CD* workflow.

```sh
curl "$(terraform -chdir=envs/dev output -raw app_url)/api/info/8.8.8.8"
# {"ip":"8.8.8.8","country":"US"}
```

## Day-to-day

* **Logs:** `aws logs tail /ecs/http-scala-app-dev/app --follow`
* **Traces:** CloudWatch → X-Ray traces / Trace Map, service `http-scala-app-dev`
* **Metrics:** CloudWatch → Metrics → namespace `http-scala-app-dev/app`
* **Shell into a task:**
  `aws ecs execute-command --cluster http-scala-app-dev --task <id> --container app --interactive --command sh`
* **HTTPS:** request an ACM certificate for your domain and set `certificate_arn` in `envs/dev`.
  Then point a DNS record at the ALB.
* **Run tests offline:** `cd envs/dev && terraform init -backend=false && terraform test`

## Cost (eu-central-1, rough)

| Item | ~USD / month |
|---|---|
| ALB (base + low LCU) | 18 |
| 1 × Fargate Spot task, 0.5 vCPU / 1 GB | 5 |
| Public IPv4 addresses (ALB ×2 + task) | 11 |
| CloudWatch logs/metrics, X-Ray, ECR, S3 | 1–3 |
| **Total** | **≈ 35** |

To stop paying, run the **Terraform destroy** workflow and type `destroy-dev`. It removes everything except the
bootstrap stack, which costs essentially nothing. To bring it back, run the *Terraform* workflow manually,
then re-run the app's *CI/CD* workflow. The ECR repository is recreated empty, so the image must be pushed again.

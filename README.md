# Local AWS Evaluator

A local development environment for exercising AWS-compatible workflows against
AWS Emulator, with a StackPort web UI and a small
Terraform example that provisions a Python Lambda function and its IAM role.

## What's included

- **AWS Emulator** — runs in a container and exposes its HTTPS API on port
  `9297`.
- **StackPort** — optional web interface on port `8080`, configured to connect
  to the emulator.
- **Terraform example** — configures the AWS provider to use the emulator for
  IAM, STS, and Lambda, then defines a Lambda execution role and function.
- **Python Lambda handler** — `apps/src/lambda_function.py` returns a greeting.

## Requirements

- [Podman](https://podman.io/) with `podman compose`
- `make`
- Terraform, if using the example in `terraform/`

## Start the local environment

The Compose file uses the image name `localhost/aws-emulator:latest`. Build it
from the `docker/` directory, then start the services:

```sh
podman build -t localhost/aws-emulator:latest -f docker/Dockerfile docker/
make -C docker up
```

The `make` targets run Podman Compose from `docker/`:

| Command | Description |
| --- | --- |
| `make -C docker up` | Start services in the background |
| `make -C docker down` | Stop and remove the Compose services |
| `make -C docker restart` | Restart services |
| `make -C docker ps` | Show service status |
| `make -C docker logs` | Follow service logs |
| `make -C docker pull` | Pull the Compose service images |

The emulator API is published at `https://127.0.0.1:9297`. StackPort is
published at <http://localhost:8080>. Compose stores emulator AWS configuration
in the named `aws_config` volume shared with StackPort.

> **TLS and credentials:** The emulator endpoint uses HTTPS. Configure your
> local AWS/Terraform client to trust the emulator's CA and use suitable local
> credentials according to the AWS Emulator setup instructions. Do not use
> production AWS credentials for local testing.

## Terraform example

The Terraform configuration is in `terraform/`. It points IAM, STS, and Lambda
requests at `https://127.0.0.1:9297` in `us-east-1`. From the repository root,
prepare the archive at the path expected by `terraform/main.tf`, then initialize
and inspect the configuration:

```sh
mkdir -p terraform/build
cp apps/src/build/lambda_function.zip terraform/build/lambda_function.zip
cd terraform
terraform init
terraform plan
```

The Lambda resource expects the handler `lambda_function.lambda_handler` and a
Python 3.10 deployment package. The checked-in archive is at
`apps/src/build/lambda_function.zip`; replace or rebuild it if you change the
handler. The Terraform configuration currently uses a fixed placeholder
`source_code_hash`, so update it to the archive's actual hash if Terraform needs
to detect package changes. Review the plan before applying it to the local
emulator:

```sh
terraform apply
```

## Repository layout

```text
apps/src/                 Python Lambda handler and deployment archive
docker/                   Container definitions, Compose file, and Makefile
terraform/                AWS provider configuration and Lambda example
```

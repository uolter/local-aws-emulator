# Local AWS Emulator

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
requests at `https://127.0.0.1:9297` in `us-east-1`. The emulator writes its
credentials and CA certificate inside the container. From the repository root,
copy them to your home directory and configure the AWS CLI/SDK environment.
Ensure the Lambda deployment archive exists at `apps/build/lambda_function.zip`,
the path currently referenced by `terraform/main.tf`:

```sh
mkdir -p "$HOME/.aws/emulator/9297"

docker cp docker_aws-emulator_1:/home/emulator/.aws/emulator/9297/emulator_credentials \
  "$HOME/.aws/emulator/9297/emulator_credentials"
docker cp docker_aws-emulator_1:/home/emulator/.aws/emulator/9297/config \
  "$HOME/.aws/emulator/9297/config"
docker cp docker_aws-emulator_1:/home/emulator/.aws/emulator/9297/ca.pem \
  "$HOME/.aws/emulator/9297/ca.pem"

# Use only the emulator's credentials, not credentials for real AWS.
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE AWS_DEFAULT_PROFILE \
  AWS_WEB_IDENTITY_TOKEN_FILE AWS_ROLE_ARN AWS_ROLE_SESSION_NAME \
  AWS_CONTAINER_CREDENTIALS_RELATIVE_URI AWS_CONTAINER_CREDENTIALS_FULL_URI \
  AWS_CONTAINER_AUTHORIZATION_TOKEN
export AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/emulator/9297/emulator_credentials"
export AWS_CONFIG_FILE="$HOME/.aws/emulator/9297/config"
export AWS_CA_BUNDLE="$HOME/.aws/emulator/9297/ca.pem"
export AWS_ENDPOINT_URL="https://127.0.0.1:9297"
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1
export AWS_EC2_METADATA_DISABLED=true

cd terraform
terraform init
terraform plan
```

The example uses the container name `docker_aws-emulator_1`; if yours differs,
find it with `docker ps` and substitute that name in the `docker cp` commands.
The copied credentials and `ca.pem` are specific to the current emulator run;
copy them again after restarting the emulator. Keep these files private and do
not commit them. The AWS CLI can be used to verify the setup with
`aws sts get-caller-identity`; the emulator account ID should be
`000000000000`.

After reviewing the plan, apply it to the local emulator:

```sh
terraform apply
```

The Lambda resource expects the handler `lambda_function.lambda_handler` and a
Python 3.10 deployment package. The deployment archive is stored at
`apps/build/lambda_function.zip` and contains the handler at the ZIP root.
Rebuild it if you change the handler.
The Terraform configuration currently uses a fixed placeholder
`source_code_hash`, so update it to the archive's actual hash if Terraform needs
to detect package changes.

## Repository layout

```text
apps/src/                 Python Lambda handler
apps/build/               Local Lambda deployment archive
docker/                   Container definitions, Compose file, and Makefile
terraform/                AWS provider configuration and Lambda example
```

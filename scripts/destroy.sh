#!/usr/bin/env bash
set -euo pipefail
terraform -chdir=terraform destroy -input=false -auto-approve

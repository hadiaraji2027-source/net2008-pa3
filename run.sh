#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [[ "${1:-}" == "destroy" ]]; then
    if [[ -f infra/terraform.tfstate ]]; then
        terraform -chdir=infra init
        terraform -chdir=infra destroy -auto-approve
    fi
    exit 0
fi

mkdir -p evidence
export ANSIBLE_NOCOLOR=1

docker build -t net2008-pa3:1.0 app/

terraform -chdir=infra init
terraform -chdir=infra apply -auto-approve -replace=docker_container.app | tee evidence/terraform_apply.txt

[[ "$(docker wait pa3-app)" == "0" ]]

STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)
REPORT_URL=$(terraform -chdir=infra output -raw report_url)

ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$STUDENT_ID"

ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$STUDENT_ID" | tee evidence/ansible_run2.txt

grep -Eq 'changed=0[[:space:]]' evidence/ansible_run2.txt

python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt

curl -fsS "$REPORT_URL/summary.json" > evidence/summary.json

echo "Pipeline completed successfully: $REPORT_URL"

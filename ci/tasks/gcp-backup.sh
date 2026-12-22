#!/bin/bash

set -eu

ORG_NAME="GaloyMoney"

pipeline-tasks/shared/ci/tasks/gcp-wif-login.sh

export GH_TOKEN="$(ghtoken generate -b "${GH_APP_PRIVATE_KEY}" -i "${GH_APP_ID}" | jq -r '.token')"

# no API keys up to 4,000 private repos.
gh repo list ${ORG_NAME} --limit 4000 | while read -r repo _; do
  gh repo clone "$repo" "$repo"
done

# compress the repo in a tarball
timestamp=$(date +%Y%m%d%H%M%S)
backup_name="${ORG_NAME}-${timestamp}.tar.gz"
tar -czf "${backup_name}" ${ORG_NAME}

gcloud storage cp "${backup_name}" gs://${GOOGLE_BUCKET_NAME}/org_backup/

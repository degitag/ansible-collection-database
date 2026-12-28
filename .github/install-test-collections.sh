#!/usr/bin/env bash
# Use the official Ansible distribution for collection files only. Keep the
# controller selected by the test matrix and validate the repository constraints.
set -euo pipefail
dest="${ANSIBLE_COLLECTIONS_PATH:?}"
mkdir -p "$dest"
wheels=$(mktemp -d)
trap 'rm -rf "$wheels"' EXIT

python -m pip download --only-binary=:all: --no-deps --require-hashes -d "$wheels" -r /dev/stdin <<'EOF'
ansible==14.2.0 --hash=sha256:67f4c5c38f570ca9d87360964aaaea62f1a5eb2501e886b3dec1d67c9290618e
EOF
unzip -qo "$wheels"/ansible-14.2.0-*.whl -d "$dest" \
  'ansible_collections/ansible/posix/*' \
  'ansible_collections/community/general/*' \
  'ansible_collections/community/library_inventory_filtering_v1/*' \
  'ansible_collections/community/docker/*' \
  'ansible_collections/community/postgresql/*'

# Ansible 14 bundles ansible.mysql 5, while this collection requires 4.x.
python -m pip download --only-binary=:all: --no-deps --require-hashes -d "$wheels" -r /dev/stdin <<'EOF'
ansible==13.7.0 --hash=sha256:b3c092ad8cea97c3abd62c3e8ab234ae7f3154b29a40cd826947f1c5d6db92b9
EOF
unzip -qo "$wheels"/ansible-13.7.0-*.whl -d "$dest" \
  'ansible_collections/ansible/mysql/*'

ansible-galaxy collection install --offline -r requirements.yml

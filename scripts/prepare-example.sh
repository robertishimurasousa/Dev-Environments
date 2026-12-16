#!/usr/bin/env bash
# Give each disposable test its own Compose project and local image.
set -euo pipefail
template=$1
project=$2
image=$3
group="check-$(basename "$project" | tr '[:upper:].' '[:lower:]-')"
mkdir "$project/.devcontainer"
cp "$template/devcontainer.json" "$project/.devcontainer/"
sed -e "s/^name: .*/name: $group/" \
    -e "s|^    image: .*|    image: $image|" \
    -e 's/^    pull_policy: .*/    pull_policy: never/' \
    -e "s/^    container_name: .*/    container_name: dev-$group/" \
    "$template/compose.yaml" > "$project/.devcontainer/compose.yaml"

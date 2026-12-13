#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PATH:$HOME/Library/Application Support/Code/User/globalStorage/ms-vscode-remote.remote-containers/cli-bin"
for tool in docker devcontainer jq; do
  command -v "$tool" >/dev/null || { echo "Missing command: $tool" >&2; exit 1; }
done

image=dev-dotnet:local
devcontainer build --workspace-folder dotnet --image-name "$image"
project=$(mktemp -d /tmp/dev-dotnet-check.XXXXXXXX)
project=$(cd "$project" && pwd -P)
cleanup() {
  local id
  for id in $(docker ps -aq --filter "label=devcontainer.local_folder=$project"); do
    docker rm -f "$id" >/dev/null
  done
  rm -rf "$project"
}
trap cleanup EXIT

docker run --rm --user vscode -v "$project:/project" -w /project "$image" dotnet new xunit -n Example -o . --no-restore
mkdir "$project/.devcontainer"
jq --arg image "$image" --arg name "dev-dotnet-check-${project##*.}" \
  '.image = $image | .runArgs = ["--name", $name]' \
  examples/dotnet/.devcontainer/devcontainer.json > "$project/.devcontainer/devcontainer.json"
devcontainer up --workspace-folder "$project"
devcontainer exec --workspace-folder "$project" bash -ec '
  test "$(id -un)" = vscode
  oh-my-posh version
  test -r /usr/local/share/dev-prompt/curso.omp.json
  test "$(grep -c "oh-my-posh init bash" ~/.bashrc)" = 1
  test "$(grep -c "oh-my-posh init zsh" ~/.zshrc)" = 1
  dotnet --version | grep "^10\.0\."
  dotnet --list-runtimes | grep "^Microsoft.AspNetCore.App 10\.0\."
  node --version | grep "^v24\."
  npx --version
  dotnet format --no-restore --verify-no-changes
  dotnet build -c Release --no-restore -warnaserror
  dotnet test -c Release --no-build
'

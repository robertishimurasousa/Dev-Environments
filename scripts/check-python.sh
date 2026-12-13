#!/usr/bin/env bash
# Constrói a imagem e simula um projeto de curso em uma pasta descartável.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PATH:$HOME/Library/Application Support/Code/User/globalStorage/ms-vscode-remote.remote-containers/cli-bin"
for tool in docker devcontainer jq; do
  command -v "$tool" >/dev/null || { echo "Comando ausente: $tool" >&2; exit 1; }
done

image=dev-python-data-science:local
devcontainer build --workspace-folder python-data-science --image-name "$image"

project=$(mktemp -d /tmp/dev-python-check.XXXXXXXX)
project=$(cd "$project" && pwd -P)
cleanup() {
  local id
  for id in $(docker ps -aq --filter "label=devcontainer.local_folder=$project"); do
    docker rm -f "$id" >/dev/null
  done
  rm -rf "$project"
}
trap cleanup EXIT

mkdir "$project/.devcontainer"
jq --arg image "$image" --arg name "dev-check-${project##*.}" '.image = $image | .runArgs[1] = $name' \
  examples/python-data-science/.devcontainer/devcontainer.json > "$project/.devcontainer/devcontainer.json"
echo 'numpy==2.2.6' > "$project/requirements.txt"
cat > "$project/test_course.py" <<'PY'
import sys

import numpy as np
from jupyter_client import KernelManager


def test_project():
    assert sys.prefix == "/opt/venv"
    assert np.mean([2, 4, 6]) == 4


def test_notebook():
    manager = KernelManager(kernel_name="python3")
    manager.start_kernel()
    client = manager.blocking_client()
    client.start_channels()
    try:
        client.wait_for_ready(timeout=30)
        result = client.execute(
            "import numpy as np; assert np.sum([2, 3]) == 5", reply=True, timeout=30
        )
        assert result["content"]["status"] == "ok", result["content"]
    finally:
        client.stop_channels()
        manager.shutdown_kernel(now=True)
PY

devcontainer up --workspace-folder "$project"
devcontainer exec --workspace-folder "$project" bash -ec '
  test "$(id -un)" = vscode
  oh-my-posh version
  test -r /usr/local/share/dev-prompt/curso.omp.json
  test "$(grep -c "oh-my-posh init bash" ~/.bashrc)" = 1
  test "$(grep -c "oh-my-posh init zsh" ~/.zshrc)" = 1
  python -m pytest -q
  ruff check .
  ruff format --check .
'

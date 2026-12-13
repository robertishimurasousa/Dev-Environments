# Desenvolvimento do projeto

- Mantenha o código no clone local e execute Python, instalações, testes e lint no Dev Container deste projeto. Não instale dependências no macOS.
- Se já estiver no container, use os comandos diretamente. No Mac, execute na raiz do clone e use a CLI abaixo. Se ela estiver fora do PATH, tente `export PATH="$PATH:$HOME/Library/Application Support/Code/User/globalStorage/ms-vscode-remote.remote-containers/cli-bin"`.
- Se o Docker estiver inacessível, informe a falha. Não substitua o ambiente pelo Python do host.

```sh
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . python -m pytest -q
devcontainer exec --workspace-folder . ruff check .
devcontainer exec --workspace-folder . ruff format --check .
```

Respeite os testes e as versões exigidas no enunciado. Se o projeto só tiver notebooks, valide as células afetadas com o kernel de Python do container. Não declare que a suíte passou se o pytest não encontrou testes.

Para uma dependência nova, atualize o arquivo de dependências do projeto e reinstale no container. Evite editar arquivos fornecidos pelo curso que estejam fora do escopo da atividade.

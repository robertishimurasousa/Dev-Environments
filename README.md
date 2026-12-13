# Ambientes de desenvolvimento

Este repositório define imagens de Dev Containers. Cada curso usa um clone local no Mac e seu próprio container. As ferramentas comuns ficam na imagem e as bibliotecas da atividade ficam no `requirements.txt` do curso.

| Ambiente | Imagem no GitHub Container Registry |
| --- | --- |
| [Python 3.12 para Data Science](python-data-science/.devcontainer/devcontainer.json) | `ghcr.io/robertishimurasousa/dev-python-data-science:1.0.0` |

A imagem inclui pip, uv, pytest, Ruff e um kernel Python para notebooks. O VS Code recebe a configuração de Python, Pylance, Jupyter, Ruff e Codex quando abre o container. Cada container usa o usuário `vscode` e o interpretador `/opt/venv/bin/python`. Nenhum token ou login faz parte da imagem.

## Testar localmente antes de publicar

Com o Docker Desktop em execução, abra a pasta **`python-data-science/`** no VS Code e use **Dev Containers: Reopen in Container** para trabalhar na imagem.

Para construir a imagem local e testar um projeto descartável, execute na raiz deste repositório:

```sh
./scripts/check-python.sh
```

O script usa Docker, jq e a CLI do Dev Containers. No Mac, ele também procura a CLI fornecida pela extensão do VS Code. Se necessário, use **Dev Containers: Install devcontainer CLI**. O teste instala NumPy no container do exemplo, executa pytest, inicia um kernel Jupyter e verifica o código com Ruff. Ao terminar, remove o projeto temporário e seu container. A imagem `dev-python-data-science:local` fica disponível.

## Usar em um curso

1. Clone o projeto do curso no Mac. Copie a pasta [`.devcontainer`](examples/python-data-science/.devcontainer) para a raiz do clone. Em `runArgs`, troque `dev-meu-projeto` por `dev-<nome-do-projeto>`, em minúsculas e com hífens. Para Machine Learning Examples, use `dev-machine-learning-examples`. Use um nome único por clone no Docker. Se já existir uma configuração, incorpore apenas os ajustes necessários.
2. Antes da primeira publicação no GHCR, use `"image": "dev-python-data-science:local"` na cópia de `devcontainer.json`. Depois da publicação, use a referência do [exemplo](examples/python-data-science/.devcontainer/devcontainer.json). Se o pacote for privado, autentique o Docker no GHCR com uma conta que possa lê-lo.
3. Abra o clone no VS Code e selecione **Dev Containers: Reopen in Container**. O comando de criação instala o `requirements.txt` da raiz, se existir. Para projetos que usam outro gerenciador, adapte o `postCreateCommand` às instruções do curso.
4. Nos notebooks, selecione o kernel de `/opt/venv/bin/python`. Para o Codex Desktop, abra a mesma pasta local e incorpore o [AGENTS.md de exemplo](examples/python-data-science/AGENTS.md) às instruções do projeto.

Se não quiser incluir esses arquivos na entrega, adicione os caminhos locais novos ao `.git/info/exclude` do clone, desde que os arquivos ainda não sejam rastreados pelo Git.

Quando o `requirements.txt` mudar, rode `python -m pip install -r requirements.txt` no terminal do container. Para começar do zero, use **Dev Containers: Rebuild Container**. Instalações manuais fora do arquivo de dependências se perdem na recriação.

## Publicar e atualizar

O [workflow de prebuild](.github/workflows/prebuild.yml) usa o token temporário do GitHub Actions com permissão de escrita em pacotes. A primeira publicação ocorre com o primeiro push da configuração para `main`, se o repositório permitir a execução do workflow e a criação de pacotes.

| Evento | Comportamento |
| --- | --- |
| Pull request | Valida o build dos ambientes alterados em AMD64, sem publicar. |
| Push na main | Publica os ambientes alterados para Linux AMD64 e ARM64. |
| Alteração no workflow | Reconstrói todos os ambientes. |
| Execução manual na main ou mensal, no dia 1 | Recria e publica todos os ambientes. |

Cada publicação gera as tags `latest`, `sha-<commit>` e `run-<id>-<tentativa>`. A mesma revisão pode ser reconstruída com uma imagem base mais recente. Para reproduzir uma entrega, guarde o digest da imagem (`ghcr.io/robertishimurasousa/dev-python-data-science@sha256:…`) e fixe as versões das bibliotecas do curso.

### Versões estáveis

O [workflow de versões](.github/workflows/release.yml) lê o arquivo [release.json](python-data-science/release.json) de cada ambiente. Um push que altera esse arquivo na `main` publica uma tag para a imagem já testada, preservando o digest e as duas arquiteturas. Se a versão existir com outro digest, o workflow falha. Os builds mensais continuam atualizando `latest`.

1. Teste o build desejado e consulte o digest do índice multiplataforma com `docker buildx imagetools inspect ghcr.io/robertishimurasousa/dev-python-data-science:latest`.
2. Atualize `version` e `digest` no arquivo de release. Use `1.0.1` para correções, `1.1.0` para recursos compatíveis ou `2.0.0` para mudanças incompatíveis.
3. Nos projetos que vão adotar a versão, atualize a referência completa `imagem:versão@sha256:…` e recrie o container. O digest garante que o Docker execute o conteúdo escolhido.

Para adicionar outro ambiente, crie `<nome>/.devcontainer/devcontainer.json` na raiz. Use letras minúsculas, números e hífens. Mantenha os arquivos de build na mesma pasta `.devcontainer`. O workflow descobre o novo ambiente e publica `dev-<nome>`. A pasta `examples/` contém somente modelos de consumo.

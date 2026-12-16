# Dev Environments

Reusable VS Code Dev Containers for coursework and personal projects. Keep each Git clone on your computer and run its notebooks, tests, and development tools in a separate container.

## Group Dev Containers in Docker Desktop

Copy the full `.devcontainer` folder from the [.NET example](examples/dotnet/.devcontainer) or the [Python example](examples/python-data-science/.devcontainer). Each repository defines one service. Docker Desktop groups services by the Compose project name, such as `fiap` or `udacity`. You can use either image in any group.

1. Set the top-level `name` in `compose.yaml` to the institution in lowercase. Use the same prefix in `container_name`, for example `dev-fiap-pos-tech-5nett-fase4`.
2. Replace every occurrence of `my-project` in both files with a unique service name within the group, such as `pos-tech-5nett-fase4`. This keeps the service, `runServices`, bind mount and workspace path in sync. Give a second clone its own service name.
3. Set the display name in `devcontainer.json`, then open the repository in VS Code and run **Dev Containers: Reopen in Container**. Use **Rebuild Container** to migrate an existing setup.

Each window starts its own service. Closing VS Code leaves it running because `shutdownAction` is `none`. Stop a single project with `docker stop dev-fiap-pos-tech-5nett-fase4` or use the individual row in Docker Desktop. The group controls act on all its containers. Compose may report other courses as orphans because each clone has its own file. Avoid `--remove-orphans` for these groups.

Both examples use `latest` with `pull_policy: always`. Compose checks the registry when creating or rebuilding the container. Reconnecting to a running container keeps its current image. Run **Dev Containers: Rebuild Container** in VS Code to apply an update.

Keep application stacks in separate Compose projects. The examples use Docker's default bridge and do not publish host ports. Configure `forwardPorts` in VS Code as needed.

## Terminal theme

The Python and .NET images include [Oh My Posh](https://ohmyposh.dev/) and a [shared theme](common/terminal/curso.omp.json). Interactive Bash and Zsh terminals show the user, current folder, Git branch, detected Python or .NET version, and the last command's status. A blue check indicates success. A red cross shows the exit code.

Install a [Nerd Font](https://ohmyposh.dev/docs/installation/fonts) on the computer displaying the terminal. On macOS, run `brew install --cask font-meslo-lg-nerd-font`. In VS Code user settings, set `terminal.integrated.fontFamily` to `MesloLGM Nerd Font, monospace`. After rebuilding an existing Dev Container, open a new terminal. To use the original prompt, set `DISABLE_DEV_PROMPT=1` before starting the shell.

The [installer](common/terminal/install.sh) verifies the Linux release checksum for each architecture. The [setup script](common/terminal/setup.sh) runs once per container under the remote user. Changes to `common/terminal/` or the build context allowlist in `.dockerignore` trigger both image builds.

## Python 3.12 for data science

The [Python image](python-data-science/.devcontainer/devcontainer.json) includes pip, uv, pytest, Ruff, and a Jupyter kernel. When you connect, VS Code installs the Python, Pylance, Jupyter, Ruff, GitHub Pull Requests, and Codex extensions. The container runs as `vscode` and uses `/opt/venv/bin/python`.

[**Python image on GitHub Container Registry**](https://github.com/robertishimurasousa/local-dev-environments/pkgs/container/dev-python-data-science) · [Release details](python-data-science/release.json)

```text
ghcr.io/robertishimurasousa/dev-python-data-science:latest
```

Keep packages such as NumPy, pandas, and scikit-learn in each project's `requirements.txt`. That lets two courses use different library versions with the same base image. Sign in to services such as Codex at runtime. The image contains no credentials.

## .NET 10 for C# and ASP.NET Core

The [.NET image](dotnet/.devcontainer/devcontainer.json) runs as `vscode` and includes the .NET 10 SDK, ASP.NET Core, Git, OpenSSL, jq, and Node.js 24 with npm and npx for tools such as Allure. VS Code installs C#, C# Dev Kit, GitHub Pull Requests, and Codex on connection. Keep NuGet dependencies, API settings, ports, and secrets in the consuming project. Never commit secrets.

```text
ghcr.io/robertishimurasousa/dev-dotnet:latest
```

1. Copy the [.NET example](examples/dotnet/.devcontainer) to the project root as `.devcontainer` and [configure the group and service](#group-dev-containers-in-docker-desktop). For Codex Desktop, merge the [agent instructions](examples/dotnet/AGENTS.md) into the project.
2. The example runs `dotnet restore` when creating the container. If the root contains several solutions or projects, specify the target, for example `dotnet restore MyApp.slnx`. For an API, add its listening port to `forwardPorts`.
3. Start Docker and run **Dev Containers: Reopen in Container** in VS Code. Run `dotnet build` and `dotnet test` in the container terminal. Use **Dev Containers: Rebuild Container** to pull the latest image and recreate the container.

## Use the Python image in a project

You need Docker, VS Code, and the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

1. Clone the project locally. Copy the [example `.devcontainer` folder](examples/python-data-science/.devcontainer) into the project root. If the project already has a configuration, merge the settings you need.
2. [Configure the group and service](#group-dev-containers-in-docker-desktop) in both files. The Python example defaults to `udacity`.
3. Start Docker, open the project in VS Code, and run **Dev Containers: Reopen in Container**. If the image is private, sign in to GHCR first with an account that has read access.
4. For notebooks, choose **Select Kernel → Python Environments** and select `/opt/venv/bin/python`. For Codex Desktop, open the same local folder and merge the [example agent instructions](examples/python-data-science/AGENTS.md) into the project's `AGENTS.md`.

The example installs `requirements.txt` from the project root when the container is created. If your course uses another package manager, adjust `postCreateCommand`. After editing `requirements.txt`, run the following command in the container terminal.

```sh
python -m pip install -r requirements.txt
```

Use **Dev Containers: Rebuild Container** to start fresh. Record any packages you want to keep in the project's dependency file before rebuilding.

For a course submission, you can keep new, untracked configuration files local by adding their paths to the clone's `.git/info/exclude`.

## Build and test locally

To work on an image, open `dotnet/` or `python-data-science/` in VS Code and run **Dev Containers: Reopen in Container**.

To test an image with a disposable project, run the corresponding command from the repository root with Docker running.

```sh
./scripts/check-python.sh
./scripts/check-dotnet.sh
```

Both scripts need Docker with Compose, and the Dev Container CLI. On macOS, they also check the CLI bundled with the VS Code extension. If needed, run **Dev Containers: Install devcontainer CLI** from the Command Palette.

The Python check installs NumPy, runs pytest, executes code in a Jupyter kernel, and checks linting and formatting with Ruff. The .NET check creates an xUnit project, verifies the SDK, ASP.NET Core and Node.js, then checks formatting, builds, and runs the tests. Both checks remove their temporary container and project. To try a local build, use `dev-python-data-science:local` or `dev-dotnet:local` as the service image in `.devcontainer/compose.yaml` and set `pull_policy: never`.

## Publish images

The [prebuild workflow](.github/workflows/prebuild.yml) uses the GitHub Actions token with permission to write packages. The repository must allow Actions to create packages in GHCR.

| Event | Result |
| --- | --- |
| Pull request | Build changed environments on Linux AMD64 without publishing. |
| Push to `main` | Publish changed environments for Linux AMD64 and ARM64. |
| Change to the prebuild workflow | Include every environment in the build. |
| Manual run on `main` or monthly run on the first day | Rebuild and publish every environment. |

Each published build gets three tags, `latest`, `sha-<commit>`, and `run-<id>-<attempt>`. A rebuild of the same commit can pick up a newer base image.

### Release a stable version

1. Test the desired build. For the Python image, run `docker buildx imagetools inspect ghcr.io/robertishimurasousa/dev-python-data-science:latest` and copy the top-level digest for the entire multi-platform image.
2. Update `version` and `digest` in the environment's [release.json](python-data-science/release.json). Use a patch version such as `1.0.1` for fixes, a minor version such as `1.1.0` for compatible features, or a major version such as `2.0.0` for breaking changes.
3. Push the change to `main`. The [release workflow](.github/workflows/release.yml) assigns the version tag to the tested image, preserving its digest and both architectures. It fails if the tag already points to a different digest. Monthly prebuilds continue to update `latest` independently.

### Add an environment

Create `<name>/.devcontainer/devcontainer.json` at the repository root. Use lowercase letters, digits, and hyphens for the name. Keep build files in the same `.devcontainer` directory. The prebuild workflow discovers the environment and publishes `dev-<name>`. The `examples/` directory holds project templates.

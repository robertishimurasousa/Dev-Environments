# Dev Environments

Reusable VS Code Dev Containers for coursework and personal projects. Keep each Git clone on your computer and run its notebooks, tests, and development tools in a separate container.

## Terminal theme

The Python and .NET images include [Oh My Posh](https://ohmyposh.dev/) and a [shared theme](common/terminal/curso.omp.json). Interactive Bash and Zsh terminals show the user, current folder, Git branch, detected Python or .NET version, and the last command's status. A blue check indicates success. A red cross shows the exit code.

Install a [Nerd Font](https://ohmyposh.dev/docs/installation/fonts) on the computer displaying the terminal. On macOS, run `brew install --cask font-meslo-lg-nerd-font`. In VS Code user settings, set `terminal.integrated.fontFamily` to `MesloLGM Nerd Font, monospace`. After rebuilding an existing Dev Container, open a new terminal. To use the original prompt, set `DISABLE_DEV_PROMPT=1` before starting the shell.

The [installer](common/terminal/install.sh) verifies the Linux release checksum for each architecture. The [setup script](common/terminal/setup.sh) runs once per container under the remote user. Changes to `common/terminal/` or the build context allowlist in `.dockerignore` trigger both image builds.

## Python 3.12 for data science

The [Python image](python-data-science/.devcontainer/devcontainer.json) includes pip, uv, pytest, Ruff, and a Jupyter kernel. When you connect, VS Code installs the Python, Pylance, Jupyter, Ruff, and Codex extensions. The container runs as `vscode` and uses `/opt/venv/bin/python`.

[**Stable image on GitHub Container Registry**](https://github.com/robertishimurasousa/dev-environments/pkgs/container/dev-python-data-science) · [Release details](python-data-science/release.json)

```text
ghcr.io/robertishimurasousa/dev-python-data-science:1.0.0
```

Keep packages such as NumPy, pandas, and scikit-learn in each project's `requirements.txt`. That lets two courses use different library versions with the same base image. Sign in to services such as Codex at runtime. The image contains no credentials.

## .NET 10 for C# and ASP.NET Core

The [.NET image](dotnet/.devcontainer/devcontainer.json) runs as `vscode` and includes the .NET 10 SDK, ASP.NET Core, Git, OpenSSL, jq, and Node.js 24 with npm and npx for tools such as Allure. VS Code installs C#, C# Dev Kit, and Codex on connection. Keep NuGet dependencies, API settings, ports, and secrets in the consuming project. Never commit secrets.

```text
ghcr.io/robertishimurasousa/dev-dotnet:latest
```

1. Copy the [.NET example](examples/dotnet/.devcontainer) to the project root as `.devcontainer` and replace `dev-my-project` with a unique Docker name. For Codex Desktop, merge the [agent instructions](examples/dotnet/AGENTS.md) into the project.
2. The example runs `dotnet restore` when creating the container. If the root contains several solutions or projects, specify the target, for example `dotnet restore MyApp.slnx`. For an API, add its listening port to `forwardPorts`.
3. Start Docker and run **Dev Containers: Reopen in Container** in VS Code. Run `dotnet build` and `dotnet test` in the container terminal. Use **Dev Containers: Rebuild Container** to pull the latest image and recreate the container.

## Use the Python image in a project

You need Docker, VS Code, and the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

1. Clone the project locally. Copy the [example `.devcontainer` folder](examples/python-data-science/.devcontainer) into the project root. If the project already has a configuration, merge the settings you need.
2. In [`devcontainer.json`](examples/python-data-science/.devcontainer/devcontainer.json), replace `dev-my-project` in `runArgs` with a unique Docker name for this clone. Use lowercase letters and hyphens, as in `dev-machine-learning-examples`. The separate `name` field sets the display name in VS Code.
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

Both scripts need Docker, jq, and the Dev Container CLI. On macOS, they also check the CLI bundled with the VS Code extension. If needed, run **Dev Containers: Install devcontainer CLI** from the Command Palette.

The Python check installs NumPy, runs pytest, executes code in a Jupyter kernel, and checks linting and formatting with Ruff. The .NET check creates an xUnit project, verifies the SDK, ASP.NET Core and Node.js, then checks formatting, builds, and runs the tests. Both checks remove their temporary container and project. To try a local build, use `dev-python-data-science:local` or `dev-dotnet:local` as the project image and remove `--pull=always` from `runArgs` if present.

## Publish images

The [prebuild workflow](.github/workflows/prebuild.yml) uses the GitHub Actions token with permission to write packages. The repository must allow Actions to create packages in GHCR.

| Event | Result |
| --- | --- |
| Pull request | Build changed environments on Linux AMD64 without publishing. |
| Push to `main` | Publish changed environments for Linux AMD64 and ARM64. |
| Change to the prebuild workflow | Include every environment in the build. |
| Manual run on `main` or monthly run on the first day | Rebuild and publish every environment. |

Each published build gets three tags, `latest`, `sha-<commit>`, and `run-<id>-<attempt>`. A rebuild of the same commit can pick up a newer base image. To reproduce a project, pin both the image digest and the project dependencies.

### Release a stable version

1. Test the desired build. For the Python image, run `docker buildx imagetools inspect ghcr.io/robertishimurasousa/dev-python-data-science:latest` and copy the top-level digest for the entire multi-platform image.
2. Update `version` and `digest` in the environment's [release.json](python-data-science/release.json). Use a patch version such as `1.0.1` for fixes, a minor version such as `1.1.0` for compatible features, or a major version such as `2.0.0` for breaking changes.
3. Push the change to `main`. The [release workflow](.github/workflows/release.yml) assigns the version tag to the tested image, preserving its digest and both architectures. It fails if the tag already points to a different digest. Monthly prebuilds continue to update `latest` independently.
4. Update the full `image:version@sha256:…` reference in each project that needs the release, then rebuild its container.

### Add an environment

Create `<name>/.devcontainer/devcontainer.json` at the repository root. Use lowercase letters, digits, and hyphens for the name. Keep build files in the same `.devcontainer` directory. The prebuild workflow discovers the environment and publishes `dev-<name>`. The `examples/` directory holds project templates.

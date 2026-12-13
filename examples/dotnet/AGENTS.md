# .NET development

Keep the Git clone on the host. Run the SDK, package restores, formatting and tests inside this project's Dev Container. From the host, use the repository root as the working directory.

```sh
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . dotnet restore
devcontainer exec --workspace-folder . dotnet format --verify-no-changes --no-restore
devcontainer exec --workspace-folder . dotnet build -c Release --no-restore
devcontainer exec --workspace-folder . dotnet test -c Release --no-build
```

Inside the container, use the dotnet commands directly. If there is more than one solution or project at the root, pass the intended solution path explicitly. Keep credentials out of version control and the image.

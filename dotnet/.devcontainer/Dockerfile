# Track .NET servicing releases directly, including runtime security fixes.
FROM mcr.microsoft.com/dotnet/sdk:10.0-noble

ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    PATH="${PATH}:/home/vscode/.dotnet/tools"

COPY common/terminal/install.sh /usr/local/share/dev-prompt/
RUN sh /usr/local/share/dev-prompt/install.sh
COPY common/terminal/curso.omp.json common/terminal/setup.sh /usr/local/share/dev-prompt/

LABEL org.opencontainers.image.description=".NET 10 Dev Container for C# and ASP.NET Core with Node.js 24, C# Dev Kit, and Codex for VS Code."

FROM mcr.microsoft.com/devcontainers/dotnet:3-10.0-noble

ENV DOTNET_CLI_TELEMETRY_OPTOUT=1
USER vscode

# Use the base image's nvm installation for JavaScript tools such as Allure.
RUN bash -ec 'source "$NVM_DIR/nvm.sh" --no-use && nvm install -b 24 && nvm alias default 24 && nvm cache clear' \
    && node --version | grep -q '^v24\.' \
    && command -v npx && command -v openssl && command -v jq \
    && test -d "/usr/share/dotnet/sdk/$DOTNET_SDK_VERSION"

LABEL org.opencontainers.image.description=".NET 10 Dev Container for C# and ASP.NET Core with Node.js 24, C# Dev Kit, and Codex for VS Code."

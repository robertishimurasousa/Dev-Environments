FROM mcr.microsoft.com/devcontainers/python:3-3.12-bookworm

ENV VIRTUAL_ENV=/opt/venv \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PATH="${VIRTUAL_ENV}/bin:${PATH}"

# Keep the virtual environment first on PATH in Bash login shells.
RUN install -d -o vscode -g vscode "$VIRTUAL_ENV" \
    && echo 'export PATH="/opt/venv/bin:$PATH"' > /etc/profile.d/90-venv.sh
COPY python-data-science/.devcontainer/requirements.txt /tmp/dev-tools.txt
USER vscode
RUN /usr/local/bin/python -m venv "$VIRTUAL_ENV" \
    && python -m pip install --no-cache-dir -r /tmp/dev-tools.txt \
    && python -m pip check \
    && python -c "import ipykernel, pytest" \
    && ruff --version && uv --version \
    && bash -lc 'test "$(command -v python)" = /opt/venv/bin/python'

USER root
COPY common/terminal/install.sh /usr/local/share/dev-prompt/
RUN sh /usr/local/share/dev-prompt/install.sh
COPY common/terminal/curso.omp.json common/terminal/setup.sh /usr/local/share/dev-prompt/
USER vscode

LABEL org.opencontainers.image.description="Python 3.12 Dev Container for data science and Jupyter notebooks in VS Code, with uv, pytest, Ruff, and the Codex extension."

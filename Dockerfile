FROM python:3.12.15-slim

# Herramientas del sistema
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        bash curl ca-certificates unzip gzip && \
    rm -rf /var/lib/apt/lists/*

# Instalar uv
COPY --from=ghcr.io/astral-sh/uv:0.13.1 \
    /uv /uvx /usr/local/bin/

# Instalar DuckDB CLI
RUN bash -o pipefail -c 'curl -fsSL https://install.duckdb.org | DUCKDB_VERSION=2.0.1 bash'

# Ambiente virtual independiente del ambiente local
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ENV PATH="/root/.duckdb/cli/2.0.1:/opt/venv/bin:$PATH"

WORKDIR /app
COPY . .

# Instalar las dependencias del proyecto
RUN uv sync --locked

EXPOSE 8888

# Iniciar JupyterLab
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root"]
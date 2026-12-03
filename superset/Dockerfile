FROM apache/superset:latest

USER root
RUN . /app/.venv/bin/activate && uv pip install clickhouse-connect
COPY superset_config.py /app/superset_config.py
ENV SUPERSET_CONFIG_PATH=/app/superset_config.py
USER superset
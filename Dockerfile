FROM python:3.11-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.11-slim
RUN groupadd --system sentra && useradd --system --gid sentra --home /app sentra
WORKDIR /app
COPY --from=builder /install /usr/local
COPY --chown=sentra:sentra src/ ./src/
ENV HOST=0.0.0.0
ENV PORT=5000
EXPOSE 5000
USER sentra
HEALTHCHECK --interval=5s --timeout=3s --start-period=2s --retries=3 CMD ["python3", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0')"]
CMD ["python3", "src/app.py"]

FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    HF_HOME=/app/.cache/huggingface

WORKDIR /app

COPY requirements.txt .
# CPU-only torch keeps the image several GB smaller than the default CUDA build.
RUN pip install --no-cache-dir --extra-index-url https://download.pytorch.org/whl/cpu -r requirements.txt

COPY main.py .

# Run as an unprivileged user that owns the model cache.
RUN useradd --system --uid 10001 --home-dir /app appuser \
    && mkdir -p "$HF_HOME" && chown -R appuser /app/.cache
USER appuser

# Pin the model revision at deploy time, e.g. -e MODEL_REVISION=<commit sha>
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

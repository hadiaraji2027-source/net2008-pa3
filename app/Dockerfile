FROM python:3.12-slim
WORKDIR /app
COPY logsum.py .
RUN useradd -m appuser && mkdir -p /out && chown appuser:appuser /out
USER appuser
ENTRYPOINT ["python", "logsum.py"]

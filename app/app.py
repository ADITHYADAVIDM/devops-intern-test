import logging
import math
import os
import time

from flask import Flask, Response, g, jsonify, request
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

logging.basicConfig(level=os.getenv("LOG_LEVEL", "INFO"))
logger = logging.getLogger("demo-api")

if os.getenv("STARTUP_FAIL", "false").lower() == "true":
    raise RuntimeError("Intentional startup failure for the CrashLoopBackOff exercise")

app = Flask(__name__)

REQUESTS = Counter(
    "demo_http_requests_total",
    "HTTP requests handled by the demo API",
    ["method", "route", "status"],
)
LATENCY = Histogram(
    "demo_http_request_duration_seconds",
    "HTTP request duration in seconds",
    ["route"],
)


@app.before_request
def start_timer():
    g.started_at = time.perf_counter()


@app.after_request
def record_request(response):
    route = request.endpoint or "unknown"
    REQUESTS.labels(request.method, route, str(response.status_code)).inc()
    LATENCY.labels(route).observe(time.perf_counter() - g.started_at)
    return response


@app.get("/")
def index():
    return jsonify(service="devops-demo-api", status="ok")


@app.get("/healthz")
def health():
    return jsonify(status="healthy")


@app.get("/readyz")
def ready():
    return jsonify(status="ready")


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)


@app.get("/work")
def work():
    seconds = min(max(request.args.get("seconds", default=5, type=int), 1), 20)
    ends_at = time.perf_counter() + seconds
    value = 0.0
    while time.perf_counter() < ends_at:
        value += math.sqrt(12345.6789)
    logger.info("CPU work completed", extra={"seconds": seconds})
    return jsonify(work_seconds=seconds, result=round(value, 2))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)

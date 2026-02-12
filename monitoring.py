from prometheus_client import start_http_server, Counter, Gauge
import time

requests_total = Counter('requests_total', 'Total number of requests')
response_time = Gauge('response_time', 'Response time in seconds')

def monitor_server():
    start_http_server(8001)
    while True:
        try:
            requests_total.inc()
            with response_time.time():
                pass
            time.sleep(1)
        except KeyboardInterrupt:
            break
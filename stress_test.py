import requests
import concurrent.futures

def send_request(url, data):
    try:
        response = requests.post(url, data=data, timeout=5)
        return response.status_code
    except requests.exceptions.RequestException as e:
        print(f"Error: {e}")
        return 500

def stress_test(url, num_clients):
    with concurrent.futures.ThreadPoolExecutor(max_workers=num_clients) as executor:
        futures = []
        for _ in range(num_clients):
            futures.append(executor.submit(send_request, url, b"test_data"))
        results = [future.result() for future in concurrent.futures.as_completed(futures)]
        success_rate = sum(1 for status in results if status == 200) / num_clients
        print(f"Success rate: {success_rate:.2f}")
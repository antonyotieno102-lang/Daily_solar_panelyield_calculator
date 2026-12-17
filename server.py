
import json
import math
import re
import subprocess

from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

HOST = "0.0.0.0"
PORT = 8000

BASE_DIR = Path(__file__).resolve().parent
CALCULATOR = BASE_DIR / "solar_calculator"


class SolarHandler(BaseHTTPRequestHandler):

    def send_json(self, data, status=200):

        response = json.dumps(data).encode("utf-8")

        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(response)))
        self.end_headers()

        self.wfile.write(response)

    def do_GET(self):

        parsed_url = urlparse(self.path)

        # Serve the homepage
        if parsed_url.path == "/":

            try:
                content = (BASE_DIR / "index.html").read_bytes()

                self.send_response(200)
                self.send_header(
                    "Content-Type", "text/html; charset=utf-8"
                )
                self.send_header(
                    "Content-Length", str(len(content))
                )
                self.end_headers()

                self.wfile.write(content)

            except OSError:
                self.send_json(
                    {"error": "Homepage not found"}, 500
                )

        # Health check endpoint
        elif parsed_url.path == "/health":

            self.send_json({"status": "ok"})

        # Calculation endpoint
        elif parsed_url.path == "/calculate":

            try:

                params = parse_qs(parsed_url.query)

                power = float(params["power"][0])
                hours = float(params["hours"][0])
                exponent = float(params["exponent"][0])

                values = [power, hours, exponent]

                if not all(
                    math.isfinite(v) and v > 0
                    for v in values
                ):
                    raise ValueError

                if hours > 24:
                    raise ValueError

            except (KeyError, ValueError, IndexError):

                self.send_json(
                    {"error": "Invalid input parameters"}, 400
                )
                return

            try:

                # Execute the compiled C program
                result = subprocess.run(
                    [
                        str(CALCULATOR),
                        str(power),
                        str(hours),
                        str(exponent)
                    ],
                    capture_output=True,
                    text=True,
                    check=True,
                    timeout=5
                )

                # Extract energy from C program output
                match = re.search(
                    r"Daily energy:\s+([0-9.]+)\s+kWh",
                    result.stdout
                )

                if match is None:
                    raise ValueError("Invalid calculator output")

                energy = float(match.group(1))

                if not math.isfinite(energy):
                    raise ValueError("Energy out of range")

                self.send_json({"energy": energy})

            except (
                OSError,
                ValueError,
                subprocess.SubprocessError
            ):

                self.send_json(
                    {"error": "Calculation failed"}, 500
                )

        else:

            self.send_json({"error": "Page not found"}, 404)


if __name__ == "__main__":

    server = ThreadingHTTPServer(
        (HOST, PORT), SolarHandler
    )

    print(f"Server running at http://localhost:{PORT}")

    try:
        server.serve_forever()

    except KeyboardInterrupt:
        print("\nStopping server...")

    finally:
        server.server_close()

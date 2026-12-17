
#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

echo "Compiling C calculator..."

gcc -std=c11 -O2 -Wall -Wextra -Werror \
    solar_calculator.c -o solar_calculator -lm

echo "Starting Python server..."

python3 server.py > server.log 2>&1 &

SERVER_PID=$!

# Stop the server when testing finishes
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT

BASE_URL="http://localhost:8000"

# Wait until the server is ready
for i in {1..20}; do

    kill -0 "$SERVER_PID"

    if curl -fs "$BASE_URL/health" > /dev/null; then
        break
    fi

    sleep 1
done

# Test 1: Homepage
echo "Test 1: Homepage"

curl -fs "$BASE_URL/" |
    grep "Solar Panel Daily Yield Calculator" > /dev/null

echo "PASSED"

# Test 2: Health endpoint
echo "Test 2: Health endpoint"

curl -fs "$BASE_URL/health" |
    python3 -c 'import json, sys; assert json.load(sys.stdin)["status"] == "ok"'

echo "PASSED"

# Test 3: Valid calculation
echo "Test 3: Solar energy calculation"

curl -fs "$BASE_URL/calculate?power=10&hours=12&exponent=2" |
    python3 -c 'import json, sys; assert abs(json.load(sys.stdin)["energy"] - 60.0) < 0.01'

echo "PASSED"

# Test 4: Invalid input
echo "Test 4: Invalid input"

STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/calculate?power=-10&hours=12&exponent=2")

if [ "$STATUS" != "400" ]; then
    echo "FAILED: Expected HTTP status 400"
    exit 1
fi

echo "PASSED"

echo "All 4 website tests passed successfully!"

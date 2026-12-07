
#!/usr/bin/env bash

set -euo pipefail

echo "Compiling solar calculator..."

gcc -std=c11 -O2 -Wall -Wextra -Werror \
    solar_calculator.c -o solar_calculator -lm

echo "Running automated tests..."

# Test 1: Standard calculation
./solar_calculator 10 12 2 | grep -q "60.00 kWh"
echo "Test 1 passed"

# Test 2: Different peak power
./solar_calculator 5 12 2 | grep -q "30.00 kWh"
echo "Test 2 passed"

# Test 3: Invalid text input
if ./solar_calculator abc 12 2; then
    echo "Test 3 failed"
    exit 1
fi
echo "Test 3 passed"

# Test 4: Zero peak power
if ./solar_calculator 0 12 2; then
    echo "Test 4 failed"
    exit 1
fi
echo "Test 4 passed"

# Test 5: Negative daylight hours
if ./solar_calculator 10 -12 2; then
    echo "Test 5 failed"
    exit 1
fi
echo "Test 5 passed"

# Test 6: Missing arguments
if ./solar_calculator 10 12; then
    echo "Test 6 failed"
    exit 1
fi
echo "Test 6 passed"

echo "All 6 tests passed successfully!"

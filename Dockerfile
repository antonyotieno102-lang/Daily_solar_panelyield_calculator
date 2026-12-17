
# Stage 1: Compile the C application
FROM gcc:14-bookworm AS builder

WORKDIR /app

COPY solar_calculator.c .

RUN gcc -std=c11 -O2 -Wall -Wextra -Werror \
    solar_calculator.c -o solar_calculator -lm


# Stage 2: Create the runtime environment
FROM python:3.12-slim-bookworm

WORKDIR /app

# Copy compiled C executable
COPY --from=builder /app/solar_calculator .

# Copy website files
COPY index.html .
COPY server.py .

# Website port
EXPOSE 8000

# Start Python web server
CMD ["python3", "-u", "server.py"]

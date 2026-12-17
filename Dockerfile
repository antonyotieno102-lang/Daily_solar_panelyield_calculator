
FROM gcc:14 AS builder

WORKDIR /app

COPY solar_calculator.c .

RUN gcc -std=c11 -O2 -Wall -Wextra -Werror \
    solar_calculator.c -o solar_calculator -lm

FROM debian:bookworm-slim

WORKDIR /app

COPY --from=builder /app/solar_calculator .

CMD ["/app/solar_calculator", "10", "12", "2"]

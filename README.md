# Daily_solar_panelyield_calculator
A Solar Panel Daily Yield Calculator written in C, using Docker, Kubernetes and GitHub Actions for containerization, orchestration and continuous integration.
## Website Integration

The Solar Panel Daily Yield Calculator provides a web-based interface that allows users to estimate daily solar energy production.

### Application Architecture

The frontend is implemented using HTML, CSS and JavaScript. A Python HTTP server receives user inputs and invokes the compiled C calculator using the subprocess module.

The C application performs numerical integration and returns the calculated daily energy in kilowatt-hours (kWh).

### Running the Website Locally

Compile the C application:

```bash
gcc -std=c11 -O2 -Wall -Wextra -Werror solar_calculator.c -o solar_calculator -lm
```

Start the Python server:

```bash
python3 server.py
```

Open http://localhost:8000 in a web browser.

### Running the Website with Docker

Build the Docker image:

```bash
docker build -t solar-yield-calculator:1.0 .
```

Run the container:

```bash
docker run --rm -p 127.0.0.1:8000:8000 solar-yield-calculator:1.0
```

### Automated Website Testing

Run the website integration tests:

```bash
bash test-web.sh
```

The tests verify homepage availability, server responsiveness, calculation accuracy and invalid input handling.

### Continuous Integration

The project uses two GitHub Actions workflows to automate C application testing, website integration testing, Docker image creation and container validation.

### Example Calculation

- Peak power: 10 kW
- Daylight duration: 12 hours
- Shape exponent: 2
- Estimated daily energy: 60.00 kWh

The calculation is based on a simplified mathematical model and does not account for actual weather conditions, shading or solar panel efficiency losses.

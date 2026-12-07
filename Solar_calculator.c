
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define PI 3.14159265358979323846
#define INTERVALS 10000
// Function to calculate the solar power at a given time t
double solar_power(double t, double p_max, double H, double p)
{
    if (t <= 0.0 || t >= H)
        return 0.0;

    return p_max * pow(sin(PI * (t / H)), p);
}

double calculate_energy(double p_max, double H, double p)
{
    double dt = H / INTERVALS;
    double sum = 0.0;

    for (int i = 0; i < INTERVALS; i++)
    {
        double t1 = i * dt;
        double t2 = (i + 1) * dt;

        double power1 = solar_power(t1, p_max, H, p);
        double power2 = solar_power(t2, p_max, H, p);

        sum += (power1 + power2) * dt / 2.0;
    }

    return sum;
}

int parse_positive(const char *input, double *value)
{
    char *end;
    *value = strtod(input, &end);

    return end != input &&
           *end == '\0' &&
           isfinite(*value) &&
           *value > 0;
}
// Start of the main Solar Panel Daily Yield Calculator program
int main(int argc, char *argv[])
{
    double p_max, H, p;

    if (argc != 4)
    {
        fprintf(stderr,
                "Usage: %s <peak_power> <daylight_hours> <exponent>\n",
                argv[0]);

        return EXIT_FAILURE;
    }

    if (!parse_positive(argv[1], &p_max) ||
        !parse_positive(argv[2], &H) ||
        !parse_positive(argv[3], &p))
    {
        fprintf(stderr,
                "Error: All inputs must be positive numbers.\n");

        return EXIT_FAILURE;
    }

    double energy = calculate_energy(p_max, H, p);

    if (!isfinite(energy))
    {
        fprintf(stderr, "Error: Energy calculation overflow.\n");
        return EXIT_FAILURE;
    }

    printf("Solar Panel Daily Yield Calculator\n");
    printf("----------------------------------\n");
    printf("Peak power:       %.2f kW\n", p_max);
    printf("Daylight hours:   %.2f hours\n", H);
    printf("Shape exponent:   %.2f\n", p);
    printf("Daily energy:     %.2f kWh\n", energy);

    return EXIT_SUCCESS;
}

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <string.h>
#include "job_system.h"

#define DEFAULT_BENCHMARK_ITERATIONS 100000
#define DEFAULT_BENCHMARK_RUNS 7

static inline uint64_t now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}

static void yield_proc(fiber* fib, void* arg) {
    (void)fib;
    volatile uint64_t* counter = (volatile uint64_t*)arg;
    for (;;) {
        (*counter)++;
        fiber_yield();
    }
}

static uint64_t median_u64(uint64_t* values, size_t count) {
    for (size_t i = 0; i + 1 < count; ++i) {
        for (size_t j = i + 1; j < count; ++j) {
            if (values[j] < values[i]) {
                uint64_t tmp = values[i];
                values[i] = values[j];
                values[j] = tmp;
            }
        }
    }

    if (count % 2 == 1) {
        return values[count / 2];
    }

    return (values[count / 2 - 1] + values[count / 2]) / 2u;
}

static void print_usage(const char* prog) {
    fprintf(stderr, "Usage: %s [iterations] [runs]\n", prog);
    fprintf(stderr, "  iterations  number of fiber switches per run (default: %d)\n", DEFAULT_BENCHMARK_ITERATIONS);
    fprintf(stderr, "  runs        number of repeated runs for median (default: %d)\n", DEFAULT_BENCHMARK_RUNS);
}

int main(int argc, char** argv) {
    int iterations = DEFAULT_BENCHMARK_ITERATIONS;
    int runs = DEFAULT_BENCHMARK_RUNS;

    if (argc > 3) {
        print_usage(argv[0]);
        return EXIT_FAILURE;
    }

    if (argc >= 2) {
        if (strcmp(argv[1], "--help") == 0 || strcmp(argv[1], "-h") == 0) {
            print_usage(argv[0]);
            return EXIT_SUCCESS;
        }
        iterations = atoi(argv[1]);
        if (iterations <= 0) {
            fprintf(stderr, "Invalid iterations value: %s\n", argv[1]);
            return EXIT_FAILURE;
        }
    }

    if (argc == 3) {
        runs = atoi(argv[2]);
        if (runs <= 0) {
            fprintf(stderr, "Invalid runs value: %s\n", argv[2]);
            return EXIT_FAILURE;
        }
    }

    fiber f;
    volatile uint64_t switch_counter = 0;
    uint64_t* results = calloc((size_t)runs, sizeof(uint64_t));
    if (!results) {
        fprintf(stderr, "Failed to allocate results buffer\n");
        return EXIT_FAILURE;
    }

    int res = fiber_init(&f, 1024, yield_proc, (void*)&switch_counter);
    if (res != __FIBER_ERR_OK) {
        fprintf(stderr, "fiber_init failed: %d\n", res);
        return EXIT_FAILURE;
    }

    res = fiber_switch(&f);
    if (res != __FIBER_ERR_OK) {
        fprintf(stderr, "fiber_switch warmup failed: %d\n", res);
        fiber_fini(&f);
        return EXIT_FAILURE;
    }

    for (int run = 0; run < runs; ++run) {
        uint64_t start_ns = now_ns();

        for (int i = 0; i < iterations; ++i) {
            res = fiber_switch(&f);
            if (res != __FIBER_ERR_OK) {
                fprintf(stderr, "fiber_switch failed at run %d iteration %d: %d\n", run, i, res);
                free(results);
                fiber_fini(&f);
                return EXIT_FAILURE;
            }
        }

        uint64_t end_ns = now_ns();
        results[run] = end_ns - start_ns;
    }

    uint64_t median_total_ns = median_u64(results, (size_t)runs);
    double ns_per_switch = (double)median_total_ns / (double)iterations;

    printf("benchmark_iterations=%d benchmark_runs=%d\n", iterations, runs);
    printf("median_total_ns=%llu\n", (unsigned long long)median_total_ns);
    printf("median_ns_per_switch=%.2f\n", ns_per_switch);
    printf("median_us_per_switch=%.6f\n", ns_per_switch / 1000.0);

    free(results);
    fiber_fini(&f);
    return EXIT_SUCCESS;
}

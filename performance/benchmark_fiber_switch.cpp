#include <benchmark/benchmark.h>

#include <stdint.h>

#include "job_system.h"


static void yield_proc(fiber* fib, void* arg)
{
    (void)fib;

    volatile uint64_t* counter = 
        (volatile uint64_t*)arg;

    for (;;)
    {
        (*counter)++;
        fiber_yield();
    }
}



static void BM_FiberSwitch(benchmark::State& state)
{
    fiber f;

    volatile uint64_t switch_counter = 0;


    int res = fiber_init(
        &f,
        1024,
        yield_proc,
        (void*)&switch_counter
    );


    if (res != __FIBER_ERR_OK)
    {
        state.SkipWithError("fiber_init failed");
        return;
    }


    // Warmup
    res = fiber_switch(&f);

    if (res != __FIBER_ERR_OK)
    {
        state.SkipWithError("fiber warmup failed");
        fiber_fini(&f);
        return;
    }



    for (auto _ : state)
    {
        res = fiber_switch(&f);

        if (res != __FIBER_ERR_OK)
        {
            state.SkipWithError("fiber_switch failed");
            break;
        }
    }


    fiber_fini(&f);



    // One iteration = one switch
    state.SetItemsProcessed(
        state.iterations()
    );


    state.counters["Switches"] =
        benchmark::Counter(
            state.iterations(),
            benchmark::Counter::kIsRate
        );
}



BENCHMARK(BM_FiberSwitch)
    ->Iterations(100000);


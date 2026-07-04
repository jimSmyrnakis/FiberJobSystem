# FiberJobSystem

A lightweight, high-performance fiber/coroutine library for Linux x86-64 and x86 architectures. Fibers are lightweight execution contexts that can be switched manually, enabling efficient task scheduling and concurrent execution patterns.

## Features

- **Lightweight context switching**: Direct assembly-level fiber context switching with minimal overhead
- **Thread-local fiber support**: Each thread maintains its own fiber context
- **Stack management**: Automatic stack allocation and protection with guard pages
- **Reset and reuse**: Finished fibers can be reset and reused without re-initialization
- **Yield/Resume semantics**: Fibers can yield control and be resumed later
- **Comprehensive testing**: Integration tests with GoogleTest framework and full code coverage reporting

## Architecture

```
FiberJobSystem/
├── src/                    # Core implementation
│   ├── fiber.c           # Main fiber API implementation
│   ├── fiber.h           # Public fiber interface
│   ├── fiber_context.c   # Low-level context switching
│   ├── fiber_context.h   # Context structures
│   ├── arch.c            # Architecture-specific initialization
│   ├── arch.h            # Architecture definitions
│   ├── switch_direct_x64.asm  # x86-64 context switch
│   ├── switch_direct_x86.asm  # x86 context switch
│   └── ...
├── inc/                    # Generated public headers (created by build)
├── lib/                    # Build output libraries
├── obj/                    # Build output object files
├── tests/                  # Test suite
│   ├── Makefile          # Test build configuration
│   ├── integration/      # GoogleTest-based integration tests
│   └── coverage/         # Generated coverage reports
├── Makefile              # Main build configuration
├── init.sh              # Dependency installation script
└── README.md            # This file
```

## Prerequisites

### Automatic Setup
For Ubuntu/Debian:
```bash
bash init.sh
```

### Manual Setup
- **Build tools**: `gcc`, `g++`, `make`, `cmake`
- **Assembler**: `nasm`
- **Testing**: `libgtest-dev`
- **Coverage**: `lcov`, `genhtml`

## Building the Library

### Basic Build
```bash
cd FiberJobSystem
make
```

This will:
1. Generate public headers in `inc/` from `src/`
2. Compile C sources with coverage instrumentation
3. Assemble architecture-specific context switch code
4. Create static library: `lib/LinuxX64/Debug/libjob_system.a`

### Clean Build
```bash
make clean
make
```

## Running Tests

### Run All Tests (build + test + coverage)
```bash
cd tests
make
```

This will:
1. Build an instrumented version of the library
2. Compile the GoogleTest test suite
3. Execute all integration tests
4. Generate a coverage report at `tests/coverage/index.html`

### Run Tests Only
```bash
cd tests
make run
```

### Generate Coverage Report
```bash
cd tests
make coverage
```

### View Coverage
Open `tests/coverage/index.html` in a browser to see detailed per-file coverage statistics.

## API Overview

### Core Functions

```c
// Initialize a fiber
int fiber_init(fiber* fib, uint32_t stack_size, fiber_proc routine, void* arg);

// Reset a finished fiber with a new routine
int fiber_reset(fiber* fib, fiber_proc routine, void* arg);

// Finalize a fiber (free resources)
int fiber_fini(fiber* fib);

// Switch execution to a fiber
int fiber_switch(fiber* target);

// Yield to thread context (equivalent to fiber_switch(NULL))
#define fiber_yield() fiber_switch(NULL)

// Get current fiber
fiber* fiber_current(void);

// Get fiber ID
uint32_t fiber_get_id(fiber* fib);

// Get fiber state
fiber_state fiber_get_state(fiber* fib);
```

### Fiber States

- `FIBER_READY`: Initialized and ready to run
- `FIBER_RUNNING`: Currently executing
- `FIBER_FINISHED`: Execution completed

### Error Codes

- `__FIBER_ERR_OK`: Success
- `__FIBER_ERR_BARG`: Bad argument (NULL pointer or invalid value)
- `__FIBER_ERR_INVLD`: Invalid operation for current state
- `__FIBER_ERR_TSSS`: Stack size too small (minimum 1KB)
- `__FIBER_ERR_PSUN`: Page size unknown
- `__FIBER_ERR_PMFL`: Paging operation failed

## Example Usage

```c
#include "inc/job_system.h"
#include <stdio.h>

void my_fiber_routine(fiber* fib, void* arg) {
    int* counter = (int*)arg;
    printf("Fiber running, counter: %d\n", *counter);
    (*counter)++;
}

int main() {
    fiber f;
    int counter = 0;
    
    // Initialize fiber
    fiber_init(&f, 8192, my_fiber_routine, &counter);
    
    // Run fiber
    fiber_switch(&f);
    
    // Finalize
    fiber_fini(&f);
    
    return 0;
}
```

## Platform Support

- **x86-64**: Primary platform, fully supported
- **x86**: Legacy support, alternative assembly implementation
- **OS**: Linux (tested on Ubuntu 24.04 LTS)

## Contributing

The project is at its first steps . Contributing is not yet possible

## License

See LICENSE file in the project root.

## Notes

- The fiber implementation uses Thread-Local Storage (TLS) to maintain per-thread state
- Each thread has its own implicit "thread fiber" representing the normal thread execution context
- Fibers cannot be safely switched between threads
- Guard pages protect against stack overflow but do not catch all memory violations

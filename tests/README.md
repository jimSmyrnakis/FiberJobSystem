This `tests` folder contains integration tests for the FiberJobSystem.

Usage:

Install prerequisites (Ubuntu/Debian):

```bash
sudo apt update
sudo apt install -y build-essential libcriterion-dev lcov genhtml
```

Run the integration tests and generate a coverage report:

```bash
cd tests
make
```

- The instrumented library is built via `make -C .. debug` with coverage flags.
- The integration test binary is `tests/bin/integration_tests`.
- Coverage HTML report is in `tests/coverage/index.html`.


ROOT := ..
CC := gcc
CXX := g++
MAKE := make

# Coverage-enabled flags for building library and tests
COVERAGE_CFLAGS := -Wall -Wextra -g -O0 -fprofile-arcs -ftest-coverage -I$(ROOT)/inc
COVERAGE_CXXFLAGS := -Wall -Wextra -g -O0 -fprofile-arcs -ftest-coverage -I$(ROOT)/inc
COVERAGE_LDFLAGS := -fprofile-arcs -ftest-coverage

LIB := $(ROOT)/lib/LinuxX64/Debug/libjob_system.a

GTEST_BIN := bin/fiber_gtests
GTEST_SRCS := integration/test_fiber_gtest.cpp

.PHONY: all build-lib build-tests run coverage clean

all: build-lib build-tests run coverage

build-lib:
	$(MAKE) -C $(ROOT) clean
	$(MAKE) -C $(ROOT) debug DEBUG_CFLAGS="$(COVERAGE_CFLAGS)"

build-tests: $(GTEST_BIN)

$(GTEST_BIN): $(GTEST_SRCS) build-lib | bin
	@echo "Compiling GoogleTest integration suite..."
	$(CXX) $(COVERAGE_CXXFLAGS) $(COVERAGE_LDFLAGS) $(GTEST_SRCS) $(LIB) -lgtest -lgtest_main -pthread -o $@

bin:
	mkdir -p bin

run: build-lib $(GTEST_BIN)
	@echo "Running GoogleTest integration suite..."
	./$(GTEST_BIN)

coverage: run
	@echo "Collecting coverage with lcov..."
	lcov --capture --directory $(ROOT)/obj/LinuxX64/Debug --output-file coverage.info \
		--include '*/src/*' --exclude '*/tests/*' --exclude '*/usr/*' || true
	lcov --remove coverage.info '*/tests/*' '/usr/*' --output-file coverage.info || true
	genhtml coverage.info --output-directory coverage || true
	@echo "Coverage report: tests/coverage/index.html"

clean:
	rm -rf bin coverage coverage.info
	find $(ROOT) -name '*.gcda' -delete || true
	find $(ROOT) -name '*.gcno' -delete || true
	find $(ROOT) -name '*.gcov' -delete || true

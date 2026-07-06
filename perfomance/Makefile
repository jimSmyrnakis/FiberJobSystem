CC := gcc
CFLAGS := -Wall -Wextra -O2 -I../inc
LIB := ../lib/LinuxX64/Release/libjob_system.a

SRCS := $(wildcard *.c)
BINS := $(SRCS:.c=)

.PHONY: all clean run-all
all: $(LIB) $(BINS)

$(LIB):
	$(MAKE) -C .. release

%: %.c $(LIB)
	$(CC) $(CFLAGS) $< $(LIB) -o $@

show_csv.py: show_csv.py
	@echo "Python script, no build needed"

run-all: $(BINS)
	@echo "Running all executables in $(CURDIR)"
	@find . -maxdepth 1 -type f -perm /111 | sort | while read -r exe; do \
		if [ "$$exe" != "./show_csv.py" ]; then \
			printf "\n=== Running %s ===\n" "$$exe"; \
			./"$${exe#./}"; \
		fi; \
	done

clean:
	rm -f $(BINS) *.csv

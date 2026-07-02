

CC      := gcc
CFLAGS  := -I../inc -Wall -Wextra -g
LDFLAGS := -L../lib/LinuxX64/Debug
LDLIBS  := -ldl -ljob_system

SRCS := $(wildcard *.c)
EXES := $(SRCS:.c=)

all: $(EXES)

%: %.c
	$(CC) $(CFLAGS) $< $(LDFLAGS) $(LDLIBS) -o $@

run: $(EXES)
	@for t in $(EXES); do \
		echo "===== Running $$t ====="; \
		./$$t; \
	done

clean:
	rm -f $(EXES)

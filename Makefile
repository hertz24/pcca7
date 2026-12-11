CC := gcc
CFLAGS := -Wall -Wextra -O3 -I/usr/local/include -march=native
LDFLAGS := -lflint

ARCH := $(shell uname -m)
ifeq ($(ARCH),x86_64)
	CFLAGS += -mavx2
	ifeq ($(shell grep -q '\<avx512' /proc/cpuinfo && echo yes),yes)
		CFLAGS += -mavx512f
	endif
else ifeq ($(ARCH),aarch64)
	CFLAGS += -march=armv8-a+simd
endif

SRCDIR := src
OBJDIR := obj
TARGET := pcca7

SRCS := $(shell find $(SRCDIR) -name "*.c")
OBJS := $(patsubst $(SRCDIR)/%.c,$(OBJDIR)/%.o,$(SRCS))
COREOBJS := $(filter-out $(OBJDIR)/main.o,$(OBJS))

TESTSRCS := tests/test_prime.c tests/test_param.c tests/test_shoup.c tests/test_equality.c tests/test_options.c
TESTOBJS := $(patsubst tests/%.c,tests/obj/%,$(TESTSRCS))

.PHONY: build doc check run clean

build:
	docker build -t pcca7 .

doc:
	mkdir -p docs
	docker run --rm -v $(PWD)/docs:/home/appuser/docs pcca7 make doc-local

check:
	docker run --rm pcca7 make check-local

run:
	mkdir -p graphs
	docker run --rm -v $(PWD)/graphs:/home/appuser/graphs pcca7 make run-local ARGS="$(ARGS)"

clean:
	rm -rf docs
	rm -rf graphs

doc-local:
	doxygen Doxyfile

check-local: $(TESTOBJS)
	@failed=0; \
	for test in $(TESTOBJS); do \
		./$$test || failed=1; \
	done; \
	exit $$failed

run-local: all-local
	./$(TARGET) $(ARGS)

all-local: $(TARGET)
$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)
$(OBJDIR)/%.o: $(SRCDIR)/%.c
	mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

tests/obj/%: tests/%.c $(COREOBJS)
	mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I$(SRCDIR) -o $@ $< $(COREOBJS) $(LDFLAGS)

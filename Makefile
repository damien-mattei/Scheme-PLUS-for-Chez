# Scheme+ for Chez Scheme
#
# make       : compiles the libraries of Scheme+ (Scheme+/*.scm and the root Scheme+.scm , the library (Scheme+)) and
#              those of the parsers (SRFI-105/*.scm , SRFI-110/kernel.scm) into lib/ , each after the libraries it
#              imports (lib/deps.mk , written by tools/deps.ss from the imports) , then the parsers
#              curly-infix2prefix4chez.so (SRFI 105 , run by the script curly-infix2prefix4chez) and
#              sweet-infix2prefix4chez.so (SRFI 110 , the sweet-expressions , run by the script sweet-infix2prefix4chez)
# make test  : the tests (tests/run-tests.sh) : each test converted , then run by scheme --script ; then the test suite
#              of the sweet-expression reader
# make test-compiled , make test-O3 : the same , each test compiled by compile-program at optimize-level 2 (the default)
#              or 3 (without the checks of the types) and run by scheme --program
# make examples : converts and compiles the examples (examples/Makefile)
# make clean : removes lib/ and the compiled parsers
#
# A program in Scheme+ is converted by the parser , then run with the compiled libraries of lib/ :
#   ./curly-infix2prefix4chez program+.scm > program.scm   (./sweet-infix2prefix4chez program-sweet+.scm > program.scm)
#   scheme --libdirs .::lib --program program.scm   (or --script)
#
# SCHEME is the Chez Scheme to use , version 10 or later (make SCHEME=/path/to/bin/scheme) : by default the one of the
# previous make (written in lib/scheme) , else scheme. make writes its full path in lib/scheme , where the scripts of
# the parsers , of the tests and of the examples find it (the objects of lib/ can only be loaded by the Chez Scheme that
# compiled them : a scheme of an older version first in the PATH , as the Chez Scheme 9.5 of a distribution , would fail
# with « incompatible fasl-object version ») ; another Chez Scheme given by SCHEME compiles all again.

LIB = lib
SCHEME ?= $(or $(shell cat $(LIB)/scheme 2>/dev/null),scheme)

# the version of SCHEME , checked (except for make clean)
ifneq ($(MAKECMDGOALS),clean)
ifneq ($(shell v=$$($(SCHEME) --version 2>&1) && [ "$${v%%.*}" -ge 10 ] 2>/dev/null && echo ok),ok)
$(error Scheme+ for Chez needs Chez Scheme 10 or later : '$(SCHEME) --version' gives '$(shell $(SCHEME) --version 2>&1)' ; give the path of a Chez Scheme 10 : make SCHEME=/path/to/bin/scheme)
endif
endif

# the libraries of Scheme+ , from the leaves to the root (the deprecated def+ , lambda-x and rec+ are not in (Scheme+) ,
# make lib/Scheme+/def+.so compiles one of them)
ORDER = chez-compat match srfi-9 while-do when-unless syntax square-and-cubic-root source-locations slice \
	set-values-plus return replace recursive-apply not-equal multiply modulo map-nested little-greater-or-equal \
	list int insert increment flonum-fixnum factorial exponentiation exponential disjunction defvar declare \
	conjunction condx block bitwise atom alternating-parameters overload infix lambda+ def-function range \
	operators-list for-next-step if-parser superscript program-type operators array if-then-else type \
	superscript-parser plus-minus-parser parser-declarations n-arity infix-prefix infix-prefix-postfix \
	in-equalities pratt-infix-parser infix-with-precedence-to-prefix parse-square-brackets nfx care-of-quotes \
	bracket-apply repeat-until defun def def-nfx assignment

LIBRARIES = $(patsubst %,$(LIB)/Scheme+/%.so,$(ORDER))

# the libraries of the parser (SRFI 105) , in the order of their dependencies
PARSER_ORDER = scheme-types racket-types loops SRFI-105-curly-infix annot+ parser-common

PARSER_LIBRARIES = $(patsubst %,$(LIB)/SRFI-105/%.so,$(PARSER_ORDER))

PARSER = curly-infix2prefix4chez.so

# the reader of SRFI 110 (sweet-expressions) and its parser
SWEET_LIBRARIES = $(LIB)/SRFI-110/kernel.so

SWEET_PARSER = sweet-infix2prefix4chez.so

all: $(LIB)/scheme $(LIBRARIES) $(LIB)/Scheme+.so $(PARSER_LIBRARIES) $(PARSER) $(SWEET_LIBRARIES) $(SWEET_PARSER)

$(LIB)/Scheme+/%.so: Scheme+/%.scm $(LIB)/scheme
	@mkdir -p $(LIB)/Scheme+
	$(SCHEME) -q --libdirs .::$(LIB) --script tools/compile-library.ss $< $@

$(LIB)/Scheme+.so: Scheme+.scm $(LIB)/scheme
	@mkdir -p $(LIB)
	$(SCHEME) -q --libdirs .::$(LIB) --script tools/compile-library.ss $< $@

$(LIB)/SRFI-105/%.so: SRFI-105/%.scm $(LIB)/scheme
	@mkdir -p $(LIB)/SRFI-105
	$(SCHEME) -q --libdirs .::$(LIB) --script tools/compile-library.ss $< $@

$(LIB)/SRFI-110/%.so: SRFI-110/%.scm $(LIB)/scheme
	@mkdir -p $(LIB)/SRFI-110
	$(SCHEME) -q --libdirs .::$(LIB) --script tools/compile-library.ss $< $@

$(PARSER): curly-infix2prefix4chez.scm $(LIB)/scheme $(LIB)/Scheme+.so $(PARSER_LIBRARIES)
	$(SCHEME) -q --libdirs .::$(LIB) --script tools/compile-program.ss $<

$(SWEET_PARSER): sweet-infix2prefix4chez.scm $(LIB)/scheme $(LIB)/Scheme+.so $(PARSER_LIBRARIES) $(SWEET_LIBRARIES)
	$(SCHEME) -q --libdirs .::$(LIB) --script tools/compile-program.ss $<

# the full path of SCHEME , rewritten only when it changes (then all is compiled again)
$(LIB)/scheme: FORCE
	@mkdir -p $(LIB)
	@p=$$(command -v $(SCHEME)) && p=$$(cd $$(dirname $$p) && pwd)/$$(basename $$p) && \
	  { [ "$$(cat $@ 2>/dev/null)" = "$$p" ] || echo "$$p" > $@ ; }

$(LIB)/deps.mk: Scheme+.scm $(wildcard Scheme+/*.scm) $(wildcard SRFI-105/*.scm) $(wildcard SRFI-110/*.scm) tools/deps.ss
	@mkdir -p $(LIB)
	$(SCHEME) -q --script tools/deps.ss $(LIB) Scheme+.scm $(wildcard Scheme+/*.scm) $(wildcard SRFI-105/*.scm) \
		$(wildcard SRFI-110/*.scm) > $@

include $(LIB)/deps.mk

test: all
	SCHEME=$(SCHEME) tests/run-tests.sh

test-compiled: all
	SCHEME=$(SCHEME) tests/run-tests.sh --compiled

test-O3: all
	SCHEME=$(SCHEME) tests/run-tests.sh --O3

examples: all
	$(MAKE) -C examples SCHEME=$(SCHEME)

clean:
	rm -rf $(LIB) $(PARSER) $(SWEET_PARSER)

FORCE:

.PHONY: all clean test test-compiled test-O3 examples FORCE

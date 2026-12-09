# Makefile of the examples of Scheme+ for Chez Scheme
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ (the files *-sweet+.scm ,
#        written in sweet-expressions (SRFI 110) , with sweet-infix2prefix4chez , the other ones with
#        curly-infix2prefix4chez) , then compiles the programs (compile-program , at optimize-level LEVEL) : each one in
#        output_files_directory/<name>+.so , with the libraries of this directory that it imports (matrix-by-vectors+ ,
#        compiled in output_files_directory/matrix-by-vectors+.so)
# make sssdyna        : runs the compiled program SssDyna (the subset sum problem)
# make sssdyna-script : runs it as a script (scheme --script)
# make sweet          : runs the compiled program example-sweet (written in sweet-expressions , SRFI 110)
# make sweet-script   : runs it as a script
# make retro          : runs the compiled program of the back propagation v3 (by vectors , translated from Scheme+ for
#                       Racket by the way of Guile , the library of matrices (matrix-by-vectors+) , a record , a fixed seed)
# make retro-script   : runs it as a script (the library (matrix-by-vectors+) compiled by make is loaded , else it is
#                       compiled in memory at each run)
# make clean
# make LEVEL=3 : compiles at optimize-level 3 (without the checks of the types : an argument of a wrong type is no longer
#                an error of Chez , the result is undefined)
# The libraries of Scheme+ for Chez must be compiled first (make) in the directory SCHEME_PLUS_FOR_CHEZ :
#   make SCHEME_PLUS_FOR_CHEZ=/path/to/Scheme+/for/Chez
# The benchmarks are in benchmarks/ (benchmarks/run-benchmarks.sh).

SHELL := /bin/bash

# the directory of Scheme+ for Chez , with its libraries compiled
SCHEME_PLUS_FOR_CHEZ = ..
SP := $(abspath $(SCHEME_PLUS_FOR_CHEZ))

# the Chez Scheme that compiled the libraries of Scheme+ (written by make in lib/scheme)
SCHEME ?= $(or $(shell cat $(SP)/lib/scheme 2>/dev/null),scheme)

# the optimize-level of the compiled programs (2 : the default of Chez , 3 : without the checks of the types)
LEVEL = 2

PARSER = $(SP)/curly-infix2prefix4chez
SWEET_PARSER = $(SP)/sweet-infix2prefix4chez

# sub directory where the converted files and the compiled programs and libraries are written
MODULE_DIRECTORY = output_files_directory

# the libraries of the directory (found by Chez in the file of their name) , then the ones of Scheme+
LIBDIRS = $(abspath $(MODULE_DIRECTORY)):$(SP)::$(SP)/lib

# the programs (the other Scheme+ files of the directory are libraries)
PROGRAMS = SssDyna+ example-sweet+ exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chez+
RETRO = exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chez+

SOURCES = $(wildcard *+.scm)
OBJECT = $(addprefix $(MODULE_DIRECTORY)/,$(SOURCES))
COMPILED = $(addprefix $(MODULE_DIRECTORY)/,$(addsuffix .so,$(PROGRAMS)))

all: $(OBJECT) $(COMPILED)

$(MODULE_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(MODULE_DIRECTORY)/%-sweet+.scm: %-sweet+.scm $(SWEET_PARSER).so | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SWEET_PARSER) $< > $@

$(MODULE_DIRECTORY)/%+.scm: %+.scm $(PARSER).so | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

# a program , compiled with the libraries of the directory that it imports (compile-imported-libraries : a library is
# compiled again when its source is newer) ; in script mode an error stops Chez with a non-zero status
$(MODULE_DIRECTORY)/%+.so: $(MODULE_DIRECTORY)/%+.scm $(OBJECT)
	@echo COMPILING $< :
	echo '(parameterize ((optimize-level $(LEVEL)) (compile-imported-libraries #t)) (compile-program "$<"))' \
	  > $(MODULE_DIRECTORY)/compile.ss
	$(SCHEME) -q --libdirs "$(LIBDIRS)" --script $(MODULE_DIRECTORY)/compile.ss
	rm -f $(MODULE_DIRECTORY)/compile.ss

sssdyna: $(MODULE_DIRECTORY)/SssDyna+.so
	$(SCHEME) --libdirs "$(LIBDIRS)" --program $<

sssdyna-script: $(MODULE_DIRECTORY)/SssDyna+.scm
	$(SCHEME) --libdirs "$(LIBDIRS)" --script $<

sweet: $(MODULE_DIRECTORY)/example-sweet+.so
	$(SCHEME) --libdirs "$(LIBDIRS)" --program $<

sweet-script: $(MODULE_DIRECTORY)/example-sweet+.scm
	$(SCHEME) --libdirs "$(LIBDIRS)" --script $<

retro: $(MODULE_DIRECTORY)/$(RETRO).so
	$(SCHEME) --libdirs "$(LIBDIRS)" --program $<

retro-script: $(OBJECT)
	$(SCHEME) --libdirs "$(LIBDIRS)" --script $(MODULE_DIRECTORY)/$(RETRO).scm

clean:
	rm -rf $(MODULE_DIRECTORY)

.PHONY: all clean sssdyna sssdyna-script sweet sweet-script retro retro-script

#!/bin/bash
# run-tests.sh : the tests of Scheme+ for Chez
# each tests/<name>+.scm (Scheme+) is converted by curly-infix2prefix4chez (sweet-infix2prefix4chez for the files
# <name>-sweet+.scm , written in sweet-expressions) , then run by scheme --script (default) or compiled by
# compile-program and run by scheme --program (--compiled : optimize-level 2 , the default of Chez ; --O3 :
# optimize-level 3 , without the checks of the types) ; the failed checks are printed (tests/rackunit.scm) , then the
# counts of each test. Then the test suite of the sweet-expression reader (run-sweet-testsuite.ss) when all the tests
# are run.
# The libraries must be built before (make in the directory of Scheme+ for Chez).
# Usage : tests/run-tests.sh [--compiled | --O3] [name ...]   (default : all the tests)
# SCHEME : the Chez Scheme to use (by default the one that compiled the libraries , written by make in lib/scheme)
R=$(cd "$(dirname "$0")/.." && pwd)
SCHEME=${SCHEME:-$(cat "$R/lib/scheme" 2>/dev/null || echo scheme)}
export SCHEME
mode=script
level=2
while true; do
  case "$1" in
    --compiled) mode=compiled; level=2; shift ;;
    --O3) mode=compiled; level=3; shift ;;
    *) break ;;
  esac
done
OUT=$(mktemp -d)
trap 'rm -rf $OUT' EXIT
LIBDIRS="$R::$R/lib"
# the library (tests rackunit) , compiled into lib/tests when its source is newer
if [ ! -f $R/lib/tests/rackunit.so ] || [ $R/tests/rackunit.scm -nt $R/lib/tests/rackunit.so ]; then
  mkdir -p $R/lib/tests
  "$SCHEME" -q --libdirs "$LIBDIRS" --script $R/tools/compile-library.ss $R/tests/rackunit.scm $R/lib/tests/rackunit.so > /dev/null || exit 1
fi
names="$*"
all=no
[ -z "$names" ] && all=yes && names=$(cd $R/tests && ls *+.scm | sed 's/+\.scm$//')
status=0
for n in $names; do
  case $n in *-sweet) parser=sweet-infix2prefix4chez ;; *) parser=curly-infix2prefix4chez ;; esac
  if ! $R/$parser $R/tests/$n+.scm > $OUT/$n.ss 2> $OUT/$n.err; then
    echo "$n : conversion failed" ; tail -5 $OUT/$n.err ; status=1 ; continue
  fi
  if [ $mode = compiled ]; then
    if ! (cd $OUT && echo "(parameterize ((optimize-level $level)) (compile-program \"$n.ss\"))" \
	    | "$SCHEME" -q --libdirs "$LIBDIRS" > $OUT/$n.comp 2>&1) || grep -q "^Exception" $OUT/$n.comp; then
      echo "$n : compilation failed" ; tail -15 $OUT/$n.comp ; status=1 ; continue
    fi
    (cd $R/tests && "$SCHEME" --libdirs "$LIBDIRS" --program $OUT/$n.so) || status=1
  else
    (cd $R/tests && "$SCHEME" --libdirs "$LIBDIRS" --script $OUT/$n.ss) || status=1
  fi
done
# the test suite of the sweet-expression reader (the Readable project) : the counts of its two modes
if [ $all = yes ]; then
  (cd $R && "$SCHEME" --libdirs "$LIBDIRS" --script tests/run-sweet-testsuite.ss 2>&1 | grep "tests ," ; exit ${PIPESTATUS[0]}) || status=1
fi
exit $status

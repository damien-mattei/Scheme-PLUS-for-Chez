#!/bin/bash
# run-benchmarks.sh : the benchmarks of Scheme+ for Chez (translated from examples/benchmarks of Scheme+ for Racket) :
# the four programs written five times (bench-scheme.ss , bench-scheme+.scm , bench-annotated+.scm , bench-infix+.scm ,
# bench-infix-annotated+.scm) , the files of Scheme+ converted by curly-infix2prefix4chez , each program compiled at
# each optimize-level and run ; a table of the times (the median of 7 cpu times in ms , bench-common.ss) by benchmark
# and version , and the check that all the versions give the same results.
# Usage : ./run-benchmarks.sh [level ...]   (default : 2 3) ; the libraries of Scheme+ must be compiled (make)
# To run on a machine at rest.
B=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$B/../.." && pwd)                 # the directory of Scheme+ for Chez
SCHEME=${SCHEME:-$(cat "$R/lib/scheme" 2>/dev/null || echo scheme)} # by default the one that compiled the libraries
export SCHEME
LEVELS=${*:-2 3}
T=$(mktemp -d)
trap 'rm -rf $T' EXIT
VERSIONS="bench-scheme.ss bench-scheme+.scm bench-annotated+.scm bench-infix+.scm bench-infix-annotated+.scm"
cp "$B/bench-common.ss" "$B/bench-scheme.ss" $T/
for v in $VERSIONS; do
  case $v in
    *+.scm) "$R/curly-infix2prefix4chez" "$B/$v" > "$T/${v%.scm}.ss" || { echo "$v : the conversion failed"; exit 1; } ;;
  esac
done
for level in $LEVELS; do
  rm -f $T/*.so
  (cd $T && echo "(parameterize ((optimize-level $level))
                    (compile-library \"bench-common.ss\")
                    $(for v in $VERSIONS; do echo "(compile-program \"${v%.s*}.ss\")"; done))" \
     | "$SCHEME" -q --libdirs "$T::$T:$R::$R/lib" > $T/compile.log 2>&1) || { cat $T/compile.log; exit 1; }
  for v in $VERSIONS; do
    (cd $T && "$SCHEME" --libdirs "$T::$T:$R::$R/lib" --program "${v%.s*}.so") >> $T/level-$level.txt || exit 1
  done
  echo "optimize-level $level (times in ms) :"
  awk -F' ; ' '
    { if (!($2 in seen)) { seen[$2] = 1; b[++nb] = $2 }
      if (!($1 in seenv)) { seenv[$1] = 1; v[++nv] = $1 }
      t[$2, $1] = $3 ; r[$2, $1] = $4 }
    END {
      for (i = 1; i <= nb; i++) {
        printf "  %s :\n", b[i]; same = "#t"
        for (j = 1; j <= nv; j++) { printf "    %-26s %6d\n", v[j], t[b[i], v[j]]; if (r[b[i], v[j]] != r[b[i], v[1]]) same = "#f" }
        printf "    same results : %s (%s)\n", same, r[b[i], v[1]]
      } }' $T/level-$level.txt
done

<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Chez Scheme<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Chez Scheme is almost identical to the one of Scheme+ for Racket ,
    see the <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Chez runs or compiles them , and the libraries of Scheme+ must be compiled).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The loops for , while and do ... while of Scheme+ are faster with the type annotation : in a region ANNOTATION-ON
the parser translates them into loops whose variables are arguments , as the do of R7RS , instead of variables modified
by an assignment at each turn. The program does not change. The new pragmas <b>LOOPS-OFF</b> and <b>LOOPS-ON</b> stop and
start this translation by region. The conditions and the limits are in <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>. The same translation
is in Scheme+ for Racket version 23.0.</p>

<h2><u>Version 22.0:</u></h2>
<p>The new declaration <code>(declare-literal op ...)</code> tells the parser of Scheme+ to leave <code>op</code> as it
is written in the rest of the file : <code>op</code> is no more an infix operator for it , because it belongs to the
syntax of an other macro (in Scheme+ for Racket , the <code>-&gt;</code> of <code>_fun</code> in its FFI). For example a
macro of the program whose syntax has the literal <code>-&gt;</code> : with <code>(declare-literal -&gt;)</code> ,
<code>(arrow -&gt; 5)</code> and <code>{r &lt;+ (arrow -&gt; 5)}</code> are kept as written , instead of being read
<code>(-&gt; arrow 5)</code>. The declaration concerns the guess of the infix expressions in <code>( )</code> and the
two parsers (Pratt and the old one) , also when the first element of the form is a procedure or a macro of the file ;
<code>{a -&gt; b}</code> stays <code>(-&gt; a b)</code> (the simple rule of SRFI 105) ; it holds only in the file where
it is written. The test <code>tests/test-declare-literal+.scm</code> (33 checks , run as a script and compiled at the optimize levels 2 and 3). The version 22.0 is the one of the five versions of
Scheme+ (Racket , Guile , Kawa , CHICKEN , Chez Scheme) , at the same level for <code>declare-literal</code>.</p>

<h2><u>Version 21.1.1:</u></h2>
<p>The first version of Scheme+ for Chez Scheme , at the level of
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">Scheme+ for CHICKEN</a> version
21.1.1 , of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Scheme+ for Kawa</a> version
21.1 , of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Scheme+ for Guile</a> version
21.0 and of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Scheme+ for Racket</a>
version 21.1 : the libraries of Scheme+ and the parser are translated from the Guile version , with the same features :
infix with operator precedence (Pratt parser) , chained comparisons that evaluate a middle operand once
({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with return , overloading , pragmas
CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF.</p>
<p>Chez Scheme has syntax-case , as Guile and Racket : the macros of Scheme+ are those of Guile , in R6RS libraries. A
return written in the template of another macro used in the body of def or lambda+ returns from it , as in Racket and
Guile : def , def-function and lambda+ bind return by fluid-let-syntax of Chez (Racket and Guile : syntax parameters) ;
out of def and lambda+ return is an error. As in Racket and Guile , def makes its continuation only when return (or
return-rec) is written in its body. for-each-in recognizes the in-range of Scheme+ at expansion time
(free-identifier=?).</p>
<p>The type annotation (ANNOTATION-ON) writes the operations of Chez on flonums and fixnums (fl+ , fx+ ...) , the same
names as Racket : see <a href="#type-annotation">The type annotation</a> below. The programs can also be written with the
sweet-expressions (SRFI 110) : see <a href="#sweet-expressions">Sweet-expressions</a> below.</p>

<h3>Requirements and build</h3>
<p>Chez Scheme 10 (developed and tested with Chez Scheme 10.4.1 , built from the sources of
<a href="https://github.com/cisco/ChezScheme" target="_blank">cisco/ChezScheme</a> , under <b>Linux</b>) , and nothing
else : the procedures of SRFI 1 , SRFI 69 (hash tables) , SRFI 25 (arrays) and the forms of Racket that Scheme+ uses
are given by its library (Scheme+ chez-compat) , and match by (Scheme+ match) (the portable match of Alex Shinn).</p>
<p><b>The libraries of Scheme+ must be compiled</b> : their macros use at expansion time the procedures of other
libraries. In the directory of Scheme+ for Chez :</p>
<pre>
make
</pre>
<p>compiles the libraries in the order of their dependencies , in the directory lib/ , then the parser
curly-infix2prefix4chez , the reader of SRFI 110 and the parser sweet-infix2prefix4chez (5 s). <b>make clean</b> removes
them. <b>The Chez Scheme to use</b> is given by SCHEME (<code>make SCHEME=/path/to/bin/scheme</code>) , else it is the
scheme of the PATH : make checks that its version is 10 or later (the Chez Scheme 9.5 of a Linux distribution can not be
used) , and writes its full path in lib/scheme : the scripts of the parsers , of the tests and of the examples use it ,
so the objects of lib/ are always loaded by the Chez Scheme that compiled them (another one fails with « incompatible
fasl-object version »). The next calls of make use it too ; another SCHEME compiles all again.</p>
<p>The libraries are then found by Chez with <code>--libdirs &lt;dir&gt;::&lt;dir&gt;/lib</code> , where &lt;dir&gt;
is the directory of Scheme+ for Chez (the sources in &lt;dir&gt; , the compiled libraries in &lt;dir&gt;/lib). Below ,
scheme is this Chez Scheme 10 (<code>$(cat &lt;dir&gt;/lib/scheme)</code>) : a Chez Scheme 9.5 , that has not all the
procedures of Chez Scheme 10 , stops on the sources of Scheme+ (« missing import for vector-copy! »).</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4chez</b> , then run by scheme --script or compiled by
compile-program :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4chez program+.scm &gt; program.scm
scheme --libdirs &lt;dir&gt;::&lt;dir&gt;/lib --script program.scm
echo '(compile-program "program.scm")' | scheme -q --libdirs &lt;dir&gt;::&lt;dir&gt;/lib
scheme --libdirs &lt;dir&gt;::&lt;dir&gt;/lib --program program.so
</pre>
<p>A program begins with <code>(import (chezscheme) (Scheme+))</code>. The options of the parser : <b>--verbose</b> ,
<b>--help</b>. The comments are not copied into the converted file. The parser gives the same code as the parser of
Racket (curly-infix2prefix4racket.rkt) , checked on the 45 programs of Scheme+ in curly infix of its tests , and on
their 20 programs with the type annotation , before the final pass of Chez :</p>
<ul>
<li><b>#!chezscheme</b> is written first : compile-program and the libraries are read by Chez in the mode #!r6rs , that
refuses the symbols |a b| , #:k ...</li>
<li><b>the imports</b> : Chez refuses two bindings for one name , the names given by the libraries of Scheme+ (define , if
, do , when , unless , break ...) are excluded from the other imports (<code>(except (chezscheme) if do ...)</code>) ,
except those of the same binding (fl+ , fx+ ...) ; the names that the program defines (a program or a library of R6RS can
not define a name that it imports , as trace or iota) and the imported names that it overloads are excluded too ;</li>
<li><b>the bodies</b> : an expression before a definition , in a body of procedure , is made a definition
(<code>(define scheme+-dummy-1 (begin expr (if #f #f)))</code>) ;</li>
<li>the literal vectors are quoted.</li>
</ul>
<p>Example :</p>
<pre>
(import (chezscheme) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a
fixnum , v[i] of a vector ... into the operations of Chez on flonums and fixnums (fl+ fl* fl- fl/ flsqrt flexp ... ,
fx+ fx* fxquotient fxmodulo ...) , that Racket also has (Racket CS runs on Chez) : the code is the one of Racket. A wrong
type is an error of Chez , as in Racket (<code>fl*: 3 is not a flonum</code>) , except at optimize-level 3 where Chez
removes the checks of the types : an argument of a wrong type is no longer an error , the result is undefined.</p>
<p>For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x)
  (fl+ 1.0 (fl* x (fl+ 2.0 (fl* x 3.0)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>. The test <code>tests/test-loops+.scm</code> (29 checks).</p>
<p>The times of the benchmarks of Scheme+ (examples/benchmarks , translated from Scheme+ for Racket ,
<b>examples/benchmarks/run-benchmarks.sh</b>) compiled by compile-program at optimize-level 2 , in ms (the median of 7
cpu times) , without the annotation and with it (prefix source / infix source) :</p>
<table>
<tr><th></th><th>flonums</th><th>product of matrices</th><th>fixnums (Syracuse)</th><th>trapezoids</th></tr>
<tr><td>Scheme (without Scheme+)</td><td>810</td><td>977</td><td>1003</td><td>335</td></tr>
<tr><td>Scheme+ without the annotation</td><td>819 / 881</td><td>1026 / 1606</td><td>987 / 1113</td><td>328 / 430</td></tr>
<tr><td>Scheme+ with the annotation</td><td>202 / 215</td><td>648 / 654</td><td>376 / 412</td><td>70 / 65</td></tr>
</table>
<p>The gains (1.5 to 5.2 times) are those of Racket. All the versions give the same results , the same as Racket. At
optimize-level 3 the times are almost the same : the operations fl and fx are already direct.</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Chez : SRFI-110/kernel.scm) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4chez , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4chez program-sweet+.scm &gt; program.scm
</pre>
<p>Example (examples/example-sweet+.scm) :</p>

<pre>
import (chezscheme) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(import (chezscheme) (Scheme+)) (define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code>.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line
changes the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI
105 , <code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of Chez. The
parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with
the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4chez.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of Chez and of (Scheme+).</li>
<li>The overloaded operator gets its original from the current binding of its name , from (chezscheme) for a name of
Chez , or from a library given by its name : <code>(overload-operator * (chezscheme) multiply-matrix-matrix (matrix?
matrix?))</code>.</li>
<li><b>error is the one of Chez</b> (R6RS) : its first argument names the procedure ,
<code>(error 'dim-matrix "not a matrix" M)</code> ; the form of Racket and Guile <code>(error "not a matrix" M)</code>
gives a warning of compile-program and another error.</li>
<li>Chez has no keywords (#:nbiter , #!key) : the examples name the arguments by quoted symbols
(<code>(make-ReseauRetroPropagation 'nbiter 5000 ...)</code>).</li>
<li>The records are those of R6RS (define-record-type with fields) ; equal? compares two records by eq? (Racket and
Guile : field by field for a transparent struct or a record).</li>
<li>The arrays of SRFI 25 (make-array , shape , array-ref ...) , that the square brackets read , are given by
(Scheme+).</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3>Rules of Chez Scheme</h3>
<ul>
<li><b>A library that overloads an operator excludes it from its imports</b> : the overload then defines a new binding ,
that the library can export and the programs import (instead of the one of Chez) :
<pre>
(library (matrix-by-vectors+)
  (export * · ...)
  (import (except (chezscheme) *)
          (except (Scheme+) ·))
  ...
  (overload-operator * (chezscheme) multiply-matrix-matrix (matrix-vect? matrix-vect?))
  (overload-operator * multiply-matrix-vector (matrix-vect? vector?))
  ...)
</pre>
The next overloads of a name add to its overloaded procedure , without assigning the name (an exported variable can not
be assigned in R6RS).</li>
<li><b>In a program , the overload of an imported name (as + , * or length) defines a new binding of the program</b> ,
as in Racket and Guile : the final pass of the parser excludes the name from the imports. The other + of the libraries
stay the + of Chez.</li>
<li><b>A compiled program</b> (compile-program , scheme --program) has one import , at its beginning , and can not
define a name twice nor assign a name never defined (« attempt to assign unbound identifier » , at compile time , as
Racket at expansion time) ; scheme --script accepts them (set! of a name never defined defines it).</li>
<li>datum-&gt;syntax needs an identifier as its first argument (not #f).</li>
<li><b>The generic + of Chez with more than two arguments</b> does not always add from the left : with
<code>(define (f x i) (+ x i 1.0))</code> , <code>(f 9007199254740992.0 -9007199254740993)</code> is 0.0 in Chez , 1.0 in
Racket and Guile , that compute (+ (+ x i) 1.0) (a flonum and an exact integer beyond 2⁵³) ; the annotated code (fl+ of
two flonums) gives the result of Racket.</li>
<li>The order of evaluation of the arguments of a call and of the inits of a let is not specified in Scheme , and Chez
evaluates them often from right to left : the readers of SRFI 105 and SRFI 110 read the characters of a port in a fixed
order (let* , not the arguments of a call).</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> (or tests/run-tests.sh) converts and runs by scheme --script the tests of Scheme+ for Guile ,
translated for Chez , tests/test-return+.scm (return and return-rec written in the template of another macro) ,
tests/test-defun+.scm (defun , the old name of def , with return) , the test written in sweet-expressions
tests/sweet-expressions-sweet+.scm (converted by sweet-infix2prefix4chez) , then the test suite of the sweet-expression
reader of the <a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a>
(tests/run-sweet-testsuite.ss , 455 tests : in the strict SRFI 105 mode 454 pass , the test 53 is a known difference of
the read of Chez , that reads \\ as the symbol \ ; one more test is not run , its expected result is not readable by
read ; in the mode of Scheme+ 447 pass , the 7 others are the curly brackets read as infix with precedence , as in Guile , Kawa and CHICKEN) ;
<b>make test-compiled</b> (tests/run-tests.sh --compiled) compiles each converted test by compile-program and runs it
with scheme --program , <b>make test-O3</b> (tests/run-tests.sh --O3) compiles it at optimize-level 3.
Chez has no SRFI 64 : the checks of rackunit are counted by the library (tests rackunit) of tests/rackunit.scm , each
failed check is displayed with its expected and actual values. 771 checks : 768 pass , in script mode and compiled ; the
3 others are the generic + of Chez with more than two arguments (see above). At optimize-level 3 , 757 pass : the 11 more
are checks of an error on a wrong type (fl* of an exact integer , a negative index of a vector , a division by the exact
0) , that Chez does not check at this level.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a>
, the libraries of Scheme+ compiled in the parent directory) , or by <b>make examples</b> in the directory of Scheme+ for
Chez : the converted files and the compiled programs and
libraries are in output_files_directory/. The programs are compiled at optimize-level 2 (<code>make LEVEL=3</code> : at
optimize-level 3 , without the checks of the types).</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b> (compiled) or <b>make sssdyna-script</b> (scheme --script).</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b> (compiled) or <b>make sweet-script</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chez%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chez+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket (by the way of
Guile) , with the library <a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors+)</a> (* and · overloaded for
the matrices , the square brackets of the matrices overloaded in the library and used by the program) and the type
annotation : the network is a record built by a procedure with named arguments (<code>(make-ReseauRetroPropagation 'nc
#(1 2 1) 'nbiter 5000 ...)</code>) , its methods are procedures , with a fixed seed : the results are the same at each
run. <b>make retro</b> (compiled) or <b>make retro-script</b>.</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>

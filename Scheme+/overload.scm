;; Translated from Scheme+ for Guile (overload.scm) for Chez Scheme , then edited by hand (hand-edited.txt) : the
;; original of a name without the module introspection of Guile (local import , free-identifier=?) , the next overloads
;; of a name add to its overloaded procedure without assigning the name (an exported variable can not be assigned) ,
;; (chezscheme) as the default library of the existing names (Guile : (guile)) , $ovrld-square-brackets-lst$ not
;; exported (R6RS : an exported variable can not be assigned).

;; overload.scm

;; Guile Scheme version

;; Damien Mattei

;; This file is part of Scheme+

;; Copyright 2021-2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


;; The overloading of operators and procedures , in Guile.
;;
;; The mechanism is the one of the previous versions of Scheme+ for Guile : the overloaded operator is a procedure
;; (a closure) that keeps the original operator , the program redefines the operator with it :
;;    (define + <the overloaded + , that falls back on the original +>)
;; There is no table indexed by the names of the operators and no definition introduced by a macro at the top level
;; (in Guile two expansions of a macro that introduce a top-level definition of the same name share one variable).
;; The overloads of an operator are kept with its closure : each overloaded operator has its own state (a record
;; found by the procedure itself , in a weak table).
;;
;; The interface is the one of Scheme+ for Racket (overload.rkt) :
;;   (overload-operator + (vector?) vector-append (vector? vector?)) ; 2 predicates : binary overload
;;   (overload-operator + string-append (string?))                   ; 1 predicate : n-ary overload
;;   (overload-unary-operator - vector-negate (vector?))              ; unary overload
;;   (overload-procedure length vector-length (vector?))             ; procedure : exact number of arguments
;;   (overload-operator proc (module name) funct (pred ...))         ; the original operator is taken from a module
;; The optional list of the return values ((vector?) above) is only read by the type annotation pass.
;; The first overload of a name defines the overloaded operator (its original is the current binding of the name ,
;; or the one of the given module) , the next ones add an overload.
;; A call tries , in order : the arithmetic operators (+ - * / · ×) with numbers only go straight to the original
;; operator ; the overloads with an exact number of arguments (binary , unary , procedures) , the most recent first ;
;; the n-ary overloads (all the arguments satisfy the predicate) ; for more than 2 arguments and an operator with
;; binary overloads , the left associativity : (op a b c) = (op (op a b) c) ; the original operator ; else an error.
;; The predicates must accept any value and answer #t or #f , never raise an error.
;;
;; The two steps macros of the old versions (define-overload-operator , overload-existing-operator ...) are kept for
;; compatibility.


#!chezscheme
(library (Scheme+ overload)

  (export
	overload-operator
	overload-unary-operator
	overload-procedure
	require-overload-operator
	require-overload-unary-operator
	require-overload-procedure
	define-overload-operator
	define-overloaded-operator
	define-overload-existing-operator
	define-overload-existing-operator-annot
	overload-existing-operator
	define-overload-n-ary-associative-operator
	define-overload-existing-n-ary-associative-operator
	define-overload-existing-n-ary-associative-operator-annot
	overload-n-ary-operator
	overload-existing-n-ary-operator
	define-overload-procedure
	define-overload-existing-procedure
	overload-existing-procedure
	overload-function
	define-overload-n-arity-operator
	define-overload-existing-n-arity-operator
	overload-n-arity-operator
	overload-existing-n-arity-operator
	overload-square-brackets
	require-overload-square-brackets
	find-getter-for-overloaded-square-brackets
	find-setter-for-overloaded-square-brackets
	overloaded?
	check-arguments)

  (import
	(except (chezscheme) case cond datum->syntax define-record-type do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat)
	(Scheme+ srfi-9))


;; ---------- the state of an overloaded operator or procedure

(define-record-type <overloaded>
  (make-overloaded name kind original exact n-ary)
  overloaded-state?
  (name overloaded-name) ; the symbol , for the messages
  (kind overloaded-kind) ; operator or procedure
  (original overloaded-original) ; the original procedure , or #f for a new one
  (exact overloaded-exact set-overloaded-exact!) ; list of (funct . predicates) , exact number of arguments
  (n-ary overloaded-n-ary set-overloaded-n-ary!)) ; list of (funct . predicate) , any number of arguments

;; the overloaded procedure -> its state
(define states (make-weak-key-hash-table))

(define (overloaded? p) (and (procedure? p) (hashq-ref states p) #t))

;; the arithmetic operators keep a fast path for numbers
(define arithmetic-names '(+ - * / · ×))

;; (check-arguments (list number? string?) '(3 "a")) -> #t : as many arguments as predicates , each one satisfies its
;; predicate
(define (check-arguments pred-list args)
  (and (= (length pred-list) (length args))
       (every (lambda (pred arg) (pred arg)) pred-list args)))

;; create the overloaded procedure of name (a symbol) , with original (a procedure or #f)
(define (make-overloaded-procedure name kind original)
  (define state (make-overloaded name kind original '() '()))
  (define fast? (and original (eq? kind 'operator) (memq name arithmetic-names) #t))
  (define (overloaded . args)
    (cond
     ((and fast? (every number? args)) (apply original args))
     ((any (lambda (entry) (and (check-arguments (cdr entry) args) entry))
	   (overloaded-exact state))
      => (lambda (entry) (apply (car entry) args)))
     ((and (pair? args)
	   (any (lambda (entry) (and (every (cdr entry) args) entry))
		(overloaded-n-ary state)))
      => (lambda (entry) (apply (car entry) args)))
     ((and (eq? kind 'operator)
	   (> (length args) 2)
	   (pair? (overloaded-exact state)))
      ;; left associativity : (op a b c ...) = (op (op a b) c ...)
      (apply overloaded (cons (overloaded (first args) (second args)) (cddr args))))
     (original (apply original args))
     (else (error 'overload
		  (format #f "failed because procedure ~a can not be applied to arguments list ~a" name args)))))
  (hashq-set! states overloaded state)
  overloaded)

;; the overloaded procedure of name : current if it is already one , else a new one that falls back on current
;; (a procedure , or #f when the name was not bound)
(define (overloaded-procedure-of current name kind)
  (if (overloaded? current)
      current
      (make-overloaded-procedure name kind current)))

;; add an overload to the overloaded procedure of name , made from current if needed , and return it
;; kind of overload : exact (binary , unary , procedure) or n-ary
(define (overload-add! current name kind overload-kind funct preds)
  (define p (overloaded-procedure-of current name kind))
  (define state (hashq-ref states p))
  (case overload-kind
    ((exact) (set-overloaded-exact! state (cons (cons funct preds) (overloaded-exact state))))
    ((n-ary) (set-overloaded-n-ary! state (cons (cons funct (car preds)) (overloaded-n-ary state))))
    (else (error 'overload "unknown kind of overload" overload-kind)))
  p)


;; ---------- expansion time : the original of the name

;; the names already overloaded in each module , at expansion time : the next overloads of a name refer to the
;; overloaded procedure already defined in the module
(meta begin
  ;; Chez : the identifiers already overloaded (the next overloads of a name refer to the overloaded procedure already
  ;; defined) ; an identifier of the same binding is free-identifier=? to one of them (Guile : a table by module name)
  (define overloaded-identifiers '())

  (define (note-overloaded! id)
    (set! overloaded-identifiers (cons id overloaded-identifiers)))

  (define (already-overloaded? id)
    (exists (lambda (o) (free-identifier=? o id)) overloaded-identifiers))

  ;; in (overload-operator proc x funct (pred ...)) , is x a library name rather than the list of return values ?
  ;; a library name is a list of symbols naming a library known by Chez , as (chezscheme) or (rnrs)
  (define (module-name? stx)
    (let ((d (syntax->datum stx)))
      (and (pair? d)
	   (list? d)
	   (for-all symbol? d)
	   (guard (c (#t #f)) (library-exports d) #t))))

  ;; the expression of the current procedure of the name proc-stx :
  ;; - the name itself when it is already overloaded (the next overloads add to it , even with a library given) ;
  ;; - the binding of the given library , by a local import : (let () (import (only library proc)) proc) (the name of
  ;;   the library and proc in the same context , here : the import binds proc in the context of the library name , a
  ;;   library name of the program would not import the proc of here : « missing import ») ;
  ;; - the binding of (chezscheme) , by a local import , when (chezscheme) exports the name : the program that
  ;;   overloads it does not import it (except) , and defines it ;
  ;; - else the value of the name if it has one , #f for a new name (the reference to a variable not yet defined
  ;;   raises an exception , in a safe mode of Chez)
  (define (current-expression proc-stx module-stx)
    (define sym (syntax->datum proc-stx))
    (cond ((already-overloaded? proc-stx) proc-stx)
	  (module-stx (with-syntax ((proc (datum->syntax #'here sym)) (module (datum->syntax #'here (syntax->datum module-stx))))
			#'(let () (import (only module proc)) proc)))
	  ((memq sym (library-exports '(chezscheme)))
	   (with-syntax ((proc (datum->syntax #'here sym)))
	     #'(let () (import (only (chezscheme) proc)) proc)))
	  (else (with-syntax ((proc proc-stx)) #'(guard (c (#t #f)) proc)))))

  ;; a definition of proc : (define proc expr) the first time , expr alone in a definition of a new name the next times
  ;; (Chez refuses two definitions of a name in a body or a program) : expr adds the overload to the overloaded
  ;; procedure of proc , in its state , and returns it ; proc is not assigned (a library can not export an assigned
  ;; variable , a program can not assign an imported one)
  (define (overload-definition proc-stx first? expr-stx)
    (with-syntax ((proc proc-stx) (expr expr-stx))
      (if first?
	  #'(define proc expr)
	  #'(define overload-dummy (begin expr (void))))))

  ;; (define proc (overload-add! <current> 'proc kind overload-kind funct (list pred ...)))
  (define (overload-expansion stx proc-stx module-stx kind overload-kind funct-stx preds-stx)
    (syntax-case preds-stx ()
      ((pred ...) #t)
      (_ (syntax-violation 'overload "expected a list of predicates" stx preds-stx)))
    (let ((first? (not (already-overloaded? proc-stx)))
	  (current (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind))
		    (overload-kind (datum->syntax proc-stx overload-kind))
		    (funct funct-stx) ((pred ...) preds-stx))
	(overload-definition proc-stx first?
			     #'(overload-add! current 'proc 'kind 'overload-kind funct (list pred ...))))))

  ;; the kind of an overload of an operator from its predicates : 1 predicate n-ary , 2 predicates binary
  (define (operator-overload-kind stx preds-stx)
    (syntax-case preds-stx ()
      ((pred) 'n-ary)
      ((pred1 pred2) 'exact)
      (_ (syntax-violation 'overload-operator
			   "expected 1 predicate (n-ary overload : all arguments of that type) or 2 predicates (binary overload)"
			   stx preds-stx))))

  ;; (define proc <the overloaded procedure , without overload yet>) : the first step of the old macros
  (define (definition-expansion proc-stx module-stx kind)
    (let ((first? (not (already-overloaded? proc-stx)))
	  (current (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind)))
	(overload-definition proc-stx first? #'(overloaded-procedure-of current 'proc 'kind))))))


;; ---------- the interface

;; (overload-operator proc funct (pred ...))
;; (overload-operator proc (ret-val ...) funct (pred ...))   ; list of the return values , for the annotation
;; (overload-operator proc module-name funct (pred ...))     ; the original operator is taken from module-name
;; (overload-operator proc module-name (ret-val ...) funct (pred ...))
(define-syntax overload-operator
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc funct preds)
       (overload-expansion stx #'proc #f 'operator (operator-overload-kind stx #'preds) #'funct #'preds))
      ((_ proc x funct preds)
       (overload-expansion stx #'proc (and (module-name? #'x) #'x) 'operator (operator-overload-kind stx #'preds)
			   #'funct #'preds))
      ((_ proc module-name (ret-val ...) funct preds)
       (overload-expansion stx #'proc #'module-name 'operator (operator-overload-kind stx #'preds) #'funct #'preds)))))

;; (overload-unary-operator - vector-negate (vector?)) : an overload of exactly one argument
(define-syntax overload-unary-operator
  (lambda (stx)
    (define (check preds-stx)
      (syntax-case preds-stx ()
	((pred) #t)
	(_ (syntax-violation 'overload-unary-operator "expected 1 predicate (the type of the single argument)"
			     stx preds-stx))))
    (syntax-case stx ()
      ((_ proc funct preds)
       (begin (check #'preds) (overload-expansion stx #'proc #f 'operator 'exact #'funct #'preds)))
      ((_ proc x funct preds)
       (begin (check #'preds)
	      (overload-expansion stx #'proc (and (module-name? #'x) #'x) 'operator 'exact #'funct #'preds)))
      ((_ proc module-name (ret-val ...) funct preds)
       (begin (check #'preds) (overload-expansion stx #'proc #'module-name 'operator 'exact #'funct #'preds))))))

;; (overload-procedure area area-square (number?)) : any number of predicates , exact match
(define-syntax overload-procedure
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc funct preds)
       (overload-expansion stx #'proc #f 'procedure 'exact #'funct #'preds))
      ((_ proc x funct preds)
       (overload-expansion stx #'proc (and (module-name? #'x) #'x) 'procedure 'exact #'funct #'preds))
      ((_ proc module-name (ret-val ...) funct preds)
       (overload-expansion stx #'proc #'module-name 'procedure 'exact #'funct #'preds)))))

;; the overloads made in an imported module , restated for the type annotation pass : nothing at run time
(define-syntax require-overload-operator
  (syntax-rules () ((_ . args) (if #f #f))))
(define-syntax require-overload-unary-operator
  (syntax-rules () ((_ . args) (if #f #f))))
(define-syntax require-overload-procedure
  (syntax-rules () ((_ . args) (if #f #f))))


;; ---------- the two steps macros of the old versions

(define-syntax define-overload-operator ; a new binary operator
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #f 'operator)))))

(define-syntax define-overload-n-ary-associative-operator ; a new n-ary operator
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #f 'operator)))))

(define-syntax define-overloaded-operator ; an operator , existing or not
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #f 'operator))
      ((_ proc module-name) (definition-expansion #'proc #'module-name 'operator)))))

(define-syntax define-overload-existing-operator
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #'(chezscheme) 'operator))
      ((_ proc module-name) (definition-expansion #'proc #'module-name 'operator)))))

(define-syntax define-overload-existing-n-ary-associative-operator
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #'(chezscheme) 'operator))
      ((_ proc module-name) (definition-expansion #'proc #'module-name 'operator)))))

;; the *-annot macros also define orig-proc , the original operator , under the name given
(define-syntax define-overload-existing-operator-annot
  (syntax-rules ()
    ((_ proc orig-proc) (define-overload-existing-operator-annot proc orig-proc (chezscheme)))
    ((_ proc orig-proc module-name)
     (begin
       (define orig-proc (@ module-name proc))
       (define-overload-existing-operator proc module-name)))))

(define-syntax define-overload-existing-n-ary-associative-operator-annot
  (syntax-rules ()
    ((_ proc orig-proc) (define-overload-existing-n-ary-associative-operator-annot proc orig-proc (chezscheme)))
    ((_ proc orig-proc module-name)
     (begin
       (define orig-proc (@ module-name proc))
       (define-overload-existing-n-ary-associative-operator proc module-name)))))

;; the second step : add an overload to an operator defined by the first step
(define-syntax overload-existing-operator ; binary : exact number of arguments
  (syntax-rules ()
    ((_ proc funct (pred ...)) (overload-add! proc 'proc 'operator 'exact funct (list pred ...)))
    ((_ proc (ret-val ...) funct (pred ...)) (overload-existing-operator proc funct (pred ...)))))

(define-syntax overload-n-ary-operator ; n-ary : all the arguments satisfy the predicate
  (syntax-rules ()
    ((_ proc funct (pred ...)) (overload-add! proc 'proc 'operator 'n-ary funct (list pred ...)))
    ((_ proc (ret-val ...) funct (pred ...)) (overload-n-ary-operator proc funct (pred ...)))))

(define-syntax overload-existing-n-ary-operator
  (syntax-rules ()
    ((_ proc funct (pred ...)) (overload-add! proc 'proc 'operator 'n-ary funct (list pred ...)))
    ((_ proc (ret-val ...) funct (pred ...)) (overload-existing-n-ary-operator proc funct (pred ...)))))


;; ---------- the names of the previous versions of Scheme+ for Guile

(define-syntax define-overload-procedure ; a new procedure
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #f 'procedure)))))

(define-syntax define-overload-existing-procedure ; an existing procedure (of (guile) by default)
  (lambda (stx)
    (syntax-case stx ()
      ((_ proc) (definition-expansion #'proc #'(chezscheme) 'procedure))
      ((_ proc module-name) (definition-expansion #'proc #'module-name 'procedure)))))

(define-syntax overload-existing-procedure
  (syntax-rules ()
    ((_ proc funct (pred ...)) (overload-add! proc 'proc 'procedure 'exact funct (list pred ...)))))

;; (overload-function (proc (arg pred) ...) body ...) : an overload written as a lambda
(define-syntax overload-function
  (syntax-rules ()
    ((_ (proc (arg pred) ...) body ...)
     (overload-add! proc 'proc 'procedure 'exact (lambda (arg ...) body ...) (list pred ...)))))

(define-syntax define-overload-n-arity-operator
  (syntax-rules () ((_ . args) (define-overload-n-ary-associative-operator . args))))
(define-syntax define-overload-existing-n-arity-operator
  (syntax-rules () ((_ . args) (define-overload-existing-n-ary-associative-operator . args))))
(define-syntax overload-n-arity-operator
  (syntax-rules () ((_ . args) (overload-n-ary-operator . args))))
(define-syntax overload-existing-n-arity-operator
  (syntax-rules () ((_ . args) (overload-existing-n-ary-operator . args))))


;; ---------- the square brackets : T[i ...] for a type of the program (as in Scheme+ for Racket)

(define $ovrld-square-brackets-lst$ '()) ; list of ((pred ...) (getter . setter))

(define-syntax overload-square-brackets
  (syntax-rules ()
    ;; with the list of the return values of the getter , for the type annotation pass (ignored here) :
    ;; (overload-square-brackets (flonum?) matrix-vect-ref matrix-vect-set! (matrix-vect? number? number?))
    ((_ (ret-val ...) getter setter (pred-arg pred-arg1 ...))
     (overload-square-brackets getter setter (pred-arg pred-arg1 ...)))
    ((_ getter setter (pred-arg pred-arg1 ...)) ; getter setter and list of predicate to check the arguments
     (modify-$ovrld-square-brackets-lst$ (list (list pred-arg pred-arg1 ...)
					       (cons getter setter))))))

(define-syntax require-overload-square-brackets
  (syntax-rules () ((_ . args) (if #f #f))))

(define (modify-$ovrld-square-brackets-lst$ arg)
  (set! $ovrld-square-brackets-lst$ (cons arg $ovrld-square-brackets-lst$)))

;; the (getter . setter) whose predicates match the arguments (the container and the indexes)
(define (find-getter-and-setter-for-overloaded-square-brackets args-lst)
  (or (any (lambda (pred-proc-list)
	     (and (check-arguments (car pred-proc-list) args-lst)
		  (cadr pred-proc-list)))
	   $ovrld-square-brackets-lst$)
      (error '$bracket-apply$
	     (format #f "no matching found in $ovrld-square-brackets-lst$ : failed with those arguments list ~a" args-lst))))

(define (find-getter-for-overloaded-square-brackets args-lst)
  (car (find-getter-and-setter-for-overloaded-square-brackets args-lst)))

(define (find-setter-for-overloaded-square-brackets args-lst)
  (cdr (find-getter-and-setter-for-overloaded-square-brackets args-lst)))

) ; end library

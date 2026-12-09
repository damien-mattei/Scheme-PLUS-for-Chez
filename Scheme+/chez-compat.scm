;; chez-compat.scm
;; Chez Scheme version (Chez Scheme 10)
;; The libraries of Scheme+ for Chez are translated from Scheme+ for Guile , itself translated from Scheme+ for Racket.
;; This library gives them the forms and procedures of racket/base , of Guile and of SRFI 1 , 13 and 69 they use and
;; that Chez does not have , or has with another meaning :
;;
;; - when , unless , cond , case and do with internal definitions in their bodies (as in Racket and Guile : Chez refuses
;;   a define in their bodies) ; case compares with equal? , as in Racket ;
;; - error with the arguments of R7RS and Guile , (error "message" irritant ...) , and of Racket , (error 'who "message"
;;   v ...) : the error of Chez is (error who message irritant ...) ;
;; - string-copy , string-copy! , vector-copy and vector-copy! with the arguments of R7RS : start and end optional ,
;;   (string-copy! to at from [start [end]]) ; Chez has (string-copy! from from-start to to-start count) ;
;; - with-syntax of Racket : a value that is not a syntax object is converted with datum->syntax (Chez , as Guile ,
;;   refuses a raw symbol in the output of a macro) ; syntax? , syntax-e , syntax->list (#f when not a list) and
;;   raise-syntax-error of Racket ; datum->syntax with any syntax object as context (Chez wants an identifier) ;
;; - substring with end optional (Racket , Guile) ;
;; - the hash tables of Racket (make-hash , hash-ref with a default that can be a procedure , hash-set! ...) , of Guile
;;   (hashq-ref , hashq-set! , make-weak-key-hash-table) and of SRFI 69 (make-hash-table , hash-table? ,
;;   hash-table-ref ...) , on the hashtables of Chez : hash-table? is true for all of them (the hash-table? of Chez only
;;   for the eq? tables) ;
;; - foldl of Racket (the procedure receives the elements then the accumulator) , for/fold , first ... fifth , last ,
;;   rest , and the procedures of SRFI 1 and 13 used by Scheme+ ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) and raise-exception of Guile ;
;; - procedure-name of Guile , from the inspector of Chez ;
;; - the keywords of Racket and Guile (#:k) read by the reader of Scheme+ : string->keyword , keyword? ,
;;   keyword->string ; Chez has no keywords (its reader reads #:k as a gensym) : a keyword is a record written #:k ;
;; - the arrays of SRFI 25 : shape , make-array , array? , array-rank , array-start , array-end , array-ref and
;;   array-set! , the indexes given one by one or in a vector ;
;; - λ and define-syntax-rule (in Racket and Guile , not in Chez).
;;
;; Chez has already (not given here) : add1 , sub1 , void , rec , format (a string as first argument : it returns a
;; string) , printf , fprintf , andmap , ormap , cons* , list* , filter , remq , iota , list-head , last-pair , the flonum and
;; fixnum operations with the names of Racket (fl+ , fx+ , fxquotient ...) , logand , ash , getenv , let-values ,
;; pretty-print , call/1cc.

;; Copyright 2026 Damien MATTEI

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


#!chezscheme
(library (Scheme+ chez-compat)

  (export when unless cond case do
	  error
	  string-copy string-copy! vector-copy vector-copy! substring
	  with-syntax syntax? syntax-e syntax->list raise-syntax-error datum->syntax
	  make-hash hash? hash-ref hash-set! hash-has-key? hash-keys hashq-ref hashq-set! make-weak-key-hash-table
	  make-hash-table hash-table? hash-table-ref hash-table-ref/default hash-table-set! hash-table-delete!
	  hash-table-exists? hash-table-update! hash-table-update!/default hash-table-walk hash-table->alist
	  hash-table-keys hash-table-values hash-table-count
	  foldl for/fold first second third fourth fifth last rest empty empty? and-map
	  any every append-map map-in-order delete-duplicates take take-while drop span
	  string-index string-contains string-contains-ci string-prefix? string-suffix? string-null? string-map
	  displayln eprintf open-output-nowhere void? bytes? exact-integer? arithmetic-shift ->fl fx->fl
	  with-handlers exn:fail? exn-message raise-exception
	  procedure-name
	  port-next-location register-port-text! raise-read-error raise-read-eof-error
	  force-output list->u8vector
	  shape make-array array? array-rank array-start array-end array-ref array-set!
	  λ define-syntax-rule
	  string->keyword keyword? keyword->string)

  (import (except (chezscheme) when unless cond case do error string-copy string-copy! vector-copy vector-copy! substring
		  with-syntax syntax->list datum->syntax make-hash-table hash-table?)
	  (rename (only (chezscheme) cond error string-copy! vector-copy! substring with-syntax datum->syntax)
		  (cond chez:cond) (error chez:error) (string-copy! chez:string-copy!) (vector-copy! chez:vector-copy!)
		  (substring chez:substring) (with-syntax chez:with-syntax) (datum->syntax chez:datum->syntax)))


;; ---------- forms with internal definitions in their bodies

(define-syntax when
  (syntax-rules ()
    ((_ test body ...) (if test (let () body ...)))))

(define-syntax unless
  (syntax-rules ()
    ((_ test body ...) (if test (void) (let () body ...)))))

(define-syntax cond
  (syntax-rules (else =>)
    ((_) (void))
    ((_ (else body ...)) (let () body ...))
    ((_ (test => receiver) clause ...)
     (let ((t test)) (if t (receiver t) (cond clause ...))))
    ((_ (test) clause ...)
     (or test (cond clause ...)))
    ((_ (test body ...) clause ...)
     (if test (let () body ...) (cond clause ...)))))

;; case of Racket : the keys are compared with equal?
(define-syntax case
  (syntax-rules (else =>)
    ((_ key clause ...)
     (let ((k key)) (case-key k clause ...)))))

(define-syntax case-key
  (syntax-rules (else =>)
    ((_ k) (void))
    ((_ k (else => receiver)) (receiver k))
    ((_ k (else body ...)) (let () body ...))
    ((_ k ((datum ...) => receiver) clause ...)
     (if (member k '(datum ...)) (receiver k) (case-key k clause ...)))
    ((_ k ((datum ...) body ...) clause ...)
     (if (member k '(datum ...)) (let () body ...) (case-key k clause ...)))))

(define-syntax do
  (syntax-rules ()
    ((_ ((var init step ...) ...) (test expr ...) command ...)
     (let loop ((var init) ...)
       (if test
	   (do-body expr ...)
	   (begin
	     (do-body command ...)
	     (loop (do-step var step ...) ...)))))))

;; a body that can be empty : (void) , else (let () body ...) (Chez wants the definitions of a body before its
;; expressions : (let () (void) body ...) would refuse a definition in the body)
(define-syntax do-body
  (syntax-rules ()
    ((_) (void))
    ((_ body ...) (let () body ...))))

(define-syntax do-step
  (syntax-rules ()
    ((_ var) var)
    ((_ var step) step)))


;; ---------- error : (error "message" irritant ...) of R7RS and Guile , (error 'who "message" v ...) of Racket ; the
;; message of Chez is a format string : the ~ of a message of R7RS are doubled , and the irritants are written after it

(define (escape-tildes s)
  (let loop ((cs (string->list s)) (acc '()))
    (chez:cond ((null? cs) (list->string (reverse acc)))
	       ((char=? (car cs) #\~) (loop (cdr cs) (cons #\~ (cons #\~ acc))))
	       (else (loop (cdr cs) (cons (car cs) acc))))))

(define (error first . rest)
  (chez:cond
   ((and (symbol? first) (pair? rest) (string? (car rest))) ; Racket : the message is a format string
    (apply chez:error first (car rest) (cdr rest)))
   ((string? first)
    (apply chez:error #f
	   (apply string-append (escape-tildes first) (map (lambda (i) " ~s") rest))
	   rest))
   (else
    (apply chez:error #f
	   (apply string-append "~s" (map (lambda (i) " ~s") rest))
	   first rest))))


;; ---------- strings and vectors with the arguments of R7RS

;; (substring s start [end]) : end optional , as in Racket and Guile
(define substring
  (case-lambda
    ((s start) (chez:substring s start (string-length s)))
    ((s start end) (chez:substring s start end))))

(define string-copy
  (case-lambda
    ((s) (substring s 0 (string-length s)))
    ((s start) (substring s start (string-length s)))
    ((s start end) (substring s start end))))

(define string-copy!
  (case-lambda
    ((to at from) (chez:string-copy! from 0 to at (string-length from)))
    ((to at from start) (chez:string-copy! from start to at (- (string-length from) start)))
    ((to at from start end) (chez:string-copy! from start to at (- end start)))))

(define vector-copy
  (case-lambda
    ((v) (vector-copy v 0 (vector-length v)))
    ((v start) (vector-copy v start (vector-length v)))
    ((v start end)
     (let ((r (make-vector (- end start))))
       (chez:vector-copy! v start r 0 (- end start))
       r))))

(define vector-copy!
  (case-lambda
    ((to at from) (chez:vector-copy! from 0 to at (vector-length from)))
    ((to at from start) (chez:vector-copy! from start to at (- (vector-length from) start)))
    ((to at from start end) (chez:vector-copy! from start to at (- end start)))))


;; ---------- syntax : the syntax objects of Chez are records of the type syntax-object

(define syntax-object-rtd (record-rtd #'syntax-object))

(define (syntax? x) (record? x syntax-object-rtd))

;; (datum->syntax context datum) : the context can be any syntax object , as in Racket and Guile (R6RS and Chez want an
;; identifier) : the first identifier of the syntax object (the keyword of a form) gives the context
(define (datum->syntax context datum)
  (chez:datum->syntax (if (identifier? context) context (first-identifier context)) datum))

(define (first-identifier s)
  (let search ((s s))
    (chez:cond ((identifier? s) s)
	       ((syntax? s) (syntax-case s () ((a . b) (or (search #'a) (search #'b))) (#(a ...) (search #'(a ...))) (_ #f)))
	       ((pair? s) (or (search (car s)) (search (cdr s))))
	       ((vector? s) (search (vector->list s)))
	       (else #f))))

;; syntax-e : the datum of an identifier or of a literal (the parser uses it only on them)
(define (syntax-e s) (if (syntax? s) (syntax->datum s) s))

;; syntax->list : the list of the syntax objects of a syntax list , #f when it is not a list
(define (syntax->list s)
  (if (syntax? s)
      (syntax-case s () ((x ...) #'(x ...)) (_ #f))
      (and (list? s) s)))

;; (raise-syntax-error name message [expr [sub-expr]])
(define (raise-syntax-error name message . exprs)
  (if (pair? exprs)
      (if (pair? (cdr exprs))
	  (syntax-violation name message (car exprs) (cadr exprs))
	  (syntax-violation name message (car exprs)))
      (syntax-violation name message #f)))

;; with-syntax of Racket : a value that is not a syntax object is converted with datum->syntax , in the lexical
;; context of the with-syntax form ; only the raw symbols are converted : the syntax objects inside the value are kept ,
;; and the lists stay lists
(define (->syntax-like-racket ctx v)
  (let convert ((v v))
    (chez:cond ((syntax? v) v)
	       ((symbol? v) (datum->syntax ctx v))
	       ((pair? v) (cons (convert (car v)) (convert (cdr v))))
	       ((vector? v) (list->vector (map convert (vector->list v))))
	       (else v))))

(define-syntax with-syntax
  (lambda (x)
    (syntax-case x ()
      ((k ((p e) ...) b1 b2 ...)
       #'(syntax-case (list (->syntax-like-racket #'k e) ...) ()
	   ((p ...) (let () b1 b2 ...)))))))


;; ---------- hash tables

;; SRFI 69 : (make-hash-table [equal? [hash]]) , an equal? table by default
(define make-hash-table
  (case-lambda
    (() (make-hashtable equal-hash equal?))
    ((same?) (make-hash-table same? #f))
    ((same? hash)
     (chez:cond ((eq? same? eq?) (make-eq-hashtable))
		((eq? same? eqv?) (make-eqv-hashtable))
		((eq? same? string=?) (make-hashtable string-hash string=?))
		((eq? same? equal?) (make-hashtable equal-hash equal?))
		(hash (make-hashtable hash same?))
		(else (error "make-hash-table: give a hash procedure for" same?))))))

(define (hash-table? x) (hashtable? x))

(define no-value (list 'no-value)) ; a unique object

;; (hash-table-ref h key [failure [success]])
(define hash-table-ref
  (case-lambda
    ((h key) (hash-table-ref h key (lambda () (error "hash-table-ref: no value for key" key)) (lambda (v) v)))
    ((h key failure) (hash-table-ref h key failure (lambda (v) v)))
    ((h key failure success)
     (let ((v (hashtable-ref h key no-value)))
       (if (eq? v no-value) (failure) (success v))))))

(define (hash-table-ref/default h key default) (hashtable-ref h key default))
(define (hash-table-set! h key v) (hashtable-set! h key v))
(define (hash-table-delete! h key) (hashtable-delete! h key))
(define (hash-table-exists? h key) (hashtable-contains? h key))

;; (hash-table-update! h key proc [failure])
(define hash-table-update!
  (case-lambda
    ((h key proc) (hash-table-set! h key (proc (hash-table-ref h key))))
    ((h key proc failure) (hash-table-set! h key (proc (hash-table-ref h key failure))))))

(define (hash-table-update!/default h key proc default)
  (hashtable-update! h key proc default))

;; (hash-table-walk h proc) : proc receives the key and the value
(define (hash-table-walk h proc)
  (let-values (((keys values) (hashtable-entries h)))
    (vector-for-each proc keys values)))

(define (hash-table->alist h)
  (let-values (((keys values) (hashtable-entries h)))
    (map cons (vector->list keys) (vector->list values))))

(define (hash-table-keys h) (vector->list (hashtable-keys h)))
(define (hash-table-values h) (let-values (((keys values) (hashtable-entries h))) (vector->list values)))
(define (hash-table-count h) (hashtable-size h))

;; Racket : make-hash is an equal?-based mutable table ; the default of hash-ref is called when it is a procedure
(define (make-hash . assocs)
  (let ((h (make-hashtable equal-hash equal?)))
    (when (pair? assocs)
      (for-each (lambda (p) (hashtable-set! h (car p) (cdr p))) (car assocs)))
    h))

(define (hash? x) (hashtable? x))

(define (hash-ref h key . default)
  (let ((v (hashtable-ref h key no-value)))
    (chez:cond ((not (eq? v no-value)) v)
	       ((null? default) (error "hash-ref: no value found for key" key))
	       ((procedure? (car default)) ((car default)))
	       (else (car default)))))

(define (hash-set! h key v) (hashtable-set! h key v))
(define (hash-has-key? h key) (hashtable-contains? h key))
(define (hash-keys h) (vector->list (hashtable-keys h)))

;; Guile : hashq-ref gives #f (or the default) for a missing key ; the weak tables of Chez
(define (hashq-ref h key . default) (hashtable-ref h key (if (pair? default) (car default) #f)))
(define (hashq-set! h key v) (hashtable-set! h key v))
(define (make-weak-key-hash-table . size) (make-weak-eq-hashtable))


;; ---------- lists

;; (foldl proc init lst ...) of Racket : proc receives the elements then the accumulator
(define foldl
  (case-lambda
    ((proc init lst)
     (let loop ((acc init) (l lst))
       (if (null? l) acc (loop (proc (car l) acc) (cdr l)))))
    ((proc init . lsts)
     (let loop ((acc init) (ls lsts))
       (if (exists null? ls)
	   acc
	   (loop (apply proc (append (map car ls) (list acc))) (map cdr ls)))))))

;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
(define-syntax for/fold
  (syntax-rules ()
    ((_ ((acc init)) ((e lst)) body ...)
     (foldl (lambda (e acc) body ...) init lst))))

(define (first l) (car l))
(define (second l) (cadr l))
(define (third l) (caddr l))
(define (fourth l) (cadddr l))
(define (fifth l) (car (cddddr l)))
(define (last l) (car (last-pair l)))
(define (rest l) (cdr l))
(define empty '())
(define (empty? x) (null? x))
(define and-map andmap) ; Guile

;; SRFI 1
(define (any pred . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)))
	(and (pair? l) (or (pred (car l)) (loop (cdr l)))))
      (let loop ((ls lsts))
	(and (not (exists null? ls)) (or (apply pred (map car ls)) (loop (map cdr ls)))))))

(define (every pred . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)) (last #t))
	(if (null? l) last (let ((v (pred (car l)))) (and v (loop (cdr l) v)))))
      (let loop ((ls lsts) (last #t))
	(if (exists null? ls) last (let ((v (apply pred (map car ls)))) (and v (loop (map cdr ls) v)))))))

(define (append-map f . lsts) (apply append (apply map f lsts)))

;; map-in-order of SRFI 1 : the elements are processed from left to right (the order of map is not specified)
(define (map-in-order f . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)) (acc '()))
	(if (null? l) (reverse acc) (loop (cdr l) (cons (f (car l)) acc))))
      (let loop ((ls lsts) (acc '()))
	(if (exists null? ls) (reverse acc) (loop (map cdr ls) (cons (apply f (map car ls)) acc))))))

;; (delete-duplicates lst [=]) : the first occurrence is kept
(define (delete-duplicates lst . same)
  (let ((same? (if (pair? same) (car same) equal?)))
    (let loop ((l lst) (acc '()))
      (chez:cond ((null? l) (reverse acc))
		 ((exists (lambda (x) (same? x (car l))) acc) (loop (cdr l) acc))
		 (else (loop (cdr l) (cons (car l) acc)))))))

(define (take l k) (list-head l k))
(define (drop l k) (list-tail l k))
(define (take-while pred l)
  (let loop ((l l) (acc '()))
    (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (reverse acc))))
;; (span pred l) : two values , the longest prefix whose elements satisfy pred , and the rest
(define (span pred l)
  (let loop ((l l) (acc '()))
    (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (values (reverse acc) l))))


;; ---------- strings : SRFI 13 and R7RS

;; (string-index s char-or-pred [start [end]]) : the index of the first character that matches , or #f
(define (string-index s c . range)
  (let ((match? (if (char? c) (lambda (x) (char=? x c)) c))
	(start (if (pair? range) (car range) 0))
	(end (if (and (pair? range) (pair? (cdr range))) (cadr range) (string-length s))))
    (let loop ((i start))
      (chez:cond ((>= i end) #f)
		 ((match? (string-ref s i)) i)
		 (else (loop (+ i 1)))))))

;; (string-contains s1 s2) : the index in s1 where s2 begins , or #f
(define (search s1 s2 same?)
  (let ((n1 (string-length s1)) (n2 (string-length s2)))
    (let loop ((i 0))
      (chez:cond ((> (+ i n2) n1) #f)
		 ((let check ((j 0)) (or (= j n2) (and (same? (string-ref s1 (+ i j)) (string-ref s2 j)) (check (+ j 1))))) i)
		 (else (loop (+ i 1)))))))
(define (string-contains s1 s2) (search s1 s2 char=?))
(define (string-contains-ci s1 s2) (search s1 s2 char-ci=?))

(define (string-prefix? prefix s)
  (let ((n (string-length prefix)))
    (and (<= n (string-length s)) (string=? prefix (substring s 0 n)))))
(define (string-suffix? suffix s)
  (let ((n (string-length suffix)) (m (string-length s)))
    (and (<= n m) (string=? suffix (substring s (- m n) m)))))
(define (string-null? s) (= (string-length s) 0))

;; (string-map proc s ...) of R7RS
(define (string-map proc s . ss)
  (list->string (apply map proc (string->list s) (map string->list ss))))


;; ---------- output and types

(define (displayln x . port) (apply display x port) (apply newline port))
(define (eprintf form . args) (display (apply format form args) (current-error-port)))
(define (open-output-nowhere)
  (make-custom-textual-output-port "nowhere" (lambda (s start count) count) #f #f #f))
(define (void? x) (eq? x (void)))
(define (bytes? x) (bytevector? x))
(define (exact-integer? x) (and (integer? x) (exact? x)))
(define (arithmetic-shift n k) (bitwise-arithmetic-shift n k))
(define (->fl x) (inexact x))
(define (fx->fl x) (fixnum->flonum x))
(define force-output ; Guile
  (case-lambda
    (() (flush-output-port (current-output-port)))
    ((port) (flush-output-port port))))
(define (list->u8vector l) (u8-list->bytevector l)) ; SRFI 4


;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket

(define-syntax with-handlers
  (syntax-rules ()
    ((_ ((pred handler) ...) body ...)
     (call-with-handlers (list (cons pred handler) ...) (lambda () body ...)))))

(define (handler-of handlers e) ; the handler of the first predicate true for e , or #f
  (let loop ((hs handlers))
    (chez:cond ((null? hs) #f)
	       (((caar hs) e) (cdar hs))
	       (else (loop (cdr hs))))))

(define (call-with-handlers handlers thunk)
  (guard (e ((handler-of handlers e) => (lambda (handler) (handler e))))
    (thunk)))

;; every error of Chez is an exn:fail of Racket
(define (exn:fail? e) #t)
(define (exn-message e)
  (if (message-condition? e)
      (if (irritants-condition? e)
	  (guard (x (#t (condition-message e)))
	    (apply format (condition-message e) (condition-irritants e)))
	  (condition-message e))
      (format "~a" e)))

(define (raise-exception e) (raise e)) ; Guile


;; ---------- (procedure-name p) of Guile : the name of a procedure (a symbol) , #f when it is anonymous ; from the
;; inspector of Chez (the name of the code object)

(define (procedure-name p)
  (let ((code ((inspect/object p) 'code)))
    (and code
	 (let ((name (code 'name)))
	   (and name (string->symbol name))))))


;; ---------- ports : (port-next-location port) gives the line , the column and the position (from 1) as in Racket ;
;; the line and the column only for a port given to register-port-text! ;
;; the ports of Chez count only the position : the line and the column are #f

(define (port-next-location port)
  (let ((pos (and (port-has-port-position? port) (port-position port)))
	(starts (eq-hashtable-ref port-line-starts port #f)))
    (if (and pos starts)
	(let search ((lo 0) (hi (- (vector-length starts) 1))) ; the last line start <= pos
	  (if (= lo hi)
	      (values (+ lo 1) (- pos (vector-ref starts lo)) (+ pos 1))
	      (let ((mid (quotient (+ lo hi 1) 2)))
		(if (<= (vector-ref starts mid) pos) (search mid hi) (search lo (- mid 1))))))
	(values #f #f (and pos (+ pos 1))))))

;; Chez : the ports have no line and no column ; (register-port-text! port text) , for a port opened on the string text
;; (open-input-string) , makes port-next-location give the line (from 1) and the column (from 0) of the position , as
;; port-count-lines! of Racket
(define port-line-starts (make-weak-eq-hashtable))

(define (register-port-text! port text)
  (let loop ((i 0) (starts '(0)))
    (chez:cond ((= i (string-length text)) (eq-hashtable-set! port-line-starts port (list->vector (reverse starts))))
	       ((char=? (string-ref text i) #\newline) (loop (+ i 1) (cons (+ i 1) starts)))
	       (else (loop (+ i 1) starts)))))

;; errors of the reader (syntax/readerr of Racket)
(define (raise-read-error message source line column position span . rest)
  (error (string-append (if source (format "~a:~a:~a: " source (or line "") (or column position "")) "") message)))
(define (raise-read-eof-error message source line column position span)
  (error (string-append (if source (format "~a:~a:~a: " source (or line "") (or column position "")) "") message)))


;; ---------- the keywords : #:k of Racket and Guile , read by the reader of Scheme+ (SRFI 105 , SRFI 110) and written
;; #:k by write , display and pretty-print (the converted code is the code of Racket). One keyword by name (eq?).
(define-record-type keyword
  (fields name)
  (nongenerative scheme-plus-keyword)
  (sealed #t))

(define keywords (make-hashtable string-hash string=?))

(define (string->keyword s)
  (or (hashtable-ref keywords s #f)
      (let ((k (make-keyword (string-copy s))))
	(hashtable-set! keywords s k)
	k)))

(define (keyword->string k) (keyword-name k))

(define keyword-writer-set ; a definition : the definitions of a library come before its expressions
  (record-writer (record-type-descriptor keyword)
		 (lambda (k port wr) (display "#:" port) (display (keyword-name k) port))))

;; ---------- the arrays of SRFI 25 : a subset , the arrays of any rank stored by rows in a vector ; (shape lo1 hi1 lo2
;; hi2 ...) gives the bounds ; (make-array shape [fill]) ; the indexes of array-ref and array-set! are given one by one
;; or in a vector , array-set! takes the value after the indexes as in Racket

(define-record-type (array %make-array array?)
  (fields (immutable lows array-lows)
	  (immutable highs array-highs)
	  (immutable data array-data)))

(define (shape . bounds) ; a list (lo1 hi1 lo2 hi2 ...) , checked
  (unless (even? (length bounds)) (error "shape: an even number of bounds is required" bounds))
  bounds)

(define (shape-lows s) (if (null? s) '() (cons (car s) (shape-lows (cddr s)))))
(define (shape-highs s) (if (null? s) '() (cons (cadr s) (shape-highs (cddr s)))))

(define (make-array s . fill)
  (let* ((lows (shape-lows s))
	 (highs (shape-highs s))
	 (size (apply * (map - highs lows))))
    (%make-array (list->vector lows) (list->vector highs)
		 (if (pair? fill) (make-vector size (car fill)) (make-vector size)))))

(define (array-rank a) (vector-length (array-lows a)))
(define (array-start a k) (vector-ref (array-lows a) k))
(define (array-end a k) (vector-ref (array-highs a) k))

(define (array-index a indexes) ; the position in the data vector of the indexes (a list)
  (let ((lows (array-lows a)) (highs (array-highs a)))
    (unless (= (length indexes) (vector-length lows))
      (error "array: wrong number of indexes" indexes))
    (let loop ((k 0) (is indexes) (pos 0))
      (if (null? is)
	  pos
	  (let ((i (car is)) (lo (vector-ref lows k)) (hi (vector-ref highs k)))
	    (unless (and (exact-integer? i) (<= lo i) (< i hi))
	      (error "array: index out of range" i))
	    (loop (+ k 1) (cdr is) (+ (* pos (- hi lo)) (- i lo))))))))

(define (indexes-list indexes) ; the indexes one by one or in a vector
  (if (and (= (length indexes) 1) (vector? (car indexes)))
      (vector->list (car indexes))
      indexes))

(define (array-ref a . indexes)
  (vector-ref (array-data a) (array-index a (indexes-list indexes))))

(define (array-set! a . indexes-and-value)
  (let* ((rev (reverse indexes-and-value))
	 (value (car rev))
	 (indexes (reverse (cdr rev))))
    (vector-set! (array-data a) (array-index a (indexes-list indexes)) value)))


;; ---------- forms of Racket and Guile

(define-syntax λ
  (syntax-rules ()
    ((_ . rest) (lambda . rest))))

(define-syntax define-syntax-rule
  (syntax-rules ()
    ((_ (name . pattern) template)
     (define-syntax name (syntax-rules () ((_ . pattern) template))))))

) ; end library

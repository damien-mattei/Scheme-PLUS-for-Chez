;; Translated from Scheme+ for Guile (not-equal.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (not-equal.rkt) for Guile.



#!chezscheme
(library (Scheme+ not-equal)

  (export
	<>
	≠
	fx≠
	fl≠)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))


   ; or flonums

  


;; not equal operator for numbers

;; scheme@(guile-user)> (<> 1 2)
;; #t
;; scheme@(guile-user)> {1 <> 2}
;; #t
;; scheme@(guile-user)> {1 <> 1}
;; #f


(define (<> x y)
  (not (= x y)))

(define (≠ x y)
  (not (= x y)))

;; specialized versions of ≠ (and <>) for fixnums and flonums
(define (fx≠ x y)
  (not (fx= x y)))

(define (fl≠ x y)
  (not (fl= x y)))





 ; end library

) ; end library

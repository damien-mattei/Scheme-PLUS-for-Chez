;; Translated from Scheme+ for Guile (increment.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (increment.rkt) for Guile.



#!chezscheme
(library (Scheme+ increment)

  (export
	incf
	add1)

  (import
	(except (chezscheme) add1 case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))

  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library

) ; end library

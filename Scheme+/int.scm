;; Translated from Scheme+ for Guile (int.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (int.rkt) for Guile.

#!chezscheme
(library (Scheme+ int)

  (export
	int)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))


  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))

) ; end library

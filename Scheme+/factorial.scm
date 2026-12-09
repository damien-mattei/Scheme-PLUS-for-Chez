;; Translated from Scheme+ for Guile (factorial.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (factorial.rkt) for Guile.

#!chezscheme
(library (Scheme+ factorial)

  (export
	!)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))

  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

) ; end library

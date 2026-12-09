;; Translated from Scheme+ for Guile (conjunction.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (conjunction.rkt) for Guile.

#!chezscheme
(library (Scheme+ conjunction)

  (export
	&&)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))

	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library

) ; end library

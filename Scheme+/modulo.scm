;; Translated from Scheme+ for Guile (modulo.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (modulo.rkt) for Guile.



#!chezscheme
(library (Scheme+ modulo)

  (export
	%
	orig-%)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))


  


  (define % modulo)
  (define orig-% modulo)
  




 ;  end library

) ; end library

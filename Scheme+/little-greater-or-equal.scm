;; Translated from Scheme+ for Guile (little-greater-or-equal.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (little-greater-or-equal.rkt) for Guile.



#!chezscheme
(library (Scheme+ little-greater-or-equal)

  (export
	≤
	≥)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))


  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

) ; end library

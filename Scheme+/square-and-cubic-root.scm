;; Translated from Scheme+ for Guile (square-and-cubic-root.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (square-and-cubic-root.rkt) for Guile.

#!chezscheme
(library (Scheme+ square-and-cubic-root)

  (export
	√
	∛)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))


  


  ;; (√ 2)
  ;; 1.4142135623730951
  (define √ sqrt)

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1 3))))

) ; end library

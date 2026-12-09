;; Translated from Scheme+ for Guile (return.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (return.rkt) for Guile.

#!chezscheme
(library (Scheme+ return)

  (export
	return
	return-rec)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat))

	

	

#;(define err-string "can only be used inside def,def+,lambda+")
#;(define err-string "can only be used inside def") ; def+ and lambda-x are deprecated
(define err-string "can only be used inside def or lambda+")
	
(define-syntax return-rec
  ;;(lambda (stx)
  (syntax-rules ()
     ((_ . _)
      #;(raise-syntax-error 'return-rec "can only be used inside def,def+,rec+")
      (raise-syntax-error 'return-rec "can only be used inside def"))) ; def+ and rec+ are deprecated
  )

(define-syntax return
  ;;(lambda (stx)
  (syntax-rules ()
     ((_ . _)
    #;(raise-syntax-error 'return "can only be used inside def,def+,lambda+")
    #;(raise-syntax-error 'return "can only be used inside def") ; def+ and lambda-x are deprecated
    (raise-syntax-error 'return "can only be used inside def or lambda+")))
  )

) ; end library

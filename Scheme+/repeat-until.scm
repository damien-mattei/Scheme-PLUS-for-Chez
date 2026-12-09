;; Translated from Scheme+ for Guile (repeat-until.scm) for Chez Scheme , then edited by hand (hand-edited.txt) : until
;; compared by its name (syntax-case , named?).

;; Translated from Scheme+ for Racket (repeat-until.rkt) for Guile.

; This file is part of Scheme+

;; Copyright 2021-2024 Damien MATTEI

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
(library (Scheme+ repeat-until)

  (export
	repeat)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(Scheme+ chez-compat)
	(Scheme+ nfx))

	

  	


;; scheme@(guile-user)> (define i 5)
;; scheme@(guile-user)> (repeat (display i) (newline) (set! i (- i 1)) until (< i 0))
;; 5
;; 4
;; 3
;; 2
;; 1
;; 0

;; Chez : a literal of syntax-rules that is bound nowhere (exec , until , to , step) does not match in script mode (the
;; identifier of the program and the one of the library have not the same binding) : it is compared by its name , as
;; Racket and Guile compare two unbound identifiers
(meta define (named? id name)
  (and (identifier? id) (eq? (syntax->datum id) name)))

	(define-syntax repeat
	  
	  (lambda (stx)
	    (syntax-case stx ()
	    
	      ((repeat b1 ...
		       until pred)
	       (named? #'until 'until)
	       ;;until pred e1 ...) ; ellipsis not allowed here ! was to try to allow direct infix expressions too
	       ;; this can only be done the way i made it for 'if' : with-syntax and parser
	     
	       #'(let loop ()
		   b1
		   ...
		   (when (not pred) ;;(not ($nfx$ pred e1 ...))
		     (loop)))))))


	
	    
	    

	


 ; end library

) ; end library

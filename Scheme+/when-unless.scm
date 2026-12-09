;; Translated from Scheme+ for Guile (when-unless.scm) for Chez Scheme.

;; Translated from Scheme+ for Racket (when-unless.rkt) for Guile.

;; This file is part of Scheme+

;; Copyright 2024 Damien MATTEI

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
(library (Scheme+ when-unless)

  (export
	unless)

  (import
	(except (chezscheme) case cond datum->syntax do error hash-table? make-hash-table string-copy string-copy! substring syntax->list unless vector-copy vector-copy! when with-syntax)
	(except (Scheme+ chez-compat) unless))

  




;; definitions redefined here only to allow 'define in body as allowed in Scheme+

;; implémenté de base en Racket
;; (define-syntax when
;;   (syntax-rules ()
;;     ;;((when test result1 result2 ...)
;;     ((when test result1  ...)
;;      (if test
;;          ;;(begin result1 result2 ...)))))
;; 	 ;;(let () result1 result2 ...)))))
;; 	 (let () result1 ...)))))

;; deprecated ,seems to exist already now in Racket
(define-syntax unless
  (syntax-rules ()
    ;;((unless test result1 result2 ...)
    ((unless test result1 ...)
     (when (not test)
       	 ;;(let () result1 result2 ...)))))
	   result1 ...))))






 ; end library

) ; end library

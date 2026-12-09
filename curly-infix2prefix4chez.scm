;; curly-infix2prefix4chez.scm

;; The parser of Scheme+ for Chez Scheme : it reads a program written in Scheme+ (SRFI 105 Curly Infix , infix with
;; precedence , [ ] , superscripts , postfix , pragmas ANNOTATION-ON / ANNOTATION-OFF and CARE-OF-QUOTES-ON /
;; CARE-OF-QUOTES-OFF , type annotations) and writes the program in prefix Scheme on the standard output.
;; Chez has no reader that a library can replace (as #lang reader SRFI-105 in Racket) : the program is converted by
;; this parser , then the converted file is run by scheme --program (or --script) , or compiled (compile-program).
;; The converted code is made for Chez by the final pass of (SRFI-105 parser-common) : the imports of (chezscheme) without
;; the names of (Scheme+) , the expressions of a body before its definitions put in definitions , the vector literals
;; quoted.

;; usage , from the directory of Scheme+ for Chez , once built by make :
;;   ./curly-infix2prefix4chez [--verbose] program+.scm > program.scm
;; or :
;;   scheme --libdirs <directory of Scheme+ for Chez>::<directory of Scheme+ for Chez>/lib \
;;          --program curly-infix2prefix4chez.scm [--verbose] program+.scm > program.scm

;; Translated from curly-infix2prefix4guile.scm (Scheme+ for Guile) for Chez Scheme.

;; Copyright 2026 Damien MATTEI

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


(import (except (chezscheme) error)
	(only (Scheme+ chez-compat) error string-prefix? register-port-text!)
	(SRFI-105 SRFI-105-curly-infix)
	(only (SRFI-105 annot+) remove-annotation-markers)
	(SRFI-105 parser-common)
	(only (Scheme+ parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only (Scheme+ care-of-quotes) process-care-of-quotes))


(define version "17.3") ; the version of SRFI 105 for Racket that this parser follows
(define scheme+-version "21.1.1")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)

;; the type annotation , the final pass of Chez , the check of the assignments and the header of the file are in
;; (SRFI-105 parser-common) , shared with the parser of SRFI 110


;; the writer of the converted code (write-form) : the pretty-print of Chez , the code readable by Racket , in
;; (SRFI-105 parser-common) , shared with the parser of SRFI 110


;; read all the forms of the file , the pragmas and the declarations for the parser are processed (not kept)
(define (read-forms in src)
  (let loop ((acc '()))
    (let ((result (curly-infix-read in src)))
      (cond ((eof-object? result) (reverse acc))
	    ((read-was-a-datum-comment?) (loop acc)) ; #;<datum> at the top level : dropped (as by SRFI 105 for Racket since its version 17.3)
	    ((begin
	       (process-annotation-pragma result)
	       (or (process-strict-pragma result) ; BEGIN-STRICT-SRFI-105-REGION / END-STRICT-SRFI-105-REGION
		   (verify-if-declaration-for-parser-then-store-it result))) ; a declaration of postfix operators
	     (loop acc))
	    (else (loop (cons result acc)))))))


(define (convert-file src)
  (set-annot-flag! #f) ; the pragmas act only on the file where they are written
  (set-annot-on-read! #f)
  (reset-srfi-strict!)
  (reset-declarations-for-parser!)
  (when verbose
    (display (string-append "SRFI 105 Curly Infix v" version " for Scheme+ v" scheme+-version " (Chez Scheme) by Damien Mattei.")
	     stderr)
    (newline stderr)
    (display "(based on code from David A. Wheeler and Alan Manuel K. Gloria.)" stderr) (newline stderr) (newline stderr))
  (let*-values (((text) (call-with-input-file src get-string-all))
		((code flag-r6rs) (skip-header text))
		;; the lines of the header , skipped , are given back as empty lines : the reader counts the lines of the
		;; file (Chez can not set the line of a port)
		((lines) (string-append (make-string (count-lines (substring text 0 (- (string-length text) (string-length code))))
						     #\newline)
					code))
		((in) (open-input-string lines)))
    (register-port-text! in lines) ; the line and the column of the positions , for the messages of the reader
    (if flag-r6rs
	(let ((result (curly-infix-read in src)))
	  (when (eof-object? result)
	    (error "ERROR: EOF : End Of File : " result))
	  (display "#!r6rs") (newline)
	  (write-form (remove-annotation-markers result) stdout)
	  (newline))
	(let ((result (read-forms in src)))
	  (when (null? result)
	    (error "ERROR: Empty program."))
	  (when verbose
	    (display (if (get-annot-on-read) "type annotation : on" "type annotation : off") stderr) (newline stderr))
	  (let ((converted (annotate-or-remove-types (process-care-of-quotes result) (get-annot-on-read))))
	    (check-assignments converted "curly-infix2prefix4chez.scm")
	    ;; Chez reads a library and a program compiled by compile-program in the mode #!r6rs , that refuses its
	    ;; extensions (|a b| , #:k , 1+ ...) : #!chezscheme at the beginning of the converted code (scheme --script reads
	    ;; in this mode already)
	    (unless (getenv "SCHEME_PLUS_CHEZ_NO_FINAL")
	      (display "#!chezscheme") (newline))
	    (for-each (lambda (expr) (write-form expr stdout))
		      converted))))))


(define (main options)
  (when (member "--help" options)
    (display "curly-infix2prefix4chez.scm documentation:") (newline) (newline)
    (display "./curly-infix2prefix4chez [options] file2parse.scm") (newline)
    (display "  (from the directory of Scheme+ for Chez , once built by make)") (newline)
    (display "or : scheme --libdirs <Scheme+ for Chez>::<Scheme+ for Chez>/lib --program curly-infix2prefix4chez.scm [options] file2parse.scm")
    (newline) (newline)
    (display "options:") (newline) (newline)
    (display "  --verbose : display information on stderr") (newline) (newline)
    (exit 0))
  (when (member "--verbose" options)
    (set! verbose #t))
  (when (null? options)
    (display "curly-infix2prefix4chez.scm : a file name is needed (see --help)" stderr) (newline stderr)
    (exit 1))
  (let ((file-name (car (reverse options))))
    (when (string-prefix? "--" file-name)
      (error "filename start with -- ,this is confusing with options."))
    ;; an error (of reading , of parsing) : its message only , without the debugger of Chez
    (guard (e (#t (display-condition e stderr) (newline stderr) (exit 1)))
      (convert-file file-name))))

(main (command-line-arguments))

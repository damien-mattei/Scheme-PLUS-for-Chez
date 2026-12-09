;; run-sweet-testsuite.ss : the test suite of the sweet-expression reader (SRFI 110) of the Readable project
;; (sweet-testsuite.txt : pairs of the expected S-expression , read by the read of Chez , and the sweet-expression , read
;; by the reader (SRFI-110 kernel)) , in the strict SRFI 105 mode (as the original reader) , then in the mode of Scheme+
;; (the differences come only from the curly brackets). The exit code is 1 when a test of the strict mode fails.
;; Chez : the known differences of the read of Chez are counted apart (known-differences) , as in Scheme+ for Kawa and
;; for CHICKEN.
;; Translated from run-sweet-testsuite.scm of Scheme+ for Guile.
;; usage , in the directory of Scheme+ for Chez , once built by make :
;;   scheme --libdirs .::lib --script tests/run-sweet-testsuite.ss

(import (chezscheme)
	(SRFI-110 kernel)
	(only (Scheme+ chez-compat) register-port-text!)
	(only (Scheme+ parser-declarations) reset-declarations-for-parser!))

(define testsuite-file
  (string-append (path-parent (car (command-line))) "/sweet-testsuite.txt")) ; next to this script

;; Chez : the file in a string port , whose positions count the characters (for the text of a failed test)
(define testsuite-text (call-with-input-file testsuite-file get-string-all))

;; the tests whose expected result the read of Chez reads differently from Racket and Guile (the sweet-expression is
;; read as by Racket and Guile)
(define known-differences
  '((53 . "the expected (hi \\\\) : the read of Chez reads \\\\ as the symbol \\ (an escape) , Racket and Guile as the symbol \\\\")))

(define (skip-to-empty-line port)
  (let loop ()
    (let ((l (get-line port)))
      (unless (or (eof-object? l)
		  (string=? l ""))
	(loop)))))

(define (run-testsuite title)
  (define port (open-input-string testsuite-text))
  (define n 0) ; tests
  (define ok 0)
  (define bad 0)
  (define unreadable 0) ; expected result not readable by read
  (define known 0) ; known differences of the read of Chez
  (register-port-text! port testsuite-text) ; the line and the column of the positions , for the messages of the reader
  (reset-declarations-for-parser!) ; the procedures defined by the previous run are forgotten
  (display title) (newline)
  (let loop ()
    (let ((expected (guard (e (#t 'unreadable)) (read port))))
      (cond ((eof-object? expected)
	     (printf "~a : ~a tests , ~a passed , ~a failed , ~a known differences of the read of Chez , ~a expected results not readable by read\n\n"
		     title n ok bad known unreadable))
	    ((eq? expected 'unreadable)
	     (set! unreadable (+ unreadable 1))
	     (skip-to-empty-line port)
	     (loop))
	    (else
	     (let* ((start (port-position port))
		    (got (guard (e (#t (list 'sweet-read-error
					     (if (message-condition? e) (condition-message e) e))))
			   (sweet-read port)))
		    (end (port-position port)))
	       (set! n (+ n 1))
	       (cond ((equal? expected got)
		      (set! ok (+ ok 1)))
		     ((assv n known-differences)
		      => (lambda (k)
			   (set! known (+ known 1))
			   (printf "known difference , test ~a : ~a\n" n (cdr k))))
		     (else
		      (set! bad (+ bad 1))
		      (printf "FAILED test ~a\n  sweet-expression : ~s\n  expected : ~s\n  got      : ~s\n"
			      n (substring testsuite-text start end) expected got)))
	       (when (and (pair? got)
			  (eq? (car got) 'sweet-read-error))
		 (skip-to-empty-line port))
	       (loop))))))
  (close-input-port port)
  bad)

(sweet-read (open-input-string "BEGIN-STRICT-SRFI-105-REGION\nx\n"))
(define bad-strict (run-testsuite "Strict SRFI 105 mode (as the original reader)"))

(sweet-read (open-input-string "END-STRICT-SRFI-105-REGION\nx\n"))
(run-testsuite "Mode of Scheme+ (differences expected only for the curly brackets)")

(exit (if (= bad-strict 0) 0 1))

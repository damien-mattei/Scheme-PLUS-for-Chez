#!chezscheme
;; bench-common.ss : what the benchmarks of Scheme+ for Chez share (translated from run-benchmarks.rkt of Scheme+ for
;; Racket) : build-vector of Racket (Chez has not it) , and the measure : the median of 7 cpu times in ms , after a
;; warm-up , printed with the result.
;; Author: Damien Mattei

(library (bench-common)
  (export build-vector run-benchmarks)
  (import (chezscheme))

  (define (build-vector n f)
    (let ((v (make-vector n)))
      (do ((i 0 (fx+ i 1))) ((fx= i n) v)
	(vector-set! v i (f i)))))

  (define (median l) (list-ref (sort < l) (quotient (length l) 2)))

  (define (measure thunk) ; the median of 7 cpu times in ms , after a warm-up , and the result
    (thunk)
    (let loop ((k 0) (times '()))
      (if (= k 7)
	  (values (median times) (thunk))
	  (begin
	    (collect (collect-maximum-generation))
	    (let* ((t0 (cpu-time)) (r (thunk)) (t1 (cpu-time)))
	      (loop (+ k 1) (cons (- t1 t0) times)))))))

  ;; the four benchmarks with the arguments of run-benchmarks.rkt , one line each : version ; benchmark ; time ; result
  (define (run-benchmarks version bench-float bench-matrix bench-integer bench-trapezoid)
    (for-each (lambda (name proc args)
		(let-values (((t r) (measure (lambda () (apply proc args)))))
		  (printf "~a ; ~a ; ~a ; ~s\n" version name t r)))
	      '("floats (Horner , sigmoid)" "product of matrices 200x200" "integers (Syracuse)" "trapezoids")
	      (list bench-float bench-matrix bench-integer bench-trapezoid)
	      '((20000000) (200 20) (1000000) (20000000)))))

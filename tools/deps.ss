;; Write the dependencies of the compiled libraries for make : scheme --script tools/deps.ss LIB FILE ...
;; for each library (Scheme+ NAME) of the files , the line LIB/Scheme+/NAME.so: LIB/Scheme+/DEP.so ... with the
;; libraries (Scheme+ DEP) of its imports ; (Scheme+) , the root , is LIB/Scheme+.so ; the same for the libraries of the
;; parsers (SRFI-105 NAME) and (SRFI-110 NAME)
(define lib-dir (car (command-line-arguments)))

(define (object-of name) ; the name of the library : (Scheme+) , (Scheme+ NAME) , (SRFI-105 NAME) ...
  (if (pair? (cdr name))
      (format "~a/~a/~a.so" lib-dir (car name) (cadr name))
      (format "~a/~a.so" lib-dir (car name))))

(define (library-of spec) ; the library of an import spec
  (if (and (pair? spec) (memq (car spec) '(only except rename prefix))) (library-of (cadr spec)) spec))

(define (library-form file) ; the form (library ...) of the file
  (call-with-input-file file
    (lambda (p) (let loop () (let ((x (read p))) (if (and (pair? x) (eq? (car x) 'library)) x (loop)))))))

(for-each
 (lambda (file)
   (let* ((lib (library-form file))
	  (deps (apply append
		       (map (lambda (clause)
			      (if (and (pair? clause) (eq? (car clause) 'import))
				  (filter (lambda (l) (and (pair? l) (memq (car l) '(Scheme+ SRFI-105 SRFI-110))))
					  (map library-of (cdr clause)))
				  '()))
			    (cddr lib)))))
     (printf "~a:" (object-of (cadr lib)))
     (for-each (lambda (d) (printf " ~a" (object-of d))) deps)
     (newline)))
 (cdr (command-line-arguments)))

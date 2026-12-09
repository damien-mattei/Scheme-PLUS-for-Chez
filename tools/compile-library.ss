;; Compile a library of Scheme+ for Chez : scheme --libdirs .::lib --script tools/compile-library.ss SOURCE OBJECT
;; (in script mode an error stops Chez with a non-zero status , for make)
(let ((args (command-line-arguments)))
  (compile-library (car args) (cadr args)))

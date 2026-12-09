;; Compile a program of Scheme+ for Chez (the parser) : scheme --libdirs .::lib --script tools/compile-program.ss SOURCE
;; (the object : SOURCE with the extension .so ; in script mode an error stops Chez with a non-zero status , for make)
(compile-program (car (command-line-arguments)))

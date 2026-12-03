\* Copyright (c) 2012-2019 Bruno Deferrari.  All rights reserved.    *\
\* BSD 3-Clause License: http://opensource.org/licenses/BSD-3-Clause *\

(shen-cl.initialise-compiler)

(assert-equal
 (shen-cl.optimise-boolean-check [(shen-cl.cl quote) true])
 (shen-cl.cl t))

(assert-equal
 (shen-cl.optimise-boolean-check [(shen-cl.cl quote) false])
 (shen-cl.cl nil))

(assert-equal
 (shen-cl.optimise-boolean-check [number? 1])
 [(shen-cl.cl numberp) 1])

(assert-equal
 (shen-cl.optimise-boolean-check [+ 1 2])
 [(shen-cl.kl shen-cl.true?) [+ 1 2]])

(assert-equal
 (shen-cl.optimise-boolean-check [let X 1 [number? X]])
 [(shen-cl.kl shen-cl.true?) [(shen-cl.kl let) X 1 [(shen-cl.kl number?) X]]])

(assert-equal
 (shen-cl.optimise-boolean-check [let X 1 [+ X X]])
 [(shen-cl.kl shen-cl.true?) [(shen-cl.kl let) X 1 [+ X X]]])

(assert-equal
 (shen-cl.optimise-boolean-check [(shen-cl.kl and) [(shen-cl.cl quote) true] [(shen-cl.cl quote) false]])
 [(shen-cl.cl and) (shen-cl.cl t) (shen-cl.cl nil)])

(assert-equal
 (shen-cl.qualify-op test)
 (intern "test"))

\\ compile-expression

(assert-equal
 (shen-cl.kl->lisp [])
 [(shen-cl.cl quote) []])

(assert-equal
 (shen-cl.kl->lisp true)
 [(shen-cl.cl quote) true])

(assert-equal
 (shen-cl.kl->lisp false)
 [(shen-cl.cl quote) false])

(assert-equal
 (shen-cl.kl->lisp {)
 [(shen-cl.cl quote) {])

(assert-equal
 (shen-cl.kl->lisp })
 [(shen-cl.cl quote) }])

(assert-equal
 (shen-cl.kl->lisp ;)
 [(shen-cl.cl quote) ;])

(assert-equal
 (shen-cl.kl->lisp ,)
 [(shen-cl.cl quote) ,])

(assert-equal
 (shen-cl.kl->lisp some-symbol)
 [(shen-cl.cl quote) some-symbol])

(assert-equal
 (shen-cl.kl->lisp [let A 1 [+ A A]])
 [(shen-cl.cl let) [[A 1]] [shen-cl.add A A]])

(assert-equal
 (shen-cl.kl->lisp [lambda X [= X 1]])
 [lambda X [(shen-cl.cl if) [shen-cl.numeric-equal X 1]
            [(shen-cl.cl quote) true] [(shen-cl.cl quote) false]]])

(assert-equal
 (shen-cl.compile-expression [and [some-func X] [= 1 2]] [X])
 [and [(shen-cl.qualify-op some-func) X]
  [(shen-cl.cl if) [shen-cl.numeric-equal 1 2]
   [(shen-cl.cl quote) true] [(shen-cl.cl quote) false]]])

(assert-equal
 (shen-cl.compile-expression [or [some-func X] [= 1 2]] [X])
 [or [(shen-cl.qualify-op some-func) X]
  [(shen-cl.cl if) [shen-cl.numeric-equal 1 2]
   [(shen-cl.cl quote) true] [(shen-cl.cl quote) false]]])

(assert-equal
 (shen-cl.kl->lisp [trap-error [+ 1 2] [lambda E 0]])
 [(shen-cl.kl trap-error) [shen-cl.increment 2]
   [(shen-cl.kl lambda) E 0]])

(define default D E -> D)

(assert-equal
 (shen-cl.kl->lisp [trap-error [+ 1 2] [default 0]])
 [(shen-cl.kl trap-error) [shen-cl.increment 2]
   [(shen-cl.cl funcall) [(shen-cl.kl lambda) X [(shen-cl.kl lambda) Y [(shen-cl.qualify-op default) X Y]]] 0]])

(assert-equal
 (shen-cl.kl->lisp [do 1 2])
 [(shen-cl.cl progn) 1 2])

(assert-equal
 (shen-cl.kl->lisp [set compiler-test.*global* 42])
 [shen-cl.set-global compiler-test.*global* 42])

(assert-equal
 (shen-cl.compile-expression [set Sym Value] [Sym Value])
 [(shen-cl.qualify-op set) Sym Value])

(assert-equal
 (shen-cl.kl->lisp [freeze [print "hello"]])
 [(shen-cl.kl freeze) [(shen-cl.qualify-op print) "hello"]])

(assert-equal
 (shen-cl.kl->lisp [fail])
 [(shen-cl.qualify-op fail)])

(assert-equal
 (shen-cl.kl->lisp [blah 1 2])
 [(shen-cl.qualify-op blah) 1 2])

(assert-equal
 (shen-cl.kl->lisp 1)
 1)

(assert-equal
 (shen-cl.kl->lisp "string")
 "string")

(assert-equal
 (shen-cl.kl->lisp [defun some-name [A B C] [cons symbol [+ A B]]])
 [(shen-cl.cl defun) (shen-cl.qualify-op some-name) [A B C] [(shen-cl.cl cons) [(shen-cl.cl quote) symbol] [shen-cl.add A B]]])

(assert-equal
 (shen-cl.compile-expression [F 1 2 3] [F])
 [(shen-cl.cl funcall) [(shen-cl.cl funcall) [(shen-cl.cl funcall) F 1] 2] 3])

(assert-equal
 (shen-cl.kl->lisp [+ 1])
 [(shen-cl.cl funcall) [(shen-cl.kl lambda) Y [(shen-cl.kl lambda) Z [shen-cl.add Y Z]]] 1])

(define takes-3-args
  X Y Z -> X)

(define takes-0-args -> 0)

(assert-equal
 (shen-cl.compile-expression [takes-3-args A B] [A B])
 [(shen-cl.cl funcall) [(shen-cl.cl funcall) [(shen-cl.kl lambda) X [(shen-cl.kl lambda) Y [(shen-cl.kl lambda) Z [(shen-cl.qualify-op takes-3-args) X Y Z]]]] A] B])

(assert-equal
 (shen-cl.compile-expression [takes-3-args X Y Z symbol W] [X Y Z W])
 [(shen-cl.cl funcall) [(shen-cl.cl funcall) [(shen-cl.qualify-op takes-3-args) X Y Z] [(shen-cl.cl quote) symbol]] W])

(assert-equal
 (shen-cl.kl->lisp [takes-0-args])
 [(shen-cl.qualify-op takes-0-args)])

(assert-equal
 (shen-cl.kl->lisp [takes-0-args 1])
 [(shen-cl.cl funcall) [(shen-cl.qualify-op takes-0-args)] 1])

(assert-equal
 (shen-cl.kl->lisp [takes-?-args])
 [(shen-cl.qualify-op takes-?-args)])

(assert-equal
 (shen-cl.kl->lisp [takes-?-args 1 2 3])
 [(shen-cl.qualify-op takes-?-args) 1 2 3])

(assert-equal
 (shen-cl.kl->lisp [if [= 1 2] 1 2])
 [(shen-cl.cl if) [shen-cl.numeric-equal 1 2] 1 2])

(assert-equal
 (shen-cl.kl->lisp [cond [[= 1 2] 1] [[> 1 2] 2] [[= [] val] 0] [true 3]])
 [(shen-cl.cl cond)
     [[shen-cl.numeric-equal 1 2] 1]
     [[(shen-cl.cl >) 1 2] 2]
     [[(shen-cl.cl null) [(shen-cl.cl quote) val]] 0]
     [(shen-cl.cl t) 3]])

\\ Constant-test folding: an `if` with a literal true/false test collapses
\\ to the taken branch (ported from Shen/Scheme's emit-if).
(assert-equal
 (shen-cl.kl->lisp [if true 1 2])
 1)

(assert-equal
 (shen-cl.kl->lisp [if false 1 2])
 2)

\\ In a cond, a literal-false clause is dropped and a literal-true clause is
\\ emitted as the CL `t` fallthrough, dropping any (dead) trailing clauses.
(assert-equal
 (shen-cl.kl->lisp [cond [false 1] [true 2] [[> 1 2] 3]])
 [(shen-cl.cl cond) [(shen-cl.cl t) 2]])

(assert-equal
 (shen-cl.kl->lisp [cond [false 1]])
 [(shen-cl.cl cond) [(shen-cl.cl t) [simple-error "condition failure"]]])

(assert-equal
 (shen-cl.optimise-boolean-check [shen-cl.equal? x [(shen-cl.cl quote) [1 2]]])
 [shen-cl.absequal x [(shen-cl.cl quote) [1 2]]])

(assert-equal
 (shen-cl.optimise-boolean-check [shen-cl.equal? [(shen-cl.cl quote) [1 2]] x])
 [shen-cl.absequal [(shen-cl.cl quote) [1 2]] x])

(assert-equal
 (shen-cl.optimise-boolean-check [shen-cl.equal? x [(shen-cl.cl quote) symbol]])
 [(shen-cl.cl eq) x [(shen-cl.cl quote) symbol]])

\\ (thaw Exp) compiles to a direct funcall of the thunk, not a call through
\\ the `thaw` function (ported from Shen/Scheme).
(assert-equal
 (shen-cl.kl->lisp [thaw F])
 [(shen-cl.cl funcall) [(shen-cl.cl quote) F]])

\\ A list of constants is built once, as quoted data, so that a large literal
\\ does not become a huge function.
(assert-equal
 (shen-cl.kl->lisp [cons 1 [cons 2 []]])
 [(shen-cl.cl quote) [1 2]])

\\ A computed element is consed onto the constant tail.
(assert-equal
 (shen-cl.compile-expression [cons X [cons 2 []]] [X])
 [(shen-cl.cl cons) X [(shen-cl.cl quote) [2]]])

\\ (length X) compiles to CL's optimised LIST-LENGTH instead of the
\\ kernel's recursive length (ported from the official S41.1 backend).
(assert-equal
 (shen-cl.compile-expression [length X] [X])
 [(shen-cl.cl list-length) X])

(set shen-cl.*compiling-shen-sources* true)

(assert-equal
 (shen-cl.kl->lisp [trap-error [value varname] [lambda E default]])
 (shen-cl.kl->lisp [shen-cl.value/or varname [freeze default]]))

(assert-equal
 (shen-cl.kl->lisp [trap-error [<-address Var [+ 10 10]] [lambda E default]])
 (shen-cl.kl->lisp [shen-cl.<-address/or Var [+ 10 10] [freeze default]]))

(assert-equal
 (shen-cl.kl->lisp [trap-error [<-vector Var [+ 10 10]] [lambda E default]])
 (shen-cl.kl->lisp [shen-cl.<-vector/or Var [+ 10 10] [freeze default]]))

(assert-equal
 (shen-cl.kl->lisp [trap-error [get Var prop Dict] [lambda E default]])
 (shen-cl.kl->lisp [shen-cl.get/or Var prop Dict [freeze default]]))

(assert-equal
  (shen-cl.compile-expression [X 1 2 3] [X])
  [(shen-cl.cl funcall) [(shen-cl.cl funcall) [(shen-cl.cl funcall) X 1] 2] 3])

(assert-equal
  (shen-cl.kl->lisp [let T 1 [+ T T]])
  [(shen-cl.cl let) [[SHEN-CL.SAFE-T 1]] [shen-cl.add SHEN-CL.SAFE-T SHEN-CL.SAFE-T]])

(assert-equal
  (shen-cl.kl->lisp [let NIL 1 [+ NIL NIL]])
  [(shen-cl.cl let) [[SHEN-CL.SAFE-NIL 1]] [shen-cl.add SHEN-CL.SAFE-NIL SHEN-CL.SAFE-NIL]])

(if (= (language) "Common Lisp")
    (do
      (assert-equal
        (shen-cl.kl->lisp [lisp. "(+ 1 2)"])
        [+ 1 2])

      (assert-equal
        (shen-cl.kl->lisp [lisp. "symbol"])
        (shen-cl.cl symbol))

      (assert-equal
        (shen-cl.kl->lisp [lisp. "(lambda () 1)"])
        [(shen-cl.cl lambda) [] 1]))
    skip)

  (data $alcotest_cwd "/")

  (func (export "caml_sys_getcwd") (param (ref eq)) (result (ref eq))
    (array.new_data $String $alcotest_cwd (i32.const 0) (i32.const 1)))

  (func (export "alcotest_before_test")
    (param (ref eq)) (param (ref eq)) (param (ref eq)) (result (ref eq))
    (global.get $unit))

  (func (export "alcotest_after_test") (param (ref eq)) (param (ref eq))
    (result (ref eq))
    (global.get $unit))

  (func (export "ocaml_alcotest_get_terminal_dimensions") (param (ref eq))
    (result (ref eq))
    (ref.i31 (i32.const 0)))

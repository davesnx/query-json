  (type $Z (sub final (struct (field $big externref))))

  (import "runtime" "caml_exn_Division_by_zero" (global $caml_exn_Division_by_zero (ref eq)))
  (import "js_runtime" "z_of_int" (func $js_z_of_int (param i32) (result externref)))
  (import "js_runtime" "z_of_int64" (func $js_z_of_int64 (param i64) (result i32 i32 externref)))
  (import "js_runtime" "z_of_int32" (func $js_z_of_int32 (param i32) (result i32 i32 externref)))
  (import "js_runtime" "z_of_float" (func $js_z_of_float (param f64) (result i32 i32 externref)))
  (import "js_runtime" "z_to_int" (func $js_z_to_int (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_to_int64" (func $js_z_to_int64 (param externref) (result i32 i64)))
  (import "js_runtime" "z_to_int64_unsigned" (func $js_z_to_int64_unsigned (param externref) (result i32 i64)))
  (import "js_runtime" "z_to_int32" (func $js_z_to_int32 (param externref) (result i32 i32)))
  (import "js_runtime" "z_to_int32_unsigned" (func $js_z_to_int32_unsigned (param externref) (result i32 i32)))
  (import "js_runtime" "z_fits_int" (func $js_z_fits_int (param externref) (result i32)))
  (import "js_runtime" "z_fits_signed" (func $js_z_fits_signed (param externref i32) (result i32)))
  (import "js_runtime" "z_fits_unsigned" (func $js_z_fits_unsigned (param externref i32) (result i32)))
  (import "js_runtime" "z_format" (func $js_z_format (param i32 externref) (result i32 i32 externref)))
  (import "js_runtime" "z_of_substring_base" (func $js_z_of_substring_base (param i32 i32 i32 i32) (result i32 i32 externref)))
  (import "js_runtime" "z_neg" (func $js_z_neg (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_abs" (func $js_z_abs (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_succ" (func $js_z_succ (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_pred" (func $js_z_pred (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_lognot" (func $js_z_lognot (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_sqrt" (func $js_z_sqrt (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_popcount" (func $js_z_popcount (param externref) (result i32 i32 externref)))
  (import "js_runtime" "z_add" (func $js_z_add (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_sub" (func $js_z_sub (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_mul" (func $js_z_mul (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_div" (func $js_z_div (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_rem" (func $js_z_rem (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_cdiv" (func $js_z_cdiv (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_fdiv" (func $js_z_fdiv (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_divisible" (func $js_z_divisible (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_logand" (func $js_z_logand (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_logor" (func $js_z_logor (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_logxor" (func $js_z_logxor (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_gcd" (func $js_z_gcd (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_hamdist" (func $js_z_hamdist (param externref externref) (result i32 i32 externref)))
  (import "js_runtime" "z_shift_left" (func $js_z_shift_left (param externref i32) (result i32 i32 externref)))
  (import "js_runtime" "z_shift_right" (func $js_z_shift_right (param externref i32) (result i32 i32 externref)))
  (import "js_runtime" "z_shift_right_trunc" (func $js_z_shift_right_trunc (param externref i32) (result i32 i32 externref)))
  (import "js_runtime" "z_pow" (func $js_z_pow (param externref i32) (result i32 i32 externref)))
  (import "js_runtime" "z_root" (func $js_z_root (param externref i32) (result i32 i32 externref)))
  (import "js_runtime" "z_extract" (func $js_z_extract (param externref i32 i32) (result i32 i32 externref)))
  (import "js_runtime" "z_compare" (func $js_z_compare (param externref externref) (result i32)))
  (import "js_runtime" "z_equal" (func $js_z_equal (param externref externref) (result i32)))
  (import "js_runtime" "z_sign" (func $js_z_sign (param externref) (result i32)))
  (import "js_runtime" "z_hash" (func $js_z_hash (param externref) (result i32)))
  (import "js_runtime" "z_numbits" (func $js_z_numbits (param externref) (result i32)))
  (import "js_runtime" "z_trailing_zeros" (func $js_z_trailing_zeros (param externref) (result i32)))
  (import "js_runtime" "z_size" (func $js_z_size (param externref) (result i32)))
  (import "js_runtime" "z_testbit" (func $js_z_testbit (param externref i32) (result i32)))

  (func $z_in (param $v (ref eq)) (result externref)
    (if (ref.test (ref i31) (local.get $v))
      (then (return_call $js_z_of_int (call $int (local.get $v)))))
    (struct.get $Z $big (ref.cast (ref $Z) (local.get $v))))

  (data $ml_z_overflow "ml_z_overflow")

  (func $z_raise_overflow (result (ref eq))
    (local $named (ref null $Named))
    (local $name (ref $String))
    (local.set $name
      (array.new_data $String $ml_z_overflow (i32.const 0) (i32.const 13)))
    (local.set $named (global.get $named_values))
    (loop $next
      (if (ref.is_null (local.get $named)) (then (unreachable)))
      (if
        (call $int
          (call $string_eq (struct.get $Named $name (local.get $named))
            (local.get $name)))
        (then
          (return_call $caml_raise
            (struct.get $Named $value (local.get $named)))))
      (local.set $named (struct.get $Named $next (local.get $named)))
      (br $next))
    (unreachable))

  (func $z_out (param $kind i32) (param $n i32) (param $big externref)
    (result (ref eq))
    (block $is_big
      (block $is_small
        (block $division_by_zero
          (block $overflow
            (block $invalid_argument
              (block $failure
                (block $string
                  (br_table $is_big $is_small $division_by_zero $overflow
                    $invalid_argument $failure $string $failure
                    (local.get $kind)))
                (return_call $of_memory (local.get $n)))
              (return_call $caml_failwith (call $of_memory (local.get $n))))
            (return_call $caml_invalid_argument
              (call $of_memory (local.get $n))))
          (return_call $z_raise_overflow))
        (return_call $caml_raise (global.get $caml_exn_Division_by_zero)))
      (return (ref.i31 (local.get $n))))
    (struct.new $Z (local.get $big)))

  (func $z_compare (param $a (ref eq)) (param $b (ref eq)) (result i32)
    (return_call $js_z_compare
      (call $z_in (local.get $a)) (call $z_in (local.get $b))))

  (func $z_hash (param $v (ref eq)) (result i32)
    (return_call $js_z_hash
      (struct.get $Z $big (ref.cast (ref $Z) (local.get $v)))))

  (func (export "ml_z_init") (param (ref eq)) (result (ref eq))
    (global.get $unit))

  (func (export "ml_z_mul_overflows") (param $a (ref eq)) (param $b (ref eq))
    (result (ref eq))
    (local $p i64)
    (local.set $p
      (i64.mul (i64.extend_i32_s (call $int (local.get $a)))
        (i64.extend_i32_s (call $int (local.get $b)))))
    (ref.i31
      (i32.or (i64.lt_s (local.get $p) (i64.const -0x40000000))
        (i64.gt_s (local.get $p) (i64.const 0x3fffffff)))))

  (func (export "ml_z_neg") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_neg (call $z_in (local.get $a)))))
  (func (export "ml_z_abs") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_abs (call $z_in (local.get $a)))))
  (func (export "ml_z_succ") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_succ (call $z_in (local.get $a)))))
  (func (export "ml_z_pred") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_pred (call $z_in (local.get $a)))))
  (func (export "ml_z_lognot") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_lognot (call $z_in (local.get $a)))))
  (func (export "ml_z_sqrt") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_sqrt (call $z_in (local.get $a)))))
  (func (export "ml_z_popcount") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_popcount (call $z_in (local.get $a)))))
  (func (export "ml_z_to_int") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_to_int (call $z_in (local.get $a)))))

  (func (export "ml_z_add") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_add (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_sub") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_sub (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_mul") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_mul (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_div") (export "ml_z_divexact")
    (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_div (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_rem") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_rem (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_cdiv") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_cdiv (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_fdiv") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_fdiv (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_divisible") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_divisible (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_logand") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_logand (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_logor") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_logor (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_logxor") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_logxor (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_gcd") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_gcd (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_hamdist") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_hamdist (call $z_in (local.get $a)) (call $z_in (local.get $b)))))

  (func (export "ml_z_div_rem") (param $a (ref eq)) (param $b (ref eq))
    (result (ref eq))
    (local $q (ref eq))
    (if (call $js_z_equal (call $z_in (local.get $b)) (call $js_z_of_int (i32.const 0)))
      (then (return_call $caml_raise (global.get $caml_exn_Division_by_zero))))
    (local.set $q
      (call $z_out
        (call $js_z_div (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
    (array.new_fixed $Gen_block 3 (ref.i31 (i32.const 0)) (local.get $q)
      (call $z_out
        (call $js_z_rem (call $z_in (local.get $a)) (call $z_in (local.get $b))))))

  (func (export "ml_z_shift_left") (param $a (ref eq)) (param $n (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_shift_left (call $z_in (local.get $a)) (call $int (local.get $n)))))
  (func (export "ml_z_shift_right") (param $a (ref eq)) (param $n (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_shift_right (call $z_in (local.get $a)) (call $int (local.get $n)))))
  (func (export "ml_z_shift_right_trunc") (param $a (ref eq)) (param $n (ref eq))
    (result (ref eq))
    (return_call $z_out
      (call $js_z_shift_right_trunc (call $z_in (local.get $a))
        (call $int (local.get $n)))))
  (func (export "ml_z_pow") (param $a (ref eq)) (param $n (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_pow (call $z_in (local.get $a)) (call $int (local.get $n)))))
  (func (export "ml_z_root") (param $a (ref eq)) (param $n (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_root (call $z_in (local.get $a)) (call $int (local.get $n)))))
  (func (export "ml_z_extract") (export "ml_z_extract_small")
    (param $a (ref eq)) (param $off (ref eq)) (param $len (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_extract (call $z_in (local.get $a)) (call $int (local.get $off))
        (call $int (local.get $len)))))

  (func (export "ml_z_compare") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (ref.i31
      (call $js_z_compare (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_equal") (param $a (ref eq)) (param $b (ref eq)) (result (ref eq))
    (ref.i31
      (call $js_z_equal (call $z_in (local.get $a)) (call $z_in (local.get $b)))))
  (func (export "ml_z_sign") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_sign (call $z_in (local.get $a)))))
  (func (export "ml_z_numbits") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_numbits (call $z_in (local.get $a)))))
  (func (export "ml_z_trailing_zeros") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_trailing_zeros (call $z_in (local.get $a)))))
  (func (export "ml_z_size") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_size (call $z_in (local.get $a)))))
  (func (export "ml_z_testbit") (param $a (ref eq)) (param $n (ref eq)) (result (ref eq))
    (ref.i31
      (call $js_z_testbit (call $z_in (local.get $a)) (call $int (local.get $n)))))
  (func (export "ml_z_fits_int") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_fits_int (call $z_in (local.get $a)))))
  (func (export "ml_z_fits_int32") (export "ml_z_fits_nativeint")
    (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_fits_signed (call $z_in (local.get $a)) (i32.const 32))))
  (func (export "ml_z_fits_int64") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_fits_signed (call $z_in (local.get $a)) (i32.const 64))))
  (func (export "ml_z_fits_int32_unsigned") (export "ml_z_fits_nativeint_unsigned")
    (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_fits_unsigned (call $z_in (local.get $a)) (i32.const 32))))
  (func (export "ml_z_fits_int64_unsigned") (param $a (ref eq)) (result (ref eq))
    (ref.i31 (call $js_z_fits_unsigned (call $z_in (local.get $a)) (i32.const 64))))

  (func (export "ml_z_of_int64") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_of_int64
        (struct.get $Int64 0 (ref.cast (ref $Int64) (local.get $a))))))
  (func (export "ml_z_of_int32") (export "ml_z_of_nativeint")
    (param $a (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_of_int32
        (struct.get $Int32 0 (ref.cast (ref $Int32) (local.get $a))))))
  (func (export "ml_z_of_float") (param $a (ref eq)) (result (ref eq))
    (return_call $z_out (call $js_z_of_float (call $float (local.get $a)))))

  (func $z_int64 (param $ok i32) (param $x i64) (result (ref eq))
    (if (i32.eqz (local.get $ok)) (then (return_call $z_raise_overflow)))
    (struct.new $Int64 (local.get $x)))
  (func $z_int32 (param $ok i32) (param $x i32) (result (ref eq))
    (if (i32.eqz (local.get $ok)) (then (return_call $z_raise_overflow)))
    (struct.new $Int32 (local.get $x)))
  (func (export "ml_z_to_int64") (param $a (ref eq)) (result (ref eq))
    (return_call $z_int64 (call $js_z_to_int64 (call $z_in (local.get $a)))))
  (func (export "ml_z_to_int64_unsigned") (param $a (ref eq)) (result (ref eq))
    (return_call $z_int64
      (call $js_z_to_int64_unsigned (call $z_in (local.get $a)))))
  (func (export "ml_z_to_int32") (export "ml_z_to_nativeint")
    (param $a (ref eq)) (result (ref eq))
    (return_call $z_int32 (call $js_z_to_int32 (call $z_in (local.get $a)))))
  (func (export "ml_z_to_int32_unsigned") (export "ml_z_to_nativeint_unsigned")
    (param $a (ref eq)) (result (ref eq))
    (return_call $z_int32
      (call $js_z_to_int32_unsigned (call $z_in (local.get $a)))))

  (func (export "ml_z_format") (param $f (ref eq)) (param $a (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_format (call $string_to_memory (local.get $f))
        (call $z_in (local.get $a)))))

  (func (export "ml_z_of_substring_base") (param $base (ref eq)) (param $s (ref eq))
    (param $pos (ref eq)) (param $len (ref eq)) (result (ref eq))
    (return_call $z_out
      (call $js_z_of_substring_base (call $int (local.get $base))
        (call $string_to_memory (local.get $s)) (call $int (local.get $pos))
        (call $int (local.get $len)))))

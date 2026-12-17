const MIN_INT = -(1n << 30n);
const MAX_INT = (1n << 30n) - 1n;
const BIG = 0;
const SMALL = 1;
const DIVISION_BY_ZERO = 2;
const OVERFLOW = 3;
const INVALID_ARGUMENT = 4;
const STRING = 6;

function fitsSigned(x, bits) {
  const half = 1n << BigInt(bits - 1);
  return x >= -half && x < half;
}

function fitsUnsigned(x, bits) {
  return x >= 0n && x < 1n << BigInt(bits);
}

function abs(x) {
  return x < 0n ? -x : x;
}

function numbits(x) {
  return x === 0n ? 0 : abs(x).toString(2).length;
}

function trailingZeros(x) {
  if (x === 0n) return 0x3fffffff;
  let n = 0;
  for (let y = abs(x); (y & 1n) === 0n; y >>= 1n) n++;
  return n;
}

function popcount(x) {
  let n = 0;
  for (const digit of x.toString(2)) if (digit === "1") n++;
  return n;
}

function floorDiv(a, b) {
  const q = a / b;
  return (a % b !== 0n) && ((a < 0n) !== (b < 0n)) ? q - 1n : q;
}

function ceilDiv(a, b) {
  const q = a / b;
  return (a % b !== 0n) && ((a < 0n) === (b < 0n)) ? q + 1n : q;
}

function gcd(a, b) {
  a = abs(a);
  b = abs(b);
  while (b !== 0n) [a, b] = [b, a % b];
  return a;
}

function sqrt(x) {
  if (x < 2n) return x;
  let r = BigInt(Math.floor(Math.sqrt(Number(x))));
  while (r * r > x) r = (r + x / r) >> 1n;
  while ((r + 1n) * (r + 1n) <= x) r++;
  return r;
}

function root(x, n) {
  const negative = x < 0n;
  const m = abs(x);
  if (m < 2n) return x;
  let lo = 0n;
  let hi = 1n << BigInt(Math.ceil(numbits(m) / n) + 1);
  while (lo < hi) {
    const mid = (lo + hi + 1n) >> 1n;
    if (mid ** BigInt(n) <= m) lo = mid;
    else hi = mid - 1n;
  }
  return negative ? -lo : lo;
}

function mix(h, d) {
  d = Math.imul(d, 0xcc9e2d51);
  d = (d << 15) | (d >>> 17);
  d = Math.imul(d, 0x1b873593);
  h ^= d;
  h = (h << 13) | (h >>> 19);
  return (Math.imul(h, 5) + 0xe6546b64) | 0;
}

function hash(x) {
  if (fitsSigned(x, 63)) {
    const d = BigInt.asIntN(64, 2n * x + 1n);
    return Number(BigInt.asIntN(32, (d >> 32n) ^ (d >> 63n) ^ d));
  }
  let acc = 0;
  for (let m = abs(x); m !== 0n; m >>= 64n) {
    acc = mix(acc, Number(BigInt.asIntN(32, m)));
    acc = mix(acc, Number(BigInt.asIntN(32, m >> 32n)));
  }
  return x < 0n ? (acc + 1) | 0 : acc;
}

function compare(a, b) {
  return a < b ? -1 : a > b ? 1 : 0;
}

export function zarith({ memory }) {
  function readString(length) {
    return String.fromCharCode(...new Uint8Array(memory.buffer, 0, length));
  }

  function writeString(s) {
    const missing = s.length - memory.buffer.byteLength;
    if (missing > 0) memory.grow(Math.ceil(missing / 65536));
    new Uint8Array(memory.buffer).set(Uint8Array.from(s, c => c.charCodeAt(0)));
    return s.length;
  }

  function z(x) {
    return x >= MIN_INT && x <= MAX_INT ? [SMALL, Number(x), null] : [BIG, 0, x];
  }

  const small = n => [SMALL, n, null];
  const raise = kind => [kind, 0, null];
  const invalidArgument = message => [INVALID_ARGUMENT, writeString(message), null];
  const string = s => [STRING, writeString(s), null];
  const nonZero = (b, f) => (b === 0n ? raise(DIVISION_BY_ZERO) : z(f()));
  const fits = (ok, x) => (ok ? [1, x] : [0, x]);

  function shift(name, count, f) {
    return count < 0
      ? invalidArgument(`Z.${name}: count argument must be positive`)
      : z(f(BigInt(count)));
  }

  function toInt(x, ok) {
    return ok ? small(Number(x)) : raise(OVERFLOW);
  }

  function format(fmt, x) {
    let i = 0;
    while (fmt[i] === "%") i++;
    let alt = false, pad = " ", left = false, sign = "";
    for (; ; i++) {
      const c = fmt[i];
      if (c === "#") alt = true;
      else if (c === "0") pad = "0";
      else if (c === "-") left = true;
      else if (c === " " || c === "+") sign = c;
      else break;
    }
    if (x < 0n) sign = "-";
    let width = 0;
    for (; fmt[i] >= "0" && fmt[i] <= "9"; i++) width = 10 * width + Number(fmt[i]);
    const conversion = fmt[i];
    const base = { i: 10, d: 10, u: 10, b: 2, o: 8, x: 16, X: 16 }[conversion];
    if (base === undefined) return invalidArgument("Z.format: invalid format");
    const prefix = alt && base !== 10 ? "0" + conversion : "";
    let digits = abs(x).toString(base);
    if (conversion === "X") digits = digits.toUpperCase();
    if (left) pad = " ";
    if (pad === " ") {
      const s = sign + prefix + digits;
      return string(left ? s.padEnd(width) : s.padStart(width));
    }
    const zeros = width - prefix.length - sign.length;
    return string(sign + prefix + digits.padStart(zeros, "0"));
  }

  function ofSubstringBase(base, length, pos, len) {
    const s = readString(length);
    if (pos < 0 || len < 0 || length < pos + len) {
      return invalidArgument("Z.of_substring_base: invalid offset or length");
    }
    const end = pos + len;
    const at = i => (i < length ? s[i] : "\0");
    let d = pos;
    let negative = false;
    if (at(d) === "-") { negative = true; d++; }
    if (at(d) === "+") d++;
    if (base === 0) {
      base = 10;
      if (at(d) === "0") {
        const c = at(d + 1);
        if (c === "o" || c === "O") { base = 8; d += 2; }
        else if (c === "x" || c === "X") { base = 16; d += 2; }
        else if (c === "b" || c === "B") { base = 2; d += 2; }
      }
    }
    if (base < 2 || base > 16) {
      return invalidArgument("Z.of_substring_base: base must be between 2 and 16");
    }
    if (at(d) === "_") return invalidArgument("Z.of_substring_base: invalid digit");
    let value = 0n;
    const b = BigInt(base);
    for (let i = d; i < end; i++) {
      const c = s[i];
      if (c === "_") continue;
      const digit = parseInt(c, 16);
      if (!(digit < base)) return invalidArgument("Z.of_substring_base: invalid digit");
      value = value * b + BigInt(digit);
    }
    return z(negative ? -value : value);
  }

  return {
    z_of_int: n => BigInt(n),
    z_of_int64: n => z(n),
    z_of_int32: n => z(BigInt(n)),
    z_of_float: x =>
      Number.isFinite(x) ? z(BigInt(Math.trunc(x))) : raise(OVERFLOW),
    z_to_int: x => toInt(x, x >= MIN_INT && x <= MAX_INT),
    z_to_int64: x => fits(fitsSigned(x, 64), BigInt.asIntN(64, x)),
    z_to_int64_unsigned: x => fits(fitsUnsigned(x, 64), BigInt.asIntN(64, x)),
    z_to_int32: x => fits(fitsSigned(x, 32), Number(BigInt.asIntN(32, x))),
    z_to_int32_unsigned: x =>
      fits(fitsUnsigned(x, 32), Number(BigInt.asIntN(32, x))),
    z_fits_int: x => (x >= MIN_INT && x <= MAX_INT ? 1 : 0),
    z_fits_signed: (x, bits) => (fitsSigned(x, bits) ? 1 : 0),
    z_fits_unsigned: (x, bits) => (fitsUnsigned(x, bits) ? 1 : 0),
    z_format: (length, x) => format(readString(length), x),
    z_of_substring_base: ofSubstringBase,
    z_neg: a => z(-a),
    z_abs: a => z(abs(a)),
    z_succ: a => z(a + 1n),
    z_pred: a => z(a - 1n),
    z_add: (a, b) => z(a + b),
    z_sub: (a, b) => z(a - b),
    z_mul: (a, b) => z(a * b),
    z_div: (a, b) => nonZero(b, () => a / b),
    z_rem: (a, b) => nonZero(b, () => a % b),
    z_cdiv: (a, b) => nonZero(b, () => ceilDiv(a, b)),
    z_fdiv: (a, b) => nonZero(b, () => floorDiv(a, b)),
    z_divisible: (a, b) => small(b === 0n ? (a === 0n ? 1 : 0) : (a % b === 0n ? 1 : 0)),
    z_logand: (a, b) => z(a & b),
    z_logor: (a, b) => z(a | b),
    z_logxor: (a, b) => z(a ^ b),
    z_lognot: a => z(~a),
    z_shift_left: (a, n) => shift("shift_left", n, n => a << n),
    z_shift_right: (a, n) => shift("shift_right", n, n => a >> n),
    z_shift_right_trunc: (a, n) =>
      shift("shift_right_trunc", n, n => (a < 0n ? -(-a >> n) : a >> n)),
    z_compare: (a, b) => compare(a, b),
    z_equal: (a, b) => (a === b ? 1 : 0),
    z_sign: a => compare(a, 0n),
    z_hash: hash,
    z_gcd: (a, b) => z(gcd(a, b)),
    z_pow: (a, n) =>
      n < 0 ? invalidArgument("Z.pow: exponent must be nonnegative") : z(a ** BigInt(n)),
    z_sqrt: a =>
      a < 0n ? invalidArgument("Z.sqrt: square root of a negative number") : z(sqrt(a)),
    z_root(a, n) {
      if (n <= 0) return invalidArgument("Z.root: exponent must be positive");
      if (a < 0n && n % 2 === 0) {
        return invalidArgument("Z.root: even root of a negative number");
      }
      return z(root(a, n));
    },
    z_numbits: a => numbits(a),
    z_trailing_zeros: a => trailingZeros(a),
    z_popcount: a => (a < 0n ? raise(OVERFLOW) : small(popcount(a))),
    z_hamdist(a, b) {
      if ((a < 0n) !== (b < 0n)) return raise(OVERFLOW);
      if (a < 0n) return invalidArgument("Z.hamdist: negative arguments");
      return small(popcount(a ^ b));
    },
    z_size: a => Math.max(1, Math.ceil(numbits(a) / 64)),
    z_testbit: (a, n) => Number((a >> BigInt(n)) & 1n),
    z_extract: (a, off, len) =>
      z((a >> BigInt(off)) & ((1n << BigInt(len)) - 1n)),
  };
}

function dayOfYear(year, month, day) {
  return (Date.UTC(year, month, day) - Date.UTC(year, 0, 1)) / 86400000;
}

function isDst(date) {
  const year = date.getFullYear();
  const january = new Date(year, 0, 1).getTimezoneOffset();
  const july = new Date(year, 6, 1).getTimezoneOffset();
  return date.getTimezoneOffset() < Math.max(january, july) ? 1 : 0;
}

function gmtime(date) {
  return [
    date.getUTCSeconds(), date.getUTCMinutes(), date.getUTCHours(),
    date.getUTCDate(), date.getUTCMonth(), date.getUTCFullYear() - 1900,
    date.getUTCDay(),
    dayOfYear(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()), 0,
  ];
}

function localtime(date) {
  return [
    date.getSeconds(), date.getMinutes(), date.getHours(),
    date.getDate(), date.getMonth(), date.getFullYear() - 1900,
    date.getDay(),
    dayOfYear(date.getFullYear(), date.getMonth(), date.getDate()), isDst(date),
  ];
}

export function unix({ memory, env }) {
  const entries = Object.entries(env).map(([k, v]) => `${k}=${v}`);

  function writeText(s) {
    const bytes = new TextEncoder().encode(s);
    const missing = bytes.length - memory.buffer.byteLength;
    if (missing > 0) memory.grow(Math.ceil(missing / 65536));
    new Uint8Array(memory.buffer).set(bytes);
    return bytes.length;
  }

  return {
    unix_environment_size: () => entries.length,
    unix_environment_entry: i => writeText(entries[i]),
    unix_gettimeofday: () => Date.now() / 1000,
    unix_gmtime: t => gmtime(new Date(Math.trunc(t) * 1000)),
    unix_localtime: t => localtime(new Date(Math.trunc(t) * 1000)),
    unix_mktime(sec, min, hour, mday, mon, year) {
      const date = new Date(2000, 0, 1);
      date.setFullYear(year + 1900, mon, mday);
      date.setHours(hour, min, sec, 0);
      return [date.getTime() / 1000, ...localtime(date)];
    },
  };
}

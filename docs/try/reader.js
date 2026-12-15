// This adapter is also used by the comparison with the native program.
"use strict";

function read(module, source) {
  const bytes = new TextEncoder().encode(source);
  // A fresh instance bounds the lifetime of the document and any cached work.
  const w = new WebAssembly.Instance(module, {}).exports;
  if (bytes.length > w.capacity()) return { error: "Use at most 16 KiB of text." };
  new Uint8Array(w.memory.buffer, w.input(), bytes.length).set(bytes);
  const status = w.run(bytes.length);
  // run() may have grown memory, so take a new view of the buffer.
  const text = new TextDecoder("utf-8", {fatal: true}).decode(
    new Uint8Array(w.memory.buffer, w.output(), w.length())
  );
  return status ? { error: text } : { reading: JSON.parse(text) };
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = { read };
} else {
  self.onmessage = async ({ data }) => {
    try {
      const program = await ready;
      if (!program) {
        postMessage({ error: "Couldn’t load the reader. Check your connection and try again.", reload: true });
        return;
      }
      postMessage({ started: true });
      postMessage(read(program, data));
    } catch {
      postMessage({ error: "The reader couldn’t finish. Try a smaller part of the argument.", reload: true });
    }
  };
  const ready = fetch("reader.wasm?v=1", { credentials: "omit" })
    .then(r => {
      if (!r.ok) throw new Error("Missing module");
      return r.arrayBuffer();
    })
    .then(bytes => WebAssembly.compile(bytes))
    .catch(() => null);
}

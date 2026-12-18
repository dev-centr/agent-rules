/**
 * Minimal KDL 2 reader for bootstrap-org profile files.
 * Supports: // and /* *\/ comments, /- slashdash, "strings", """multiline""",
 * #"raw"# strings, bare identifier strings, #true/#false/#null (and bare true/false),
 * numbers, (type) annotations, key=value properties, and name "id" { children }.
 */

const NON_IDENT_CHARS = new Set([
  " ", "\t", "\r", "\n", "\u000b", "\u000c", "\u0085", "\u00a0",
  "(", ")", "{", "}", "[", "]", "/", "\\", "\"", "#", ";", "=",
]);

function isIdentChar(ch) {
  return ch != null && !NON_IDENT_CHARS.has(ch) && !/\s/.test(ch);
}

function skipCommentBlock(src, i) {
  let depth = 1;
  i += 2;
  while (i < src.length && depth > 0) {
    if (src[i] === "/" && src[i + 1] === "*") {
      depth++;
      i += 2;
    } else if (src[i] === "*" && src[i + 1] === "/") {
      depth--;
      i += 2;
    } else {
      i++;
    }
  }
  return i;
}

function skipWsAndComments(src, i, { allowNewlines = true } = {}) {
  while (i < src.length) {
    const ch = src[i];
    if (ch === "/" && src[i + 1] === "/") {
      while (i < src.length && src[i] !== "\n") i++;
      continue;
    }
    if (ch === "/" && src[i + 1] === "*") {
      i = skipCommentBlock(src, i);
      continue;
    }
    if (ch === "\\" && allowNewlines) {
      i++;
      continue;
    }
    if (ch === "\\") {
      // Line continuation inside node line
      let j = i + 1;
      while (j < src.length && (src[j] === " " || src[j] === "\t" || src[j] === "\r")) j++;
      if (src[j] === "/" && src[j + 1] === "/") {
        while (j < src.length && src[j] !== "\n") j++;
      }
      if (src[j] === "\n") {
        i = j + 1;
        continue;
      }
      break;
    }
    if (ch === "\n" || ch === "\r") {
      if (!allowNewlines) break;
      i++;
      continue;
    }
    if (ch === " " || ch === "\t" || /\s/.test(ch)) {
      i++;
      continue;
    }
    break;
  }
  return i;
}

function parseQuotedString(src, i) {
  if (src.startsWith('"""', i)) {
    i += 3;
    if (src[i] === "\r" && src[i + 1] === "\n") i += 2;
    else if (src[i] === "\n") i += 1;
    const start = i;
    while (i < src.length && !src.startsWith('"""', i)) {
      if (src[i] === "\\") i += 2;
      else i++;
    }
    const raw = src.slice(start, i);
    // Strip common trailing-line indentation per KDL 2 spec
    const lines = raw.replace(/\r\n/g, "\n").split("\n");
    const last = lines[lines.length - 1];
    const indentMatch = /^[ \t]*$/.test(last) ? last : "";
    const bodyLines = indentMatch ? lines.slice(0, -1) : lines;
    const trimmed = bodyLines
      .map((l) => (indentMatch && l.startsWith(indentMatch) ? l.slice(indentMatch.length) : l))
      .join("\n");
    return { value: trimmed.trim(), end: i + 3 };
  }
  i++;
  let out = "";
  while (i < src.length && src[i] !== "\"") {
    if (src[i] === "\\") {
      i++;
      const esc = src[i];
      if (esc === "n") out += "\n";
      else if (esc === "r") out += "\r";
      else if (esc === "t") out += "\t";
      else out += esc ?? "";
      i++;
      continue;
    }
    out += src[i++];
  }
  if (src[i] !== "\"") throw new Error(`Unterminated string at ${i}`);
  return { value: out, end: i + 1 };
}

function parseRawString(src, i) {
  let hashes = 0;
  let j = i;
  while (src[j] === "#") {
    hashes++;
    j++;
  }
  if (src[j] !== "\"") return null;
  const closing = "\"" + "#".repeat(hashes);
  j++;
  const start = j;
  const endIdx = src.indexOf(closing, start);
  if (endIdx < 0) throw new Error(`Unterminated raw string at ${i}`);
  return { value: src.slice(start, endIdx), end: endIdx + closing.length };
}

function parseAtom(src, i) {
  if (src[i] === "(") {
    // Skip optional (type) annotation
    const close = src.indexOf(")", i + 1);
    if (close < 0) throw new Error(`Unterminated type annotation at ${i}`);
    i = skipWsAndComments(src, close + 1, { allowNewlines: false });
  }
  if (src[i] === "\"") {
    const s = parseQuotedString(src, i);
    return { kind: "string", value: s.value, end: s.end };
  }
  if (src[i] === "#") {
    const raw = parseRawString(src, i);
    if (raw) return { kind: "string", value: raw.value, end: raw.end };
    const start = i + 1;
    let j = start;
    while (j < src.length && isIdentChar(src[j])) j++;
    const kw = src.slice(start, j);
    if (kw === "true") return { kind: "bool", value: true, end: j };
    if (kw === "false") return { kind: "bool", value: false, end: j };
    if (kw === "null") return { kind: "null", value: null, end: j };
    throw new Error(`Unknown KDL keyword #${kw} at ${i}`);
  }
  const start = i;
  while (i < src.length && isIdentChar(src[i])) i++;
  if (i === start) return null;
  const tok = src.slice(start, i);
  if (tok === "true") return { kind: "bool", value: true, end: i };
  if (tok === "false") return { kind: "bool", value: false, end: i };
  if (tok === "null") return { kind: "null", value: null, end: i };
  if (/^[+-]?[0-9][0-9_]*(\.[0-9_]+)?([eE][+-]?[0-9_]+)?$/.test(tok)) {
    const num = Number(tok.replace(/_/g, ""));
    if (Number.isFinite(num)) return { kind: "number", value: num, end: i };
  }
  return { kind: "ident", value: tok, end: i };
}

function parseNode(src, i) {
  i = skipWsAndComments(src, i, { allowNewlines: true });
  // Slashdash node: /- ...
  let slashdashed = false;
  if (src[i] === "/" && src[i + 1] === "-") {
    slashdashed = true;
    i = skipWsAndComments(src, i + 2, { allowNewlines: true });
  }
  const head = parseAtom(src, i);
  if (!head || (head.kind !== "ident" && head.kind !== "string")) {
    throw new Error(`Expected node name at ${i}: ${src.slice(i, i + 40)}`);
  }
  const name = String(head.value);
  i = head.end;

  const values = [];
  const attrs = {};
  const children = [];

  while (true) {
    i = skipWsAndComments(src, i, { allowNewlines: false });
    if (i >= src.length) break;
    const ch = src[i];
    if (ch === "\n" || ch === "\r" || ch === ";") {
      if (ch === ";") i++;
      break;
    }
    if (ch === "}") break;
    if (ch === "{") {
      i++;
      while (true) {
        i = skipWsAndComments(src, i, { allowNewlines: true });
        if (i >= src.length) throw new Error(`Unclosed { in ${name}`);
        if (src[i] === "}") {
          i++;
          break;
        }
        if (src[i] === ";") {
          i++;
          continue;
        }
        const child = parseNode(src, i);
        if (child.node) children.push(child.node);
        i = child.end;
      }
      // Consume trailing ; or newline after }
      i = skipWsAndComments(src, i, { allowNewlines: false });
      if (src[i] === ";") i++;
      break;
    }
    // Slashdash argument/property/child block
    let skipItem = false;
    if (ch === "/" && src[i + 1] === "-") {
      skipItem = true;
      i = skipWsAndComments(src, i + 2, { allowNewlines: true });
      if (src[i] === "{") {
        // Skip slashdashed children block
        let depth = 1;
        i++;
        while (i < src.length && depth > 0) {
          if (src[i] === "\"") i = parseQuotedString(src, i).end;
          else if (src[i] === "{") { depth++; i++; }
          else if (src[i] === "}") { depth--; i++; }
          else i++;
        }
        continue;
      }
    }
    const atom = parseAtom(src, i);
    if (!atom) throw new Error(`Unexpected token in ${name} at ${i}: ${src.slice(i, i + 40)}`);
    i = atom.end;
    const afterAtom = skipWsAndComments(src, i, { allowNewlines: false });
    if (src[afterAtom] === "=") {
      i = skipWsAndComments(src, afterAtom + 1, { allowNewlines: false });
      const val = parseAtom(src, i);
      if (!val) throw new Error(`Expected property value after ${atom.value}=`);
      if (!skipItem) attrs[String(atom.value)] = val.value;
      i = val.end;
    } else if (!skipItem) {
      values.push(atom.value);
    }
  }

  return { node: slashdashed ? null : { name, values, attrs, children }, end: i };
}

export function parseKdlDocument(text) {
  const src = String(text);
  let i = 0;
  const nodes = [];
  while (true) {
    i = skipWsAndComments(src, i, { allowNewlines: true });
    if (i >= src.length) break;
    if (src[i] === ";") {
      i++;
      continue;
    }
    const parsed = parseNode(src, i);
    if (parsed.node) nodes.push(parsed.node);
    i = parsed.end;
  }
  return nodes;
}

function coerceValues(values) {
  if (values.length === 0) return true;
  if (values.length === 1) return values[0];
  return values;
}

export function nodeToObject(node) {
  const obj = {};
  if (node.values.length === 1 && node.children.length === 0 && Object.keys(node.attrs).length === 0) {
    return { [node.name]: node.values[0] };
  }
  if (node.values.length > 1 && node.children.length === 0 && Object.keys(node.attrs).length === 0) {
    return { [node.name]: node.values };
  }
  for (const [k, v] of Object.entries(node.attrs)) obj[k] = v;
  if (node.values.length === 1) obj.id = obj.id ?? node.values[0];
  else if (node.values.length > 1) obj.values = node.values;

  const buckets = {};
  for (const child of node.children) {
    if (!buckets[child.name]) buckets[child.name] = [];
    buckets[child.name].push(child);
  }
  for (const [key, list] of Object.entries(buckets)) {
    const converted = list.map((ch) => {
      if (ch.children.length === 0 && Object.keys(ch.attrs).length === 0) {
        return coerceValues(ch.values);
      }
      const inner = nodeToObject(ch);
      const innerVals = inner[ch.name];
      if (innerVals !== undefined && Object.keys(inner).length === 1) return innerVals;
      const { id, ...rest } = inner;
      if (id != null && Object.keys(rest).length) return inner;
      return inner;
    });
    obj[key] = converted.length === 1 ? converted[0] : converted;
  }
  return obj;
}

export function collectNamed(nodes, name) {
  return nodes.filter((n) => n.name === name);
}

export function deepMerge(base, overlay) {
  if (overlay === undefined) return base;
  if (base === undefined) return overlay;
  if (Array.isArray(overlay)) return overlay;
  if (overlay && typeof overlay === "object" && base && typeof base === "object" && !Array.isArray(base)) {
    const out = { ...base };
    for (const [k, v] of Object.entries(overlay)) out[k] = deepMerge(base[k], v);
    return out;
  }
  return overlay;
}

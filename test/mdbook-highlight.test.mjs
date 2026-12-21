import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import test from 'node:test';
import vm from 'node:vm';

const repoRoot = path.resolve(import.meta.dirname, '..');

function loadHighlightJs(filePath) {
  const warnings = [];
  const errors = [];
  const source = fs.readFileSync(filePath, 'utf8');
  const sandbox = {
    console: {
      warn: (...args) => warnings.push(args.join(' ')),
      error: (...args) => errors.push(args.join(' ')),
      log: () => {},
    },
    window: {},
    self: {},
  };
  sandbox.window = sandbox;
  sandbox.self = sandbox;
  vm.runInNewContext(source, sandbox, { filename: filePath });
  return { hljs: sandbox.hljs, warnings, errors };
}

function makeCodeBlock(language, code) {
  let html = '';
  return {
    className: `language-${language}`,
    textContent: code,
    innerHTML: code,
    childNodes: [{ nodeType: 3, nodeValue: code }],
    parentNode: { nodeName: 'PRE', className: '' },
    get innerText() {
      return code;
    },
    set innerHTML(val) {
      html = val;
    },
    get renderedHtml() {
      return html;
    },
  };
}

test('mdBook theme/highlight.js registers cirru and clojure without fallback warnings', () => {
  const { hljs, warnings, errors } = loadHighlightJs(path.join(repoRoot, 'theme/highlight.js'));
  assert.ok(hljs, 'Expected global hljs to be defined');
  assert.ok(hljs.getLanguage('cirru'), 'Expected cirru language to be registered');
  assert.ok(hljs.getLanguage('clojure'), 'Expected clojure language to be registered');
  assert.ok(hljs.getLanguage('rust'), 'Expected built-in rust language to remain registered');

  // Verify cirru highlighting on docs/guide.md and docs/cirru.md snippets
  const cirruRes = hljs.highlight('cirru', 'defn main ()\n  println |demo\n  + 1 2 :ok');
  assert.match(cirruRes.value, /hljs-keyword[^>]*>defn</);
  assert.match(cirruRes.value, /hljs-built_in[^>]*>println</);
  assert.match(cirruRes.value, /hljs-string[^>]*>\|demo</);
  assert.match(cirruRes.value, /hljs-symbol[^>]*>:ok</);

  // Verify clojure highlighting on docs/guide.md snippet
  const cljRes = hljs.highlight('clojure', '(+ 1 2)');
  assert.match(cljRes.value, /hljs-built_in[^>]*>\+</);
  assert.match(cljRes.value, /hljs-number[^>]*>1</);

  // Verify highlightBlock matches mdBook book.js behavior with zero console warnings
  hljs.configure({ tabReplace: '    ', languages: [] });
  const blocks = [
    makeCodeBlock('cirru', 'defn f1 ()\n  + 1 2 4'),
    makeCodeBlock('clojure', '(+ 1 2)'),
    makeCodeBlock('rust', 'fn main() -> i64 {\n  1\n}'),
  ];
  for (const block of blocks) {
    hljs.highlightBlock(block);
    assert.ok(
      block.renderedHtml.includes('hljs-'),
      `Expected highlighted spans for ${block.className}, got: ${block.renderedHtml}`,
    );
  }

  assert.deepEqual(warnings, [], `Unexpected highlight.js warnings: ${warnings.join('; ')}`);
  assert.deepEqual(errors, [], `Unexpected highlight.js errors: ${errors.join('; ')}`);
});

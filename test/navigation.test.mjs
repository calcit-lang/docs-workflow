import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
import * as schema from '../js-out/docs-workflow.schema.mjs';
import { comp_container } from '../js-out/docs-workflow.comp.container.mjs';
import { updater } from '../js-out/docs-workflow.updater.mjs';
import { new_reel } from '../js-out/reel.typed.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';

const tag = name => Symbol.for(`:${name}`);
const tagName = sym => typeof sym === 'symbol' ? Symbol.keyFor(sym).slice(1) : sym.value;
const field = (value, name) => value[name];
const toArr = value => Array.isArray(value) ? value : value.toArray();
const some = value => value?.tag === 'some' ? value.fields[0] : null;
const path = value => toArr(value).map(tagName);
const enumTag = value => typeof value.tag === 'string' ? value.tag : value.tag.value;
const enumFields = value => value.fields ?? value.extra;

// Inspect the actual rendered component tree, not a replacement selection callback.
function clickable(root, eventName = 'click') {
  const found = [];
  function visit(component) {
    const name = tagName(field(component, 'name'));
    return render(some(field(component, 'tree')), name);
  }
  function render(node, owner) {
    if (node === null) return '';
    if (enumTag(node) === 'component') return visit(enumFields(node)[0]);
    const element = enumFields(node)[0];
    const attrs = toArr(field(element, 'attrs'));
    let text = attrs.find(pair => tagName(toArr(pair)[0]) === 'inner-text')?.[1] ?? '';
    for (const pair of toArr(field(element, 'children'))) {
      text += render(some(field(pair, 'node')), owner);
    }
    const listener = some(c.get(field(element, 'event'), tag(eventName)));
    if (listener) found.push({ owner, text, listener });
    return text;
  }
  visit(root);
  return found;
}

test('real navigation callbacks retain paths and history with the single-op dispatcher', () => {
  let store = schema.store;
  const ops = [];
  // Current Respo passes the stored dispatcher directly; the retired wrapper is absent.
  const dispatch = op => {
    ops.push(op);
    store = updater(store, op, 'navigation-test', 0);
    return undefined; // Calcit Unit in generated JavaScript.
  };
  const onControl = () => assert.fail('Navigation must use the document dispatcher');
  function click(owner, text) {
    const targets = clickable(comp_container(new_reel(store), schema.docs, onControl));
    const target = targets.find(x => x.owner === owner && x.text === text);
    assert.ok(target, `Missing ${owner} ${text}; got ${targets.map(x => `${x.owner}:${x.text}`)}`);
    target.listener(event__GT_edn({ type: 'click' }), dispatch);
  }
  const state = () => some(c.get(field(store, 'states'), tag('data')));

  click('comp-page-entries', 'Design☰');
  assert.deepEqual(path(field(state(), 'selected')), ['design']);
  click('comp-child-entries', 'Overview☰');
  assert.deepEqual(path(field(state(), 'selected')), ['design', 'overview']);
  click('comp-parent-menu', '< Design');
  assert.deepEqual(path(field(state(), 'selected')), ['design']);
  click('comp-history-menu', 'Overview');
  assert.deepEqual(path(field(state(), 'selected')), ['design', 'overview']);
  assert.deepEqual(toArr(field(state(), 'history')).map(path), [['design', 'overview'], ['design']]);
  // The four selection closures emit one nominal navigation operation.
  assert.equal(ops.length, 4);
  for (const op of ops) {
    assert.equal(enumTag(op), 'navigate');
    assert.equal(op.__enum, 'docs-workflow.schema/Op');
    assert.equal(enumFields(op).length, 2);
    assert.deepEqual(path(enumFields(op)[0]), []);
  }
  click('comp-container', '☰');
  assert.equal(quickShown(), true);
  const backdrop = clickable(comp_container(new_reel(store), schema.docs, onControl))
    .filter(x => x.owner === 'comp-modal').at(-1);
  assert.ok(backdrop, 'Missing quick-jump backdrop');
  backdrop.listener(event__GT_edn(new Event('click')), dispatch);
  assert.equal(quickShown(), false);
  click('comp-container', '☰');
  click('comp-nav-tree', 'Guide');
  assert.deepEqual(path(field(state(), 'selected')), ['guide']);
  const navOp = ops.at(-1);
  assert.equal(enumTag(navOp), 'navigate');
  assert.equal(navOp.__enum, 'docs-workflow.schema/Op');
  assert.equal(enumFields(navOp).length, 2);
  assert.deepEqual(path(enumFields(navOp)[0]), []);
  assert.deepEqual(path(field(enumFields(navOp)[1], 'selected')), ['guide']);
  assert.deepEqual(toArr(field(enumFields(navOp)[1], 'history')).map(path), [
    ['guide'], ['design', 'overview'], ['design'],
  ]);

  // Use the same RespoEvent conversion as the browser renderer.
  function keydown(key, ctrl = false, meta = false) {
    const target = clickable(comp_container(new_reel(store), schema.docs, onControl), 'keydown')
      .find(x => x.owner === 'comp-global-keydown');
    assert.ok(target, 'Missing global keyboard listener');
    target.listener(event__GT_edn({ type: 'keydown', key, ctrlKey: ctrl, metaKey: meta }), dispatch);
  }
  function quickShown() {
    const quick = some(c.get(field(store, 'states'), tag('quick')));
    const data = some(c.get(quick, tag('data')));
    return some(c.get(data, tag('show?')));
  }
  keydown('Escape');
  assert.equal(quickShown(), false);
  keydown('p', true);
  assert.equal(quickShown(), true);
  keydown('Escape');
  assert.equal(quickShown(), false);
  keydown('p', false, true);
  assert.equal(quickShown(), true);
});

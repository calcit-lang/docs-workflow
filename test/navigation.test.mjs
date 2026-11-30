import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
import * as schema from '../js-out/docs-workflow.schema.mjs';
import { comp_container } from '../js-out/docs-workflow.comp.container.mjs';
import { updater } from '../js-out/docs-workflow.updater.mjs';
import { new_reel } from '../js-out/reel.typed.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';

const tag = c.newTag;
const field = (value, name) => c._$n_struct_$o_get(value, tag(name));
const some = value => value.tag.value === 'some' ? value.extra[0] : null;
const path = value => value.toArray().map(x => x.value);

// Inspect the actual rendered component tree, not a replacement selection callback.
function clickable(root, eventName = 'click') {
  const found = [];
  function visit(component) {
    const name = field(component, 'name').value;
    return render(some(field(component, 'tree')), name);
  }
  function render(node, owner) {
    if (node === null) return '';
    if (node.tag.value === 'component') return visit(node.extra[0]);
    const element = node.extra[0];
    const attrs = field(element, 'attrs').toArray();
    let text = attrs.find(pair => pair.toArray()[0].value === 'inner-text')?.toArray()[1] ?? '';
    for (const pair of field(element, 'children').toArray()) {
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
  assert.deepEqual(field(state(), 'history').toArray().map(path), [['design', 'overview'], ['design']]);
  // The four selection closures emit one nominal navigation operation.
  assert.equal(ops.length, 4);
  for (const op of ops) {
    assert.equal(op.tag.value, 'navigate');
    assert.equal(c.option_$o_unwrap(c.enum_definition(op)), schema.Op);
    assert.equal(op.extra.length, 2);
    assert.deepEqual(path(op.extra[0]), []);
  }
  click('comp-container', '☰');
  assert.equal(quickShown(), true);
  const backdrop = clickable(comp_container(new_reel(store), schema.docs, onControl))
    .filter(x => x.owner === 'comp-modal').at(-1);
  assert.ok(backdrop, 'Missing quick-jump backdrop');
  backdrop.listener(event__GT_edn({ type: 'click' }), dispatch);
  assert.equal(quickShown(), false);
  click('comp-container', '☰');
  click('comp-nav-tree', 'Guide');
  assert.deepEqual(path(field(state(), 'selected')), ['guide']);
  const navOp = ops.at(-1);
  assert.equal(navOp.tag.value, 'navigate');
  assert.equal(c.option_$o_unwrap(c.enum_definition(navOp)), schema.Op);
  assert.equal(navOp.extra.length, 2);
  assert.deepEqual(path(navOp.extra[0]), []);
  assert.deepEqual(path(field(navOp.extra[1], 'selected')), ['guide']);
  assert.deepEqual(field(navOp.extra[1], 'history').toArray().map(path), [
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

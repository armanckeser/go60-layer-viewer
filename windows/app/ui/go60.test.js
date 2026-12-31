// node --test app/ui/go60.test.js
const test = require('node:test');
const assert = require('node:assert');
const Go60 = require('./go60.js');

const key = (rawCode, displayText = '', more = {}) => ({ rawCode, displayText, targetLayer: null, tap: null, name: null, ...more });
const main = (os, ...args) => Go60.legend(key(...args), false, os).main;

test('a shortcut is only named on the system where it does that', () => {
  assert.equal(main('mac', '&kp LG(C)', '⌘+C'), 'Copy');
  assert.equal(main('windows', '&kp LG(C)', 'Win+C'), 'Win+C');
  assert.equal(main('windows', '&kp LC(C)', 'Ctrl+C'), 'Copy');
  assert.equal(main('mac', '&kp LC(C)', '⌃+C'), '⌃+C');
});

test('macros made for the Mac are marked on Windows', () => {
  const macro = key('&cur_SELECT_WORD_macos_v1_TKZ');
  assert.equal(Go60.legend(macro, false, 'windows').caption, 'Mac only');
  assert.equal(Go60.legend(macro, false, 'mac').caption, '');
  assert.equal(Go60.legend(key('&cur_SELECT_WORD_v1_TKZ'), false, 'windows').caption, '');
});

test('home-row keys show the letter and the modifier of the system', () => {
  const d = key('&HRM_left_middy LGUI D', '⌘\nD');
  assert.deepEqual([Go60.legend(d, true, 'windows').main, Go60.legend(d, true, 'windows').caption], ['D', 'Win']);
  assert.equal(Go60.legend(d, true, 'mac').caption, 'Command');
});

test('function key combos keep their short name', () => {
  assert.equal(Go60.outcome({ binding: '&kp F3', displayText: 'F3' }, 'windows'), 'F3');
  assert.equal(Go60.outcome({ binding: '&tog LAYER_Gaming', displayText: '' }, 'windows'), 'Gaming on/off');
  assert.equal(Go60.outcome({ binding: '&mod_tab_chord_v2_TKZ LALT LAYER_Cursor', displayText: '' }, 'windows'), 'Switch app');
});

test('every key has its own place, mirrored between the halves', () => {
  assert.equal(new Set(Go60.PLACES.map((p) => `${p.x},${p.y}`)).size, 60);
  for (const [left, right] of [[0, 11], [36, 47], [54, 59], [56, 57]]) {
    assert.ok(Math.abs(Go60.PLACES[left].x + Go60.PLACES[right].x - Go60.SIZE.width) < 0.01);
  }
});

test('other keyboards are not drawn as a Go60', () => {
  assert.equal(Go60.isGo60({ layout: { name: 'Corne' }, layers: [{ bindings: Array(60) }] }), false);
  assert.equal(Go60.isGo60({ layout: { name: 'Go60' }, layers: [{ bindings: Array(42) }] }), false);
});

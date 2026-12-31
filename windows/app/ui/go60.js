// The Go60 drawn like the TailorKey print sheets: port of Go60View.swift in
// this repo. go60.test.js checks both against the same labels.

const Go60 = (() => {
  const SIZE = { width: 1152, height: 500 };
  const KEY = 51;
  const KEY_COUNT = 60;
  // Position in the print sheet of the drawing's top left corner
  const ORIGIN = { x: 90, y: 92 };
  const SHEET_WIDTH = 1332;

  const point = (x, y, mirrored) => ({ x: (mirrored ? SHEET_WIDTH - x : x) - ORIGIN.x, y: y - ORIGIN.y });

  /** By ZMK key position: centre and rotation */
  const PLACES = (() => {
    // Pinky to index: centre x and first row y of each column
    const columns = [[140, 266], [194, 266], [251, 232], [310, 223], [368, 233], [422, 239]];
    const pitch = 52.7;
    const thumbs = [[426, 455, 15], [481, 477, 30], [528, 514, 45]];
    const key = (column, row, mirrored) => ({ ...point(columns[column][0], columns[column][1] + row * pitch, mirrored), angle: 0 });
    const places = [];
    for (let row = 0; row < 4; row++) {
      for (let c = 0; c < 6; c++) places.push(key(c, row, false));
      for (let c = 5; c >= 0; c--) places.push(key(c, row, true));
    }
    for (const c of [2, 3, 4]) places.push(key(c, 4, false));
    for (const c of [4, 3, 2]) places.push(key(c, 4, true));
    for (const [x, y, angle] of thumbs) places.push({ ...point(x, y, false), angle });
    for (const [x, y, angle] of [...thumbs].reverse()) places.push({ ...point(x, y, true), angle: -angle });
    return places;
  })();

  // ---------- Legends ----------

  const WORDS = {
    ESC: 'Esc', TAB: 'Tab', BSPC: 'Bksp', DEL: 'Delete', RET: 'Enter', SPACE: 'Space', INS: 'Insert',
    HOME: 'Home', END: 'End', PG_UP: 'Page up', PG_DN: 'Page down', LEFT: '←', RIGHT: '→', UP: '↑', DOWN: '↓',
    CAPS: 'Caps Lock', PSCRN: 'PrintScr', SLCK: 'ScrLk', PAUSE_BREAK: 'Pause', K_APP: 'Menu', KP_NUM: 'Num Lock',
    KP_ENTER: 'Enter', KP_PLUS: '+', KP_MINUS: '-', KP_MULTIPLY: '*', KP_SLASH: '/', KP_DOT: '.', KP_EQUAL: '=',
    'LS(TAB)': 'Shift-Tab',
    C_BRI_UP: 'Bright +', C_BRI_DN: 'Bright -', C_PREV: 'Prev track', C_NEXT: 'Next track', C_PP: 'Play',
    C_MUTE: 'Mute', C_VOL_UP: 'Vol +', C_VOL_DN: 'Vol -',
  };
  // A shortcut only means Copy with the modifier of the system it is typed on
  const SHORTCUTS = {
    mac: {
      'LG(Z)': 'Undo', 'LS(LG(Z))': 'Redo', 'LG(X)': 'Cut', 'LG(C)': 'Copy', 'LG(V)': 'Paste', 'LS(LG(V))': 'Clean Paste',
      'LG(F)': 'Find', 'LG(G)': 'Find next', 'LS(LG(G))': 'Find prev', 'LG(L)': 'URL bar', 'LG(A)': 'Select all',
    },
    windows: {
      'LC(Z)': 'Undo', 'LC(Y)': 'Redo', 'LC(LS(Z))': 'Redo', 'LS(LC(Z))': 'Redo', 'LC(X)': 'Cut', 'LC(C)': 'Copy', 'LC(V)': 'Paste',
      'LC(LS(V))': 'Clean Paste', 'LS(LC(V))': 'Clean Paste', 'LC(F)': 'Find', 'LS(F3)': 'Find prev',
      'LC(L)': 'URL bar', 'LC(A)': 'Select all',
    },
  };
  const MODIFIERS = {
    mac: { CTRL: ['⌃', 'Control', 'green'], ALT: ['⌥', 'Option', 'cyan'], GUI: ['⌘', 'Command', 'pink'], SHFT: ['⇧', 'Shift', 'yellow'] },
    windows: { CTRL: ['', 'Ctrl', 'green'], ALT: ['', 'Alt', 'cyan'], GUI: ['⊞', 'Win', 'pink'], SHFT: ['⇧', 'Shift', 'yellow'] },
  };
  const MACROS = [
    ['SELECT_LINE', 'Select line'], ['SELECT_WORD', 'Select word'], ['SELECT_NONE', 'Select none'],
    ['EXTEND_LINE', 'Extend line'], ['EXTEND_WORD', 'Extend word'], ['DOTDOT', '..'], ['MSTR1', 'Macro'],
  ];
  const LIGHTS = {
    RGB_TOG: 'Lights on/off', RGB_HUI: 'Hue +', RGB_HUD: 'Hue -', RGB_SAI: 'Color +', RGB_SAD: 'Color -',
    RGB_BRI: 'Light +', RGB_BRD: 'Light -', RGB_SPI: 'Speed +', RGB_SPD: 'Speed -', RGB_EFF: 'Effect',
  };
  const CLICKS = {
    LCLK: 'Left click', MB1: 'Left click', RCLK: 'Right click', MB2: 'Right click', MCLK: 'Middle click', MB3: 'Middle click',
    MB4: 'Back', MB5: 'Forward',
  };
  const ARROWS = { LEFT: '←', RIGHT: '→', UP: '↑', DOWN: '↓' };
  const SHIFTED = {
    1: '!', 2: '@', 3: '#', 4: '$', 5: '%', 6: '^', 7: '&', 8: '*', 9: '(', 0: ')', '-': '_', '=': '+',
    '[': '{', ']': '}', '\\': '|', ';': ':', "'": '"', ',': '<', '.': '>', '/': '?', '`': '~',
  };
  const SYMBOL_NAMES = {
    MINUS: '-', EQUAL: '=', LBKT: '[', LEFT_BRACKET: '[', RBKT: ']', RIGHT_BRACKET: ']', BSLH: '\\', BACKSLASH: '\\',
    SEMI: ';', SEMICOLON: ';', SQT: "'", SINGLE_QUOTE: "'", COMMA: ',', DOT: '.', PERIOD: '.', FSLH: '/', SLASH: '/', GRAVE: '`',
  };
  const GROUPS = [
    ['yellow', ['Cut', 'Copy', 'Paste', 'Clean Paste']],
    ['pink', ['Undo', 'Redo', 'Find', 'Find next', 'Find prev', 'URL bar', '`', '!', '~', "'", '"']],
    ['blue', ['Select all', 'Select line', 'Select word', 'Select none', 'Extend line', 'Extend word', '(', ')', '[', ']', '{', '}',
      'Bright +', 'Bright -', 'Prev track', 'Next track', 'Play', 'Mute', 'Vol +', 'Vol -',
      'BT 0', 'BT 1', 'BT 2', 'BT 3', 'Forget this BT', 'Forget all BT']],
    ['green', ['←', '→', '↑', '↓', 'Home', 'End', 'Page up', 'Page down', '=', '|', '<', '>', '-']],
    ['peach', ['Esc', 'Enter', 'Delete', 'Bksp', 'Tab', 'Shift-Tab', 'Insert', 'Space', 'Num Lock', '_', '+']],
    ['yellow', [',', ';', '.', '?', '#', '^', '$', '*', '/', '%', ':', '@', '\\', '&', '..']],
  ];

  function modifierOf(name, os) {
    const match = /^(?:L|R|LEFT_|RIGHT_)(CTRL|CONTROL|ALT|GUI|WIN|COMMAND|SHFT|SHIFT)$/.exec(name || '');
    if (!match) return null;
    const kind = { CONTROL: 'CTRL', WIN: 'GUI', COMMAND: 'GUI', SHIFT: 'SHFT' }[match[1]] || match[1];
    const [symbol, label, fill] = MODIFIERS[os][kind];
    return { symbol, name: label, fill };
  }

  /** `shown`: the app's own label for the key, right for the active keyboard layout */
  function keyText(name, shown, os) {
    if (SHORTCUTS[os][name] || WORDS[name]) return SHORTCUTS[os][name] || WORDS[name];
    if (shown.length === 1) return shown;
    const inner = /^[LR]S\((.+)\)$/.exec(name);
    if (inner) {
      const digit = /^(?:N|NUMBER_)(\d)$/.exec(inner[1]);
      const shifted = SHIFTED[digit ? digit[1] : SYMBOL_NAMES[inner[1]]];
      if (shifted) return shifted;
    }
    return shown || name;
  }

  const lastLine = (text) => text.split('\n').pop();
  const arrow = (name) => ARROWS[name.split('_').pop()] || name;

  /** What is printed on one key. `isTyping`: plain white keys with both characters */
  function legend(key, isTyping, os) {
    const result = { main: '', shifted: '', symbol: '', caption: '', fill: 'white' };
    const set = (values) => Object.assign(result, values);
    const parts = key.rawCode.trim().split(/\s+/);
    const behavior = parts[0].replace(/^&/, '');
    const argument = parts[parts.length - 1];
    const text = () => keyText(argument, lastLine(key.displayText), os);

    if (key.name) return set({ main: key.name });
    switch (behavior) {
      case 'none': return set({ fill: 'unused' });
      case 'trans': return result;
      case 'sk': return set({ main: 'Sticky ' + (modifierOf(argument, os) || { name: text() }).name, fill: 'gray' });
      case 'rgb_ug': return set({ main: LIGHTS[argument] || 'Lights', fill: 'lilac' });
      case 'mkp': return set({ main: CLICKS[argument] || 'Click' });
      case 'mmv': return set({ main: arrow(argument) });
      case 'msc': return set({ main: 'Scroll ' + arrow(argument) });
      case 'bootloader': return set({ main: 'Flash mode', fill: 'gray' });
      case 'sys_reset': return set({ main: 'Restart', fill: 'gray' });
      case 'out': return set({ main: 'Use USB' });
    }
    if (behavior.startsWith('AS_')) {
      const main = text().toLowerCase();
      return set({ main, shifted: SHIFTED[main] || main.toUpperCase(), fill: 'yellow' });
    }

    const macro = MACROS.find(([name]) => behavior.toUpperCase().includes(name));
    if (behavior === 'bt') result.main = argument === 'BT_CLR_ALL' ? 'Forget all BT' : 'Forget this BT';
    else if (/^bt_/i.test(behavior)) result.main = 'BT ' + behavior.slice(3);
    else if (macro) {
      result.main = macro[1];
      // It sends Mac shortcuts, which do something else here
      if (os !== 'mac' && /macos/i.test(behavior)) return set({ caption: 'Mac only', fill: 'gray' });
    } else if (key.targetLayer !== null && key.targetLayer !== undefined) {
      return set({ main: key.tap ? text() : '' });
    } else if (parts.length > 1) {
      const alone = parts.length === 2 && modifierOf(argument, os);
      if (alone) return set({ main: alone.name, symbol: alone.symbol, fill: alone.fill });
      result.main = text();
      const held = parts.length > 2 && modifierOf(parts[1], os);
      if (held) return set({ symbol: held.symbol, caption: held.name, fill: held.fill });
    } else result.main = key.displayText;

    if (isTyping) result.shifted = SHIFTED[result.main] || '';
    else result.fill = (GROUPS.find(([, words]) => words.includes(result.main)) || ['white'])[0];
    return result;
  }

  /** What pressing the keys of a combo together does, in words */
  function outcome(combo, os) {
    const parts = combo.binding.trim().split(/\s+/);
    if (combo.binding.includes('mod_tab_chord')) {
      const held = modifierOf(parts[1], os);
      if (os === 'mac') return 'Switch app';
      return { Alt: 'Switch app', Ctrl: 'Switch tab', Win: 'Task view' }[held && held.name] || 'Switch app';
    }
    if (parts.length === 2 && parts[0] === '&tog') return parts[1].replace('LAYER_', '') + ' on/off';
    if (parts.length === 2 && parts[0] === '&sk' && parts[1].includes('(')) {
      const symbols = os === 'mac' ? [['LC', '⌃'], ['LA', '⌥'], ['SHFT', '⇧'], ['LG', '⌘']] : [['LC', 'Ctrl'], ['LA', 'Alt'], ['SHFT', 'Shift'], ['LG', 'Win']];
      const held = symbols.filter(([name]) => parts[1].includes(name)).map(([, s]) => s);
      // All four written out don't fit
      if (os !== 'mac' && held.length === symbols.length) return 'Sticky all four';
      return 'Sticky ' + held.join(os === 'mac' ? '' : '+');
    }
    return legend({ rawCode: combo.binding, displayText: combo.displayText, targetLayer: null }, false, os).main || combo.binding;
  }

  // ---------- Drawing ----------

  const LAYER_COLORS = ['#2f6fde', '#178a4c', '#c25a00', '#7a3fc4', '#c62f55', '#4a5568'];
  const FINGERS = { Pinky: 'LCTRL', Ringy: 'LALT', Middy: 'LGUI', Index: 'LSHFT' };
  const LONGEST_TAG = 3;
  const LEFT_GUIDE = [54, 55, 36];
  const RIGHT_GUIDE = [59, 58, 47];
  const MOUSE_ICON = '<svg width="16" height="22" viewBox="0 0 16 22" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="1" y="1" width="14" height="20" rx="7"/><path d="M8 5v4" stroke-linecap="round"/></svg>';
  const HELD_ICON = '<svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.5" stroke-linecap="round"><path d="M4.5 9.5a8 8 0 0 1 15 0M3.6 14c0-1 .1-2 .3-2.8M20.300 12v2.500c0 1.300-.1 2.500-.4 3.700M6.800 18.500c.5-1.500.700-3 .700-4.700a4.500 4.500 0 0 1 9 0c0 2.400-.2 4.600-.9 6.700M9.600 20.500c.8-2.100 1.100-4.300 1.100-6.700a1.300 1.300 0 0 1 2.600 0c0 2.700-.4 5.100-1.200 7.400"/></svg>';

  const shortName = (name) => (name.startsWith('HRM') ? 'Base' : name === 'Mouse' ? name : name.replace('Mouse', ''));
  const isGo60 = (keymap) => keymap.layout.name.startsWith('Go60') && keymap.layers.every((l) => l.bindings.length === KEY_COUNT);

  function node(tag, className, content, style) {
    const n = document.createElement(tag);
    n.className = className;
    if (content) n.textContent = content;
    if (style) Object.assign(n.style, style);
    return n;
  }

  function bodyPath(mirrored) {
    const at = (x, y) => {
      const p = point(x, y, mirrored);
      return `${p.x} ${p.y}`;
    };
    const line = (corners) => corners.map(([x, y]) => 'L' + at(x, y)).join('');
    return `M${at(103, 226)}${line([[218, 226], [218, 187], [630, 187], [630, 470], [528, 577]])}Q${at(460, 500)} ${at(345, 482)}${line([[218, 482], [218, 461], [103, 461]])}Z`;
  }

  /** &to turns the other layers off, so it leaves nothing beneath */
  const leads = (keymap, source, target) =>
    keymap.layers[source].bindings.some((b) => b.targetLayer === target && !b.rawCode.startsWith('&to '));

  /** The layers ZMK looks a key up on while `index` is shown, top first, ending with the base layer.
   *  `activeLayers`: what the keyboard reports. Without it, the layers you hold to get to `index`. */
  function layerStack(keymap, index, activeLayers = null) {
    if (index === 0) return [0];
    const below = [...Array(index).keys()].slice(1);
    if (activeLayers !== null) return [index, ...below.reverse().filter((i) => i < 32 && (activeLayers >>> i) & 1), 0];
    const stack = [index];
    for (let top = index; top !== undefined && !leads(keymap, 0, top); ) {
      const child = top;
      top = below.find((i) => i < child && leads(keymap, i, child));
      if (top !== undefined) stack.push(top);
    }
    return [...stack, 0];
  }

  /** The layer in `stack` that decides what a key does: the first where it isn't transparent */
  const layerDeciding = (keymap, position, stack) => stack.find((i) => keymap.layers[i].bindings[position].rawCode !== '&trans') ?? 0;

  /** options: { pressed: Set, activeLayers, onContext, onSelect, os } */
  function render(keymap, layerIndex, options) {
    const os = options.os;
    const base = keymap.layers[0].bindings;
    const layer = keymap.layers[layerIndex];
    const pressed = options.pressed || new Set();
    const linked = [0, ...[...new Set(base.map((b) => b.targetLayer).filter((t) => t !== null))].sort((a, b) => a - b)];
    const colorOf = (index) => LAYER_COLORS[(linked.includes(index) ? linked.indexOf(index) : LAYER_COLORS.length - 1) % LAYER_COLORS.length];
    const nameOf = (index) => shortName(keymap.layers[index].name);
    // The hidden layers TailorKey turns on while a home-row modifier is held
    const fingerOf = (index) => /^(?:Left|Right)(Pinky|Ringy|Middy|Index)$/.exec(keymap.layers[index].name);
    const finger = fingerOf(layerIndex);
    const isGaming = layer.name === 'Gaming';
    const isTypingOn = (index) => index === 0 || !!fingerOf(index) || ['Typing', 'Autoshift'].includes(keymap.layers[index].name);
    const isTyping = isTypingOn(layerIndex);
    const stack = layerStack(keymap, layerIndex, options.activeLayers);

    const root = node('div', 'kb go60');
    root.insertAdjacentHTML('beforeend', `<svg class="g-body" viewBox="0 0 ${SIZE.width} ${SIZE.height}"><path d="${bodyPath(false)}"/><path d="${bodyPath(true)}"/></svg>`);
    const place = (n, x, y) => {
      n.style.left = x + 'px';
      n.style.top = y + 'px';
      root.appendChild(n);
      return n;
    };
    const select = (n, index) => {
      n.addEventListener('click', () => options.onSelect(index));
      return n;
    };

    const title = select(node('button', 'g-title'), 0);
    title.append(
      node('span', 'g-name', layer.name.startsWith('HRM') || finger ? 'Home-row mods' : shortName(layer.name)),
      node('span', 'g-sub', finger ? `${modifierOf(FINGERS[finger[1]], os).name} held` : layerIndex === 0 ? 'Base layer' : 'Layer')
    );
    place(title, SIZE.width / 2, 42);

    for (const mirrored of [false, true]) {
      const pad = node('div', 'g-pad');
      pad.innerHTML = `<span>${mirrored ? 'MOVE' : 'SCROLL'}</span>${MOUSE_ICON}<span class="g-dim">Mouse<br>Layer</span>`;
      const p = point(540, 364, mirrored);
      place(pad, p.x, p.y);
    }

    layer.bindings.forEach((own, position) => {
      const isPressed = pressed.has(position);
      const isEmpty = own.rawCode === '&none' || own.rawCode === '&trans';
      // Two keys can lead to one layer: while it is live, only the held one is marked
      const leadsHere = (isPressed || (isEmpty && options.activeLayers == null)) && stack.slice(1).some((i) => {
        const leadsTo = keymap.layers[i].bindings[position].targetLayer;
        return leadsTo !== 0 && leadsTo !== i && stack.includes(leadsTo);
      });
      // A transparent key does what it does on the next active layer below. The held
      // home-row key is empty on its own hidden layer, so it keeps its base legend.
      const source = finger && own.rawCode === '&none' ? 0 : layerDeciding(keymap, position, stack);
      const key = keymap.layers[source].bindings[position];
      const label = legend(key, isTypingOn(source), os);
      const target = key.targetLayer;
      const n = node(target !== null ? 'button' : 'div', `g-key g-${leadsHere ? 'held' : label.fill}${isPressed ? ' g-pressed' : ''}`);
      if (leadsHere) n.innerHTML = HELD_ICON;
      else {
        const face = node('span', 'g-face');
        if (label.shifted) face.append(node('span', 'g-shifted', label.shifted));
        if (label.main) {
          const size = [...label.main].length === 1 ? 'one' : Math.max(...label.main.split(' ').map((w) => w.length)) > 8 ? 'long' : 'word';
          face.append(node('span', `g-main g-${size}`, label.main.replaceAll('+', '+\u200B')));
        }
        if (label.caption) face.append(node('span', 'g-caption', label.caption));
        n.append(face);
        if (label.symbol) n.append(node('span', 'g-symbol', label.symbol));
        if (target !== null) {
          const isExit = target === source;
          n.append(node('span', label.main ? 'g-hold' : 'g-hold g-full', isExit ? 'Exit' : nameOf(target), { background: colorOf(target) }));
        }
      }
      if (target !== null) select(n, target);
      n.title = key.rawCode;
      if (options.onContext) {
        n.addEventListener('contextmenu', (e) => {
          e.preventDefault();
          options.onContext(key, e);
        });
      }
      n.style.transform = `translate(-50%, -50%) rotate(${PLACES[position].angle}deg)`;
      place(n, PLACES[position].x, PLACES[position].y);
    });

    const keyName = (position) =>
      legend((isGaming ? layer.bindings : base)[position], true, os).main || (position === 36 ? 'bottom left' : position === 47 ? 'bottom right' : `key ${position}`);

    if (isTyping || isGaming) {
      const combos = (keymap.combos || [])
        .filter((c) => c.positions.every((p) => p < KEY_COUNT))
        .map((c) => ({ ...c, text: outcome(c, os), works: c.layers.length === 0 || c.layers.includes(layerIndex) }));

      // F1 to F12: short enough for a tag between their two keys
      for (const combo of combos.filter((c) => c.text.length <= LONGEST_TAG && c.works)) {
        const centers = combo.positions.map((p) => PLACES[p]);
        const mean = (axis) => centers.reduce((sum, c) => sum + c[axis], 0) / centers.length;
        const sideBySide = Math.abs(centers[0].x - centers[1].x) > KEY / 2;
        place(node('span', 'g-tag', combo.text), mean('x'), mean('y') + (sideBySide ? -15 : 3));
      }

      // The others, on the half that has all their keys; right when they span both
      for (const mirrored of [false, true]) {
        const listed = combos.filter((c) => {
          const isLeft = c.positions.every((p) => PLACES[p].x < SIZE.width / 2);
          return c.text.length > LONGEST_TAG && isLeft !== mirrored && (!isGaming || c.works);
        });
        if (!listed.length) continue;
        const list = node('div', 'g-combos');
        list.append(node('span', 'g-dim', 'Press together'));
        for (const combo of listed) {
          // Dimmed instead of hidden, so the list doesn't jump while a modifier is held
          const row = node('div', combo.works ? 'g-combo' : 'g-combo g-off');
          const keys = [...combo.positions].sort((a, b) => a - b).map(keyName).join(' + ');
          row.append(node('span', '', keys), node('span', 'g-tag', combo.text));
          list.append(row);
        }
        const p = point(540, 246, mirrored);
        place(list, p.x, p.y);
      }
    }

    // Gaming stays on and has other keys there, so the base layer's holds don't work
    if (!isGaming) {
      for (const [positions, x] of [[LEFT_GUIDE, 118], [RIGHT_GUIDE, SIZE.width - 118]]) {
        const guide = node('div', 'g-guide');
        for (const position of positions.filter((p) => base[p].targetLayer !== null)) {
          const target = base[position].targetLayer;
          const row = select(node('button', target === layerIndex ? 'g-row g-shown' : 'g-row'), target);
          row.style.setProperty('--layer', colorOf(target));
          row.append(node('span', 'g-how', `Hold ${keyName(position)}`), node('span', 'g-layer', nameOf(target)));
          guide.append(row);
        }
        place(guide, x, 446);
      }
    }
    return root;
  }

  return { SIZE, PLACES, isGo60, legend, outcome, layerStack, layerDeciding, render };
})();

if (typeof module !== 'undefined') module.exports = Go60;

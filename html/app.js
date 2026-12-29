const app = document.getElementById('app');
const post = (name, data = {}) => fetch('https://' + GetParentResourceName() + '/' + name, { method: 'POST', body: JSON.stringify(data) });

function h(tag, attrs = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k.includes('-')) el.setAttribute(k, v);
    else el[k] = v;
  }
  el.append(...kids);
  return el;
}
const select = items => h('select', {}, ...items.map(i => h('option', { value: i.id }, i.label)));

function render(d) {
  const t = k => d.labels[k] || k;
  const show = select([...d.shows, { id: 'custom', label: t('custom') }]);
  const location = select(d.locations);
  const colour = select([{ id: '', label: t('colour_default') }, ...d.colours.map(c => ({ id: c, label: t('colour_' + c) }))]);
  const text = h('input', { maxLength: d.max, placeholder: t('text_hint'),
    onfocus: () => post('typing', { on: true }), onblur: () => post('typing', { on: false }) });
  const textRow = h('label', { hidden: true }, t('text'), text);
  show.addEventListener('change', () => { textRow.hidden = show.value !== 'custom'; });

  app.replaceChildren(h('div', { className: 'win' },
    h('header', {}, h('h1', {}, t('title')), h('button', { title: t('close'), 'aria-label': t('close'), onclick: () => post('close') }, '×')),
    h('div', { className: 'muted' }, d.running ? '● ' + t('running') : '○ ' + t('idle')),
    h('label', {}, t('display'), show), textRow,
    h('label', {}, t('location'), location),
    h('label', {}, t('colour'), colour),
    d.light ? h('div', { className: 'muted' }, d.light) : '',
    h('button', { className: 'primary', disabled: !!d.light, onclick: () => post('start', { show: show.value, location: location.value, colour: colour.value, text: text.value }) }, t('start')),
    h('button', { className: 'solid', disabled: !d.running, onclick: () => post('stop') }, t('stop'))));
  app.hidden = false;
}

window.addEventListener('message', e => {
  if (e.data.action === 'show') render(e.data);
  if (e.data.action === 'hide') app.hidden = true;
});
window.addEventListener('keydown', e => { if (e.key === 'Escape') post('close'); });

(() => {
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'bcgaming-map';
  const post = async (name, payload = {}) => {
    if (typeof fetch !== 'function' || typeof GetParentResourceName !== 'function') return {};
    try {
      const response = await fetch(`https://${resource}/${name}`, {
        method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(payload)
      });
      return await response.json();
    } catch (_) { return {}; }
  };
  const el = id => document.getElementById(id);
  const count = value => Array.isArray(value) ? value.length : Array.isArray(value?.items) ? value.items.length : Array.isArray(value?.postals) ? value.postals.length : 0;
  const close = () => post('close');
  el('close')?.addEventListener('click', close);
  el('refresh')?.addEventListener('click', async () => {
    const data = await post('refresh');
    if (data && Object.keys(data).length) renderData(data);
    el('notice').textContent = 'Refresh requested.';
  });
  document.querySelectorAll('[data-layer]').forEach(input => {
    input.addEventListener('change', () => {
      input.closest('label')?.classList.toggle('layer-off', !input.checked);
    });
  });
  function renderData(data) {
    const totals = ['postals','pois','zones','businesses','roads','buildings','jurisdictions']
      .map(key => `${key}: ${count(data[key])}`).join('  •  ');
    el('data-summary').textContent = totals;
    if (data.permissions) {
      el('editor-value').textContent = data.permissions.editor ? 'Authorized' : 'No editor access';
    }
    if (data.integrations?.bcmdt === true) el('dispatch-value').textContent = 'Adapter enabled';
    else el('dispatch-value').textContent = 'Disabled';
  }
  window.addEventListener('message', event => {
    const message = event.data || {};
    if (message.action === 'open') document.body.classList.add('visible');
    if (message.action === 'close') document.body.classList.remove('visible');
    if (message.action === 'mapData') renderData(message.data || {});
    if (message.action === 'postal') el('postal-value').textContent = message.code || 'Not available';
  });
  document.addEventListener('keydown', event => { if (event.key === 'Escape') close(); });
  document.body.classList.add('visible');
  post('refresh').then(data => { if (data && Object.keys(data).length) renderData(data); });
})();

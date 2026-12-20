'use strict';
document.querySelectorAll('[data-user]').forEach(button => {
  button.addEventListener('click', () => {
    button.form.elements.user.value = button.dataset.user;
    button.form.elements.password.focus();
  });
});
const search = document.querySelector('[data-search]');
if (search) {
  const applyClassSearch = (sync = false) => {
    let count = 0;
    const word = search.value.trim().toLocaleLowerCase('vi');
    document.querySelectorAll('[data-course]').forEach(card => {
      card.hidden = !card.textContent.toLocaleLowerCase('vi').includes(word);
      if (!card.hidden) count++;
    });
    const empty = document.querySelector('[data-empty]');
    if (empty) empty.hidden = count > 0;
    if (sync) {
      const url = new URL(location.href);
      if (search.value.trim()) url.searchParams.set('q', search.value.trim());
      else url.searchParams.delete('q');
      history.replaceState(null, '', url);
    }
  };
  const params = new URLSearchParams(location.search);
  if (params.get('q')) search.value = params.get('q');
  search.addEventListener('input', () => applyClassSearch(true));
  applyClassSearch(false);
}
const changed = new Set();
document.querySelectorAll('.score').forEach(input => {
  input.addEventListener('input', () => {
    changed.add(input.form);
    input.closest('tr').classList.add('changed');
  });
});
document.addEventListener('submit', event => {
  const form = event.target;
  if ([...changed].some(other => other !== form)) {
    if (!confirm('Có dòng điểm khác chưa lưu. Tiếp tục sẽ bỏ thay đổi ở dòng đó.')) {
      event.preventDefault(); return;
    }
  }
  const msg = event.submitter?.dataset.confirm || form.dataset.confirm;
  if (msg && !confirm(msg)) { event.preventDefault(); return; }
  changed.clear();
});
window.addEventListener('beforeunload', event => {
  if (changed.size) { event.preventDefault(); event.returnValue = ''; }
});

const roleSelect = document.querySelector('[data-role]');
if (roleSelect) {
  const toggle = () => document.querySelectorAll('[data-ref]').forEach(label => {
    label.hidden = label.dataset.ref !== roleSelect.value;
    const select = label.querySelector('select');
    select.disabled = label.hidden;
    select.required = !label.hidden;
  });
  roleSelect.addEventListener('change', toggle);
  toggle();
}
const queryBox = document.querySelector('[data-filter]');
if (queryBox) {
  const entries = Array.from(document.querySelectorAll('[data-entry]'));
  const group = document.querySelector('[data-group]');
  const prev = document.querySelector('[data-prev]');
  const next = document.querySelector('[data-next]');
  const norm = value => value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replaceAll('đ','d');
  const params = new URLSearchParams(location.search);
  if (params.get('q')) queryBox.value = params.get('q');
  if (group && params.get('group')) group.value = params.get('group');
  let page = Math.max(0, (parseInt(params.get('page') || '1', 10) || 1) - 1);
  function show(sync = false) {
    const q = norm(queryBox.value.trim());
    const subset = entries.filter(row => (!group || !group.value || group.value === row.dataset.groupName) &&
      norm(row.textContent).includes(q));
    const maxPage = Math.max(0, Math.ceil(subset.length / 10) - 1);
    if (page > maxPage) page = maxPage;
    const start = page*10;
    entries.forEach(row => row.hidden = true);
    subset.slice(start,start+10).forEach(row => row.hidden = false);
    document.querySelector('[data-range]').textContent = subset.length ?
      (start+1)+'–'+Math.min(start+10,subset.length)+' / '+subset.length+' kết quả' : 'Không tìm thấy dữ liệu';
    prev.disabled = !page;
    next.disabled = start+10 >= subset.length;
    if (sync) {
      const url = new URL(location.href);
      if (queryBox.value.trim()) url.searchParams.set('q', queryBox.value.trim()); else url.searchParams.delete('q');
      if (group && group.value) url.searchParams.set('group', group.value); else url.searchParams.delete('group');
      if (page > 0) url.searchParams.set('page', String(page + 1)); else url.searchParams.delete('page');
      history.replaceState(null, '', url);
    }
  }
  prev.onclick = () => {page--; show(true);};
  next.onclick = () => {page++; show(true);};
  queryBox.oninput = () => {page=0; show(true);};
  if (group) group.onchange = () => {page=0; show(true);};
  show(false);
}

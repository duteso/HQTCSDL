'use strict';
document.querySelectorAll('[data-user]').forEach(button => {
  button.onclick = () => {
    button.form.elements.user.value = button.dataset.user;
    button.form.elements.password.focus();
  };
});
document.querySelectorAll('[data-confirm]').forEach(form => {
  form.onsubmit = () => confirm('Xác nhận ' + form.querySelector('button').textContent.toLowerCase() + '?');
});
document.querySelector('#search')?.addEventListener('input', event => {
  const term = event.target.value.trim().toLocaleLowerCase('vi');
  let count = 0;
  for(const row of document.querySelectorAll('tbody tr')){
    row.hidden = !row.textContent.toLocaleLowerCase('vi').includes(term);
    if(!row.hidden) count++;
  }
  document.querySelector('#count').textContent = count + ' bản ghi';
});
const role = document.querySelector('#role-select');
function showProfile(){
  document.querySelectorAll('[data-link]').forEach(label => {
    label.hidden = label.dataset.link !== 'Ma'+role.value;
    label.style.display = label.hidden ? 'none' : '';
    label.querySelector('select').disabled = label.hidden;
    label.querySelector('select').required = !label.hidden;
  });
}
if(role){role.addEventListener('change',showProfile);showProfile();}
document.querySelectorAll('[data-clear]').forEach(button => {
  button.onclick = event => {
    if(!confirm('Xóa hai đầu điểm và giữ đăng ký lớp?')) return event.preventDefault();
    button.form.elements.DiemQT.value = '';
    button.form.elements.DiemThi.value = '';
  };
});

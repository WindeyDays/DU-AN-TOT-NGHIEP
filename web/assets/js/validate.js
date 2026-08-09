// ============================================================
// validate.js — validate số điện thoại Việt Nam (dùng chung)
// Quy tắc: bắt đầu bằng số 0, đủ 10 chữ số, chỉ chứa số.
// ============================================================
function attachPhoneValidation(inputId, hintId, formId) {
  const input = document.getElementById(inputId);
  const hint = document.getElementById(hintId);
  if (!input) return;

  function isValidPhone(value) {
    return /^0[0-9]{9}$/.test(value.trim());
  }

  function check() {
    const value = input.value.trim();
    if (value === '') {
      // Rỗng: để required lo, không hiện lỗi định dạng ở đây
      input.classList.remove('is-invalid');
      if (hint) hint.style.display = 'none';
      return true;
    }
    const valid = isValidPhone(value);
    input.classList.toggle('is-invalid', !valid);
    if (hint) hint.style.display = valid ? 'none' : 'block';
    return valid;
  }

  input.addEventListener('input', check);
  input.addEventListener('blur', check);

  const form = formId ? document.getElementById(formId) : input.closest('form');
  if (form) {
    form.addEventListener('submit', function (e) {
      if (input.value.trim() !== '' && !check()) {
        e.preventDefault();
        input.focus();
      }
    });
  }
}

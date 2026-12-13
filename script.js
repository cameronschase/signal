// Copy the armored public key to the clipboard.
(() => {
  const btn = document.getElementById('copyKey');
  const status = document.getElementById('copyStatus');
  const block = document.getElementById('keyBlock');
  if (!btn || !block) return;

  btn.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(block.textContent.trim() + '\n');
      status.textContent = 'Public key copied.';
    } catch {
      // Clipboard can be unavailable (permissions, old browsers): open the
      // block and select it so the visitor can copy by hand.
      block.closest('details').open = true;
      const range = document.createRange();
      range.selectNodeContents(block);
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(range);
      status.textContent = "Couldn't copy automatically; the key is selected below.";
    }
    setTimeout(() => { status.textContent = ''; }, 4000);
  });
})();

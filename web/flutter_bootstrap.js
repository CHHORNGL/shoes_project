{{flutter_js}}
{{flutter_build_config}}
window.addEventListener('flutter-first-frame', () => { performance.mark('storefront-first-frame'); document.getElementById('startup')?.remove(); }, {once: true});
_flutter.loader.load({
  config: {canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href}
}).catch(() => {
  const panel = document.getElementById('startup');
  if (panel) {
    panel.querySelector('p').textContent = 'The store could not load. Check your connection and try again.';
    const retry = document.createElement('button');
    retry.textContent = 'Reload store';
    retry.onclick = () => location.reload();
    panel.appendChild(retry);
  }
});

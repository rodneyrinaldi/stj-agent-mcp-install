// Mostra a versão mais recente publicada no GitHub Releases. Se a consulta
// falhar, a página continua com os dados fixos do HTML, que sempre valem.
(function () {
  "use strict";

  var REPO = "rodneyrinaldi/stj-agent-mcp-install";
  var ARQUIVO = /^stj-mcp-setup-(\d+\.\d+\.\d+)\.exe$/;
  var PREFIXO = "https://github.com/" + REPO + "/releases/download/";

  function el(id) { return document.getElementById(id); }

  function megabytes(bytes) { return Math.round(bytes / 1048576) + " MB"; }

  function dataBr(iso) {
    var d = new Date(iso);
    return isNaN(d) ? null : d.toLocaleDateString("pt-BR", { timeZone: "America/Sao_Paulo" });
  }

  function aplicar(release) {
    var asset = (release.assets || []).filter(function (a) { return ARQUIVO.test(a.name); })[0];
    if (!asset) return;
    var versao = ARQUIVO.exec(asset.name)[1];
    var hash = /^sha256:([0-9a-f]{64})$/.exec(asset.digest || "");
    var url = asset.browser_download_url;
    // Só aceita um link de download deste repositório, com hash conhecido.
    if (!hash || typeof url !== "string" || url.indexOf(PREFIXO) !== 0) return;

    document.querySelectorAll("[data-download]").forEach(function (a) { a.href = url; });
    el("versao").textContent = versao;
    el("tamanho").textContent = megabytes(asset.size);
    var data = dataBr(release.published_at);
    if (data) el("data").textContent = data;
    el("sha256").textContent = hash[1];
    el("comando").textContent = "Get-FileHash .\\" + asset.name;
  }

  function ativarCopia() {
    var botao = el("copiar");
    if (!navigator.clipboard) return;
    botao.hidden = false;
    botao.addEventListener("click", function () {
      navigator.clipboard.writeText(el("sha256").textContent).then(function () {
        botao.textContent = "Copiado";
        setTimeout(function () { botao.textContent = "Copiar"; }, 2000);
      });
    });
  }

  // Um link para uma dúvida (#navegador) abre a resposta.
  function abrirDuvida() {
    var alvo = location.hash && document.getElementById(location.hash.slice(1));
    if (alvo && alvo.tagName === "DETAILS") alvo.open = true;
  }

  ativarCopia();
  abrirDuvida();
  window.addEventListener("hashchange", abrirDuvida);
  fetch("https://api.github.com/repos/" + REPO + "/releases/latest", {
    headers: { Accept: "application/vnd.github+json" }
  })
    .then(function (r) { return r.ok ? r.json() : null; })
    .then(function (release) { if (release) aplicar(release); })
    .catch(function () {});
})();

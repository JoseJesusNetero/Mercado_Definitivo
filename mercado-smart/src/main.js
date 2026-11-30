import './style.css';
import { extrairDadosPdf } from './pdf-parser.js';
import { state, saveState, registrarImportacao, registrarDistribuidora, registrarProdutoAuto } from './state.js';
import { analisarCotas } from './analyzer.js';

// Lógica de Autenticação
const authScreen = document.getElementById('auth-screen');
const mainApp = document.getElementById('main-app');
const loginForm = document.getElementById('login-form');
const registerForm = document.getElementById('register-form');
const authStatus = document.getElementById('auth-status');
const tabLogin = document.getElementById('tab-login');
const tabRegister = document.getElementById('tab-register');
const btnLogout = document.getElementById('btn-logout');
const btnClearHistory = document.getElementById('btn-clear-history'); // NOVO BOTÃO

if (localStorage.getItem('jwt_token')) {
  authScreen.style.display = 'none';
  mainApp.style.display = 'flex';
} else {
  authScreen.style.display = 'flex';
  mainApp.style.display = 'none';
}

tabLogin.addEventListener('click', () => {
  tabLogin.classList.add('active'); tabRegister.classList.remove('active');
  loginForm.style.display = 'flex'; registerForm.style.display = 'none';
  authStatus.innerHTML = '';
});
tabRegister.addEventListener('click', () => {
  tabRegister.classList.add('active'); tabLogin.classList.remove('active');
  registerForm.style.display = 'flex'; loginForm.style.display = 'none';
  authStatus.innerHTML = '';
});

loginForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  authStatus.innerHTML = '<span style="color: var(--primary);">Autenticando...</span>';
  try {
    const res = await fetch('http://localhost:8080/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: document.getElementById('login-email').value, senha: document.getElementById('login-senha').value })
    });
    if (!res.ok) throw new Error('Credenciais inválidas');
    const data = await res.json();
    localStorage.setItem('jwt_token', data.token);
    window.location.reload();
  } catch (err) {
    authStatus.innerHTML = '<span style="color: var(--danger);">❌ ' + err.message + '</span>';
  }
});

registerForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  authStatus.innerHTML = '<span style="color: var(--primary);">Cadastrando...</span>';
  try {
    const res = await fetch('http://localhost:8080/api/auth/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ 
        nome: document.getElementById('reg-nome').value,
        email: document.getElementById('reg-email').value,
        senha: document.getElementById('reg-senha').value
      })
    });
    if (!res.ok) throw new Error('E-mail já cadastrado ou dados inválidos');
    authStatus.innerHTML = '<span style="color: var(--success);">✅ Cadastrado! Fazendo login...</span>';
    document.getElementById('login-email').value = document.getElementById('reg-email').value;
    document.getElementById('login-senha').value = document.getElementById('reg-senha').value;
    loginForm.dispatchEvent(new Event('submit'));
  } catch (err) {
    authStatus.innerHTML = '<span style="color: var(--danger);">❌ ' + err.message + '</span>';
  }
});

btnLogout.addEventListener('click', () => {
  localStorage.removeItem('jwt_token');
  window.location.reload();
});

// NOVA FUNÇÃO: Limpar Histórico
btnClearHistory.addEventListener('click', () => {
  if(confirm("Tem certeza que deseja apagar todo o histórico de PDFs lidos? Seus produtos manuais e cadastro continuarão salvos.")) {
    // Limpa apenas o histórico de leituras
    state.quotes = [];
    state.imports = [];
    localStorage.setItem('ms_quotes', JSON.stringify([]));
    localStorage.setItem('ms_imports', JSON.stringify([]));
    
    // Atualiza a tela
    renderHistory();
    renderAnalysis([]);
    document.getElementById('upload-status').innerHTML = "<p style='color: var(--warning); text-align: center;'>🗑️ Histórico limpo! Você já pode subir os PDFs novamente.</p>";
  }
});


// Lógica do MercadoSmart
const fileInput = document.getElementById('pdf-upload');
const quotesList = document.getElementById('quotes-list');
const analysisList = document.getElementById('analysis-list');
const uploadStatus = document.getElementById('upload-status');
const productForm = document.getElementById('product-form');
const catalogManagerList = document.getElementById('catalog-manager-list');

const catalogoModal = document.getElementById('catalogo-modal');
const btnAbrirCatalogo = document.getElementById('btn-abrir-catalogo');
const btnFecharCatalogo = document.getElementById('btn-fechar-catalogo');
const catalogoList = document.getElementById('catalogo-list');

const distribuidoraModal = document.getElementById('distribuidora-modal');
const btnAbrirDistribuidora = document.getElementById('btn-abrir-distribuidoras');
const btnFecharDistribuidora = document.getElementById('btn-fechar-distribuidora');
const distribuidoraList = document.getElementById('distribuidora-list');

const confirmDistModal = document.getElementById('confirm-dist-modal');
const detectedNameDisplay = document.getElementById('detected-name-display');
const confirmDistInput = document.getElementById('confirm-dist-input');
const btnConfirmDist = document.getElementById('btn-confirm-dist');
const btnCancelDist = document.getElementById('btn-cancel-dist');

let dadosPdfPendentes = null;
let nomeArquivoPendente = "";
let hashArquivoPendente = "";

productForm.addEventListener('submit', (e) => {
  e.preventDefault();
  const newProduct = {
    id: Date.now().toString(),
    name: document.getElementById('prod-name').value.trim(),
    category: document.getElementById('prod-category').value.trim(),
    salePrice: parseFloat(document.getElementById('prod-price').value),
    imageUrl: ''
  };
  state.products.push(newProduct);
  saveState();
  uploadStatus.innerHTML = "<p style='color: var(--success); text-align: center;'>✅ Produto " + newProduct.name + " cadastrado!</p>";
  setTimeout(() => uploadStatus.innerHTML = '', 3000);
  productForm.reset();
  renderCatalogManager();
});

fileInput.addEventListener('change', async (e) => {
  if (e.target.files.length > 0) {
    const file = e.target.files[0];
    nomeArquivoPendente = file.name;
    hashArquivoPendente = file.name + "-" + file.size + "-" + file.lastModified;

    const jaImportado = state.imports.find(i => i.hash === hashArquivoPendente);
    if (jaImportado) {
      uploadStatus.innerHTML = "<p style='color: var(--danger); font-weight: bold; text-align: center;'>⚠️ Este arquivo já foi importado. Use o botão Limpar Histórico para subir de novo.</p>";
      return;
    }

    uploadStatus.innerHTML = "<p style='color: var(--primary); text-align: center;'>⏳ Lendo o PDF... Aguarde...</p>";

    try {
      const { items, distributorName } = await extrairDadosPdf(file);
      dadosPdfPendentes = items;
      
      detectedNameDisplay.innerText = distributorName;
      confirmDistInput.value = distributorName;
      confirmDistModal.classList.add('show');
      uploadStatus.innerHTML = ""; 

    } catch (error) {
      console.error(error);
      uploadStatus.innerHTML = "<p style='color: var(--danger); text-align: center;'>❌ Erro ao ler PDF.</p>";
    }
  }
});

btnConfirmDist.addEventListener('click', async () => {
  const nomeFinal = confirmDistInput.value.trim() || "Distribuidora Desconhecida";
  confirmDistModal.classList.remove('show');
  
  if (!dadosPdfPendentes) return;

  uploadStatus.innerHTML = "<p style='color: var(--primary); text-align: center;'>⏳ Processando...</p>";

  try {
    const imp = registrarImportacao(nomeArquivoPendente, hashArquivoPendente);
    registrarDistribuidora(nomeFinal);
    
    const comVinculo = dadosPdfPendentes.map(item => {
      let produtoInterno = state.products.find(p => 
        p.name.toLowerCase() === item.rawName.toLowerCase() ||
        p.name.toLowerCase().includes(item.rawName.toLowerCase()) ||
        item.rawName.toLowerCase().includes(p.name.toLowerCase())
      );
      
      if (!produtoInterno) { produtoInterno = registrarProdutoAuto(item.rawName); }
      
      return { ...item, fornecedor: nomeFinal, produtoInternoId: produtoInterno ? produtoInterno.id : null, matchStatus: 'AUTOMÁTICO' };
    });

    const analisados = analisarCotas(comVinculo, state.quotes);
    state.quotes.push(...analisados);
    saveState();
    
    uploadStatus.innerHTML = "<p style='color: var(--success); text-align: center;'>✅ Importado! Distribuidora: <strong>" + nomeFinal + "</strong></p>";
    
    renderAnalysis(analisados);
    renderHistory();
    renderCatalogManager();

  } catch (error) {
    console.error(error);
    uploadStatus.innerHTML = "<p style='color: var(--danger); text-align: center;'>❌ Erro ao salvar os dados.</p>";
  } finally {
    dadosPdfPendentes = null; 
  }
});

btnCancelDist.addEventListener('click', () => {
  confirmDistModal.classList.remove('show');
  dadosPdfPendentes = null;
  uploadStatus.innerHTML = "<p style='color: var(--danger); text-align: center;'>❌ Importação cancelada.</p>";
  fileInput.value = ""; 
});

function getImagemProduto(produtoId) {
  if (!produtoId) return null;
  const prod = state.products.find(p => p.id === produtoId);
  return prod && prod.imageUrl ? prod.imageUrl : null;
}

function renderHistory() {
  if (state.quotes.length === 0) { quotesList.innerHTML = '<p class="empty-msg">Nenhum item importado.</p>'; return; }
  quotesList.innerHTML = state.quotes.map(q => {
    const imgUrl = getImagemProduto(q.produtoInternoId);
    const imgHtml = imgUrl ? "<img src='" + imgUrl + "' class='item-img'>" : "<div class='item-img-placeholder'>📦</div>";
    return "<div class='quote-item'>" + imgHtml + "<div class='item-info'><strong>" + q.rawName + "</strong> (Ref: " + q.refInterna + ")<br><small style='color: var(--text-muted);'>" + q.fornecedor + " | " + q.unidade + " | <span style='color: var(--success)'>" + q.matchStatus + "</span></small></div><div class='price'>R$ " + (q.precoKG?.toFixed(2) || '0.00') + "</div></div>";
  }).reverse().join('');
}

function renderAnalysis(analisados) {
  if (!analisados || analisados.length === 0) { analysisList.innerHTML = '<p class="empty-msg">Aguardando importação...</p>'; return; }
  analysisList.innerHTML = analisados.map(item => {
    let cor = 'var(--text-muted)'; let sinal = '';
    if (item.classificacao === 'AUMENTOU') { cor = 'var(--danger)'; sinal = '↑'; }
    if (item.classificacao === 'DIMINUIU') { cor = 'var(--success)'; sinal = '↓'; }
    if (item.classificacao === 'NOVO') { cor = 'var(--primary)'; sinal = '★'; }
    if (item.classificacao === 'SEM ALTERAÇÃO') { cor = 'var(--warning)'; sinal = '='; }
    const imgUrl = getImagemProduto(item.produtoInternoId);
    const imgHtml = imgUrl ? "<img src='" + imgUrl + "' class='item-img'>" : "<div class='item-img-placeholder'>📦</div>";
    return "<div class='analysis-item' style='border-left-color: " + cor + "'>" + imgHtml + "<div class='item-info'><h3>" + item.rawName + "</h3><p>Anterior: <strong>R$ " + (item.precoAnterior !== null ? item.precoAnterior.toFixed(2) : '-') + "</strong> | Atual: <strong>R$ " + item.precoKG?.toFixed(2) + "</strong><br><small>Distribuidora: " + item.fornecedor + "</small></p><span class='badge' style='background: " + cor + "; color: #000;'>" + sinal + " " + item.classificacao + " " + (item.variacao != 0 ? "(" + item.variacao + "%)" : '') + "</span></div></div>";
  }).join('');
}

function renderCatalogManager() {
  if (state.products.length === 0) { catalogManagerList.innerHTML = '<p class="empty-msg">Nenhum produto no catálogo.</p>'; return; }
  catalogManagerList.innerHTML = state.products.map(prod => {
    const imgHtml = prod.imageUrl ? "<img src='" + prod.imageUrl + "'>" : "<div style='font-size: 2rem; margin-bottom: 5px;'>📦</div>";
    return "<button class='product-btn' onclick=\"adicionarImagem('" + prod.id + "')\">" + imgHtml + "<span>" + prod.name + "</span><small style='color: var(--text-muted); font-weight: normal;'>Add imagem</small></button>";
  }).join('');
}

window.adicionarImagem = function(produtoId) {
  const prod = state.products.find(p => p.id === produtoId);
  const url = prompt("Cole o link (URL) da imagem para o produto:\n" + prod.name);
  if (url && url.trim() !== '') {
    prod.imageUrl = url.trim();
    saveState();
    renderCatalogManager();
    renderHistory();
    alert("Imagem vinculada!");
  }
};

btnAbrirCatalogo.addEventListener('click', () => {
  if (state.products.length === 0) return alert("Nenhum produto cadastrado.");
  catalogoList.innerHTML = state.products.map(prod => {
    const imgHtml = prod.imageUrl ? "<img src='" + prod.imageUrl + "'>" : "<div style='height: 120px; display:flex; align-items:center; justify-content:center; background: var(--bg-body); border-radius: 8px; margin-bottom: 10px; font-size: 2rem;'>📦</div>";
    return "<div class='consulta-card'>" + imgHtml + "<h4>" + prod.name + "</h4><p style='color: var(--primary); font-weight: bold;'>R$ " + (prod.salePrice || 0).toFixed(2) + "</p><p style='font-size: 0.8rem; color: var(--text-muted);'>" + prod.category + "</p></div>";
  }).join('');
  catalogoModal.classList.add('show');
});
btnFecharCatalogo.addEventListener('click', () => catalogoModal.classList.remove('show'));

btnAbrirDistribuidora.addEventListener('click', () => {
  if (state.quotes.length === 0) return alert("Nenhum PDF importado ainda.");
  const agrupado = {};
  state.quotes.forEach(q => {
    if (!agrupado[q.fornecedor]) agrupado[q.fornecedor] = [];
    agrupado[q.fornecedor].push(q);
  });

  distribuidoraList.innerHTML = Object.keys(agrupado).map(fornecedor => {
    const produtosHtml = agrupado[fornecedor].map(prod => {
      const imgUrl = getImagemProduto(prod.produtoInternoId);
      const imgHtml = imgUrl ? "<img src='" + imgUrl + "'>" : "<div style='width:40px; height:40px; display:flex; align-items:center; justify-content:center; background:var(--bg-input); border-radius:6px;'>📦</div>";
      return "<div class='produto-card-dist'>" + imgHtml + "<div><strong style='font-size: 0.9rem;'>" + prod.rawName + "</strong><br><small style='color: var(--primary);'>R$ " + prod.precoKG.toFixed(2) + "</small></div></div>";
    }).join('');
    return "<div class='distribuidora-group'><h3>🏢 " + fornecedor + " <small style='color: var(--text-muted); font-size: 0.8rem;'>(" + agrupado[fornecedor].length + " itens)</small></h3><div class='produtos-grid'>" + produtosHtml + "</div></div>";
  }).join('');
  distribuidoraModal.classList.add('show');
});
btnFecharDistribuidora.addEventListener('click', () => distribuidoraModal.classList.remove('show'));

window.addEventListener('click', (e) => {
  if (e.target === catalogoModal) catalogoModal.classList.remove('show');
  if (e.target === distribuidoraModal) distribuidoraModal.classList.remove('show');
});

document.addEventListener('DOMContentLoaded', () => {
  renderHistory();
  renderCatalogManager();
});

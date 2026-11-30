#!/bin/bash
echo "🚀 Instaurando o Frontend do MercadoSmart com Integração Java (Login)..."
mkdir -p src

cat << 'EOF' > index.html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MercadoSmart - Gestão Inteligente</title>
  <link rel="stylesheet" href="/src/style.css" />
</head>
<body>
  <!-- TELA DE LOGIN / CADASTRO -->
  <div id="auth-screen" class="auth-container">
    <div class="panel auth-panel">
      <h1>🛒 MercadoSmart</h1>
      <p>Acesso exclusivo para Distribuidoras</p>
      
      <div class="auth-tabs">
        <button id="tab-login" class="active">Login</button>
        <button id="tab-register">Cadastrar</button>
      </div>

      <form id="login-form" class="auth-form">
        <input type="email" id="login-email" placeholder="E-mail corporativo" required>
        <input type="password" id="login-senha" placeholder="Senha" required>
        <button type="submit" class="btn-primary" style="width: 100%;">Entrar no Sistema</button>
      </form>

      <form id="register-form" class="auth-form" style="display: none;">
        <input type="text" id="reg-nome" placeholder="Nome da Distribuidora" required>
        <input type="email" id="reg-email" placeholder="E-mail corporativo" required>
        <input type="password" id="reg-senha" placeholder="Crie uma Senha" required>
        <button type="submit" class="btn-secondary" style="width: 100%; color: #000;">Cadastrar e Acessar</button>
      </form>
      
      <div id="auth-status" style="margin-top: 15px; text-align: center; font-size: 0.9rem;"></div>
    </div>
  </div>

  <!-- APLICAÇÃO PRINCIPAL (Oculta até logar) -->
  <div id="main-app" class="app-container" style="display: none;">
    <header>
      <div style="display: flex; justify-content: space-between; align-items: center; width: 100%;">
        <div>
          <h1>🛒 MercadoSmart</h1>
          <p>Monitoramento Inteligente de Preços</p>
        </div>
        <button id="btn-logout" class="btn-secondary" style="background: var(--danger); color: white;">Sair</button>
      </div>
      <div class="header-buttons" style="margin-top: 15px;">
        <button id="btn-abrir-catalogo" class="btn-primary">🖼️ Catálogo Interno</button>
        <button id="btn-abrir-distribuidoras" class="btn-secondary">🏢 Produtos por Distribuidora</button>
      </div>
    </header>

    <section class="panel register-section">
      <h2>📦 Cadastrar Produto Manual</h2>
      <form id="product-form" class="inline-form">
        <input type="text" id="prod-name" placeholder="Nome do Produto" required>
        <input type="text" id="prod-category" placeholder="Categoria" required>
        <input type="number" id="prod-price" placeholder="Preço Venda (R$)" step="0.01" required>
        <button type="submit" class="btn-primary">Cadastrar</button>
      </form>
    </section>

    <main>
      <section class="panel upload-section">
        <h2>1. Importar PDF do Fornecedor</h2>
        <label class="upload-box" id="drop-zone">
          <input type="file" id="pdf-upload" accept="application/pdf" style="display: none;" />
          <p>Arraste ou clique para selecionar o PDF</p>
          <span class="btn-primary">📁 Procurar Arquivo</span>
        </label>
        <div id="upload-status"></div>
      </section>

      <section class="results-section">
        <div class="panel">
          <h2>2. Histórico Geral de Itens</h2>
          <div id="quotes-list" class="list-container"><p class="empty-msg">Nenhum item.</p></div>
        </div>
        <div class="panel">
          <h2>3. Análise da Última Importação</h2>
          <div id="analysis-list" class="list-container"><p class="empty-msg">Aguardando...</p></div>
        </div>
      </section>
    </main>

    <section class="panel catalog-manager-section">
      <h2>🖼️ Gerenciar Imagens dos Produtos</h2>
      <div id="catalog-manager-list" class="catalog-grid"><p class="empty-msg">Nenhum produto.</p></div>
    </section>
  </div>

  <!-- MODAIS (Catálogo, Distribuidora, Confirmação de PDF) -->
  <div id="catalogo-modal" class="modal">
    <div class="modal-content panel">
      <span class="close-modal" id="btn-fechar-catalogo">&times;</span>
      <h2>🖼️ Catálogo Visual de Produtos</h2>
      <div id="catalogo-list" class="consulta-grid"></div>
    </div>
  </div>

  <div id="distribuidora-modal" class="modal">
    <div class="modal-content panel">
      <span class="close-modal" id="btn-fechar-distribuidora">&times;</span>
      <h2>🏢 Produtos por Distribuidora</h2>
      <div id="distribuidora-list" class="distribuidora-container"></div>
    </div>
  </div>

  <div id="confirm-dist-modal" class="modal">
    <div class="modal-content panel" style="max-width: 500px;">
      <h2>🏢 Confirmar Distribuidora</h2>
      <p style="color: var(--text-muted); margin-bottom: 1rem;">O sistema detectou o seguinte nome no PDF:</p>
      <div style="background: var(--bg-body); padding: 1rem; border-radius: 8px; border: 1px solid var(--primary); margin-bottom: 1rem; text-align: center;">
        <h3 id="detected-name-display" style="color: var(--primary); margin: 0;">Nome</h3>
      </div>
      <input type="text" id="confirm-dist-input" placeholder="Nome da Distribuidora" style="width: 100%; margin-bottom: 1.5rem;">
      <div style="display: flex; gap: 10px;">
        <button id="btn-confirm-dist" class="btn-primary" style="flex: 1;">✅ Confirmar</button>
        <button id="btn-cancel-dist" class="btn-secondary" style="flex: 1; background: var(--danger); color: white;">❌ Cancelar</button>
      </div>
    </div>
  </div>

  <script type="module" src="/src/main.js"></script>
</body>
</html>
EOF

cat << 'EOF' > src/style.css
:root {
  --bg-body: #0a1128; --bg-panel: #112240; --bg-input: #1d2d50;
  --text-main: #ffffff; --text-muted: #8892b0; --border-white: #ffffff;
  --primary: #38bdf8; --secondary: #fbbf24; --success: #10b981; --danger: #ef4444; --warning: #f59e0b;
}
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: system-ui, sans-serif; background-color: var(--bg-body); color: var(--text-main); line-height: 1.5; min-height: 100vh; }

/* Tela de Login */
.auth-container { display: flex; justify-content: center; align-items: center; min-height: 100vh; padding: 1rem; }
.auth-panel { width: 100%; max-width: 400px; text-align: center; }
.auth-tabs { display: flex; margin: 1.5rem 0; border-bottom: 1px solid var(--border-white); }
.auth-tabs button { flex: 1; background: none; border: none; color: var(--text-muted); padding: 10px; cursor: pointer; font-size: 1.1rem; font-weight: bold; }
.auth-tabs button.active { color: var(--primary); border-bottom: 3px solid var(--primary); }
.auth-form { display: flex; flex-direction: column; gap: 1rem; }

/* App Principal */
.app-container { max-width: 1200px; margin: 0 auto; padding: 2rem 1rem; display: flex; flex-direction: column; }
header { margin-bottom: 2rem; text-align: center; }
header h1 { font-size: 2.5rem; color: var(--primary); text-shadow: 0 0 10px rgba(56, 189, 248, 0.3); }
header p { color: var(--text-muted); font-size: 1.1rem; margin-bottom: 1rem; }
.header-buttons { display: flex; gap: 1rem; justify-content: center; flex-wrap: wrap; }

.panel { background: var(--bg-panel); padding: 1.5rem; border-radius: 16px; border: 2px solid var(--border-white); box-shadow: 0 8px 16px rgba(0,0,0,0.3); margin-bottom: 1.5rem; }
.panel h2 { font-size: 1.2rem; margin-bottom: 1rem; color: var(--primary); border-bottom: 1px solid var(--bg-input); padding-bottom: 0.5rem; }
.inline-form { display: flex; gap: 1rem; flex-wrap: wrap; }
input, select { padding: 0.8rem 1rem; background: var(--bg-input); border: 1px solid var(--border-white); border-radius: 10px; color: var(--text-main); font-size: 1rem; flex: 1; min-width: 200px; outline: none; transition: 0.2s; }
input:focus { border-color: var(--primary); box-shadow: 0 0 8px rgba(56, 189, 248, 0.5); }
.btn-primary, .btn-secondary { border: none; padding: 0.8rem 1.5rem; border-radius: 10px; cursor: pointer; font-weight: bold; font-size: 1rem; transition: 0.2s; }
.btn-primary { background: var(--primary); color: #0a1128; } .btn-primary:hover { background: #7dd3fc; transform: translateY(-2px); }
.btn-secondary { background: var(--secondary); color: #0a1128; } .btn-secondary:hover { background: #fcd34d; transform: translateY(-2px); }

/* Restante do CSS (Mantido igual) */
.upload-box { display: flex; flex-direction: column; align-items: center; justify-content: center; border: 2px dashed var(--primary); background: var(--bg-input); border-radius: 12px; padding: 2rem; margin-top: 1rem; cursor: pointer; transition: 0.2s; }
.upload-box:hover { background: #253c6b; border-color: var(--border-white); }
.results-section { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 1.5rem; }
.list-container { max-height: 500px; overflow-y: auto; padding-right: 5px; }
.list-container::-webkit-scrollbar { width: 6px; } .list-container::-webkit-scrollbar-thumb { background: var(--bg-input); border-radius: 10px; }
.quote-item, .analysis-item { background: var(--bg-input); padding: 1rem; border-radius: 10px; margin-bottom: 0.8rem; border: 1px solid #2a3b5c; display: flex; gap: 15px; align-items: center; }
.item-info { flex: 1; }
.quote-item strong { color: #e2e8f0; }
.quote-item .price { font-weight: bold; color: var(--primary); font-size: 1.1rem; text-align: right; }
.analysis-item { border-left: 5px solid var(--border-white); align-items: flex-start; }
.analysis-item h3 { font-size: 1rem; margin-bottom: 0.5rem; }
.analysis-item p { font-size: 0.85rem; color: var(--text-muted); margin-bottom: 0.5rem; }
.item-img { width: 50px; height: 50px; border-radius: 8px; object-fit: cover; border: 1px solid var(--border-white); background: #fff;}
.item-img-placeholder { width: 50px; height: 50px; border-radius: 8px; display: flex; align-items: center; justify-content: center; background: var(--bg-panel); border: 1px dashed var(--text-muted); font-size: 1.5rem; }
.badge { display: inline-block; padding: 0.3rem 0.6rem; border-radius: 6px; font-size: 0.75rem; font-weight: bold; color: #000; }
.empty-msg { color: var(--text-muted); font-style: italic; text-align: center; padding: 2rem 0; grid-column: 1 / -1; }
.catalog-manager-section { margin-top: 2rem; }
.catalog-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(180px, 1fr)); gap: 1rem; }
.product-btn { background: var(--bg-input); border: 2px solid var(--border-white); color: var(--text-main); padding: 1rem; border-radius: 20px; cursor: pointer; display: flex; flex-direction: column; align-items: center; gap: 10px; transition: 0.2s; font-weight: bold; }
.product-btn:hover { background: #253c6b; transform: scale(1.02); }
.product-btn img { width: 60px; height: 60px; border-radius: 50%; object-fit: cover; border: 2px solid var(--primary); }
.modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; background-color: rgba(10, 17, 40, 0.85); backdrop-filter: blur(5px); align-items: center; justify-content: center; }
.modal.show { display: flex; }
.modal-content { width: 90%; max-width: 1000px; max-height: 85vh; overflow-y: auto; position: relative; }
.close-modal { position: absolute; top: 15px; right: 20px; font-size: 2rem; color: var(--text-muted); cursor: pointer; }
.close-modal:hover { color: var(--danger); }
.consulta-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(150px, 1fr)); gap: 1rem; margin-top: 1rem; }
.consulta-card { background: var(--bg-input); border-radius: 12px; padding: 1rem; text-align: center; border: 1px solid var(--border-white); }
.consulta-card img { width: 100%; height: 120px; object-fit: cover; border-radius: 8px; margin-bottom: 10px; border: 1px solid #2a3b5c; }
.consulta-card h4 { font-size: 0.9rem; margin-bottom: 5px; }
.distribuidora-container { display: flex; flex-direction: column; gap: 1.5rem; margin-top: 1rem; }
.distribuidora-group { background: var(--bg-input); border: 2px solid var(--primary); border-radius: 12px; padding: 1rem; }
.distribuidora-group h3 { color: var(--secondary); margin-bottom: 1rem; border-bottom: 1px dashed var(--text-muted); padding-bottom: 0.5rem; }
.produtos-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 1rem; }
.produto-card-dist { background: var(--bg-panel); padding: 10px; border-radius: 8px; display: flex; align-items: center; gap: 10px; }
.produto-card-dist img { width: 40px; height: 40px; border-radius: 6px; object-fit: cover; }
#confirm-dist-modal input { width: 100%; min-width: 100%; box-sizing: border-box; }
@media (max-width: 768px) {
  header h1 { font-size: 2rem; }
  .inline-form, .header-buttons { flex-direction: column; }
  input, .btn-primary, .btn-secondary { width: 100%; }
  .results-section { grid-template-columns: 1fr; }
}
EOF

cat << 'EOF' > src/state.js
export const state = {
  products: JSON.parse(localStorage.getItem('ms_products')) || [],
  suppliers: JSON.parse(localStorage.getItem('ms_suppliers')) || [],
  imports: JSON.parse(localStorage.getItem('ms_imports')) || [],
  quotes: JSON.parse(localStorage.getItem('ms_quotes')) || []
};

export function saveState() {
  localStorage.setItem('ms_products', JSON.stringify(state.products));
  localStorage.setItem('ms_suppliers', JSON.stringify(state.suppliers));
  localStorage.setItem('ms_imports', JSON.stringify(state.imports));
  localStorage.setItem('ms_quotes', JSON.stringify(state.quotes));
}

export function registrarImportacao(fileName, fileHash) {
  const jaExiste = state.imports.find(i => i.hash === fileHash);
  if (jaExiste) return { error: "Este arquivo já foi importado anteriormente." };
  const newImport = { id: Date.now().toString(), fileName, hash: fileHash, date: new Date().toISOString() };
  state.imports.unshift(newImport);
  saveState();
  return newImport;
}

export function registrarDistribuidora(name) {
  if (!name || name === 'Distribuidora Desconhecida') return;
  const exists = state.suppliers.find(s => s.name.toLowerCase() === name.toLowerCase());
  if (!exists) {
    state.suppliers.push({ id: Date.now().toString(), name: name });
    saveState();
  }
}

export function registrarProdutoAuto(nomeProduto) {
  const nomeLimpo = nomeProduto.trim();
  if (!nomeLimpo || nomeLimpo.length < 2) return null;
  const exists = state.products.find(p => p.name.toLowerCase() === nomeLimpo.toLowerCase() || p.name.toLowerCase().includes(nomeLimpo.toLowerCase()) || nomeLimpo.toLowerCase().includes(p.name.toLowerCase()));
  if (!exists) {
    const newProd = { id: Date.now().toString() + Math.random().toString(36).substr(2, 5), name: nomeLimpo, category: 'Detectado no PDF', salePrice: 0, imageUrl: '' };
    state.products.push(newProd);
    saveState();
    return newProd;
  }
  return exists;
}
EOF

cat << 'EOF' > src/pdf-parser.js
import * as pdfjsLib from 'pdfjs-dist';
pdfjsLib.GlobalWorkerOptions.workerSrc = "https://cdnjs.cloudflare.com/ajax/libs/pdf.js/" + pdfjsLib.version + "/pdf.worker.min.mjs";

export async function extrairDadosPdf(file) {
  const arrayBuffer = await file.arrayBuffer();
  const pdf = await pdfjsLib.getDocument({ data: arrayBuffer }).promise;
  
  let items = [];
  let distributorName = await detectarDistribuidoraGlobal(pdf);

  for (let i = 1; i <= pdf.numPages; i++) {
    const page = await pdf.getPage(i);
    const textContent = await page.getTextContent();
    const words = textContent.items.map(item => ({ str: item.str, x: item.transform[4], y: item.transform[5] })).filter(w => w.str.trim() !== '');
    const lines = groupByLine(words);
    
    for (const line of lines) {
      const row = extractRowData(line);
      if (row) { row.distributor = distributorName; items.push(row); }
    }
  }
  return { items, distributorName };
}

async function detectarDistribuidoraGlobal(pdf) {
  const frequencia = {};
  for (let i = 1; i <= Math.min(pdf.numPages, 5); i++) {
    const page = await pdf.getPage(i);
    const textContent = await page.getTextContent();
    const words = textContent.items.map(item => ({ str: item.str, x: item.transform[4], y: item.transform[5] })).filter(w => w.str.trim() !== '');
    const lines = groupByLine(words);
    for (const line of lines) {
      const text = line.words.map(w => w.str).join(' ').trim();
      if (text.length < 5 || text.length > 50) continue;
      if ((text.match(/\d/g) || []).length > 4) continue; 
      const lower = text.toLowerCase();
      if (lower.match(/(preço|produto|código|unidade|quantidade|total|descrição|valor|vlr)/)) continue;
      frequencia[text] = (frequencia[text] || 0) + 1;
    }
  }
  let melhorTexto = "Distribuidora Desconhecida"; let maxAparicoes = 0;
  for (const texto in frequencia) { if (frequencia[texto] > maxAparicoes) { maxAparicoes = frequencia[texto]; melhorTexto = texto; } }
  return melhorTexto;
}

function groupByLine(words, tolerance = 5) {
  const sorted = [...words].sort((a, b) => b.y - a.y || a.x - b.x);
  const lines = []; let currentLine = null;
  for (const word of sorted) {
    if (!currentLine || Math.abs(word.y - currentLine.y) > tolerance) { currentLine = { y: word.y, words: [] }; lines.push(currentLine); }
    currentLine.words.push(word);
  }
  return lines;
}

function extractRowData(line) {
  const text = line.words.map(w => w.str).join(' ').trim();
  const match = text.match(/^(\d+)\s+([A-Za-zÀ-ÿ0-9\s]{2,}?)\s+(KG|UN|CX|L|PC|FD|G|ML)?\s*(\d+[.,]?\d*)$/i);
  if (match) {
    return { refInterna: match[1], rawName: match[2].trim(), unidade: match[3] ? match[3].toUpperCase() : 'UN', precoKG: parseFloat(match[4].replace(',', '.')) };
  }
  const fallback = text.match(/^(\d+)\s+(.+?)\s+([\d,.]+)$/);
  if (fallback) return { refInterna: fallback[1], rawName: fallback[2].trim(), unidade: 'UN', precoKG: parseFloat(fallback[3].replace(',', '.')) };
  return null;
}
EOF

cat << 'EOF' > src/analyzer.js
export function analisarCotas(novasQuotes, quotesAntigas) {
  const resultados = [];
  novasQuotes.forEach(nova => {
    const historicoItem = quotesAntigas.filter(q => q.refInterna === nova.refInterna);
    if (historicoItem.length === 0) { resultados.push({ ...nova, classificacao: 'NOVO', variacao: 0, precoAnterior: null }); return; }
    const ultimoPreco = historicoItem[historicoItem.length - 1].precoKG;
    const precoAtual = nova.precoKG;
    if (!precoAtual || precoAtual === 0) { resultados.push({ ...nova, classificacao: 'PENDENTE', variacao: 0, precoAnterior: ultimoPreco }); return; }
    let variacao = 0; let classificacao = 'SEM ALTERAÇÃO';
    if (ultimoPreco > 0) {
      variacao = ((precoAtual - ultimoPreco) / ultimoPreco) * 100;
      if (variacao > 0.01) classificacao = 'AUMENTOU'; else if (variacao < -0.01) classificacao = 'DIMINUIU';
    }
    resultados.push({ ...nova, classificacao, variacao: variacao.toFixed(2), precoAnterior: ultimoPreco });
  });
  return resultados;
}
EOF

cat << 'EOF' > src/main.js
import './style.css';
import { extrairDadosPdf } from './pdf-parser.js';
import { state, saveState, registrarImportacao, registrarDistribuidora, registrarProdutoAuto } from './state.js';
import { analisarCotas } from './analyzer.js';

// ==========================================
// LÓGICA DE AUTENTICAÇÃO (JAVA BACKEND)
// ==========================================
const authScreen = document.getElementById('auth-screen');
const mainApp = document.getElementById('main-app');
const loginForm = document.getElementById('login-form');
const registerForm = document.getElementById('register-form');
const authStatus = document.getElementById('auth-status');
const tabLogin = document.getElementById('tab-login');
const tabRegister = document.getElementById('tab-register');
const btnLogout = document.getElementById('btn-logout');

// Verifica se já está logado ao abrir a página
if (localStorage.getItem('jwt_token')) {
  authScreen.style.display = 'none';
  mainApp.style.display = 'flex';
} else {
  authScreen.style.display = 'flex';
  mainApp.style.display = 'none';
}

// Alternar abas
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

// LOGIN -> Bate no Java
loginForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  authStatus.innerHTML = '<span style="color: var(--primary);">Autenticando no servidor Java...</span>';
  
  try {
    const res = await fetch('http://localhost:8080/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ 
        email: document.getElementById('login-email').value,
        senha: document.getElementById('login-senha').value
      })
    });

    if (!res.ok) throw new Error('Credenciais inválidas');
    
    const data = await res.json();
    localStorage.setItem('jwt_token', data.token);
    window.location.reload(); // Recarrega para entrar no app
  } catch (err) {
    authStatus.innerHTML = '<span style="color: var(--danger);">❌ ' + err.message + '</span>';
  }
});

// REGISTRO -> Bate no Java
registerForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  authStatus.innerHTML = '<span style="color: var(--primary);">Cadastrando no servidor Java...</span>';
  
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
    // Faz login automático após cadastrar
    document.getElementById('login-email').value = document.getElementById('reg-email').value;
    document.getElementById('login-senha').value = document.getElementById('reg-senha').value;
    loginForm.dispatchEvent(new Event('submit'));
    
  } catch (err) {
    authStatus.innerHTML = '<span style="color: var(--danger);">❌ ' + err.message + '</span>';
  }
});

// Logout
btnLogout.addEventListener('click', () => {
  localStorage.removeItem('jwt_token');
  window.location.reload();
});


// ==========================================
// LÓGICA DO MERCADOSMART (PDF E CATÁLOGO)
// ==========================================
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
      uploadStatus.innerHTML = "<p style='color: var(--danger); font-weight: bold; text-align: center;'>⚠️ Este arquivo já foi importado anteriormente.</p>";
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

  uploadStatus.innerHTML = "<p style='color: var(--primary); text-align: center;'>⏳ Processando e vinculando dados...</p>";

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
  uploadStatus.innerHTML = "<p style='color: var(--danger); text-align: center;'>❌ Importação cancelada pelo usuário.</p>";
  fileInput.value = ""; 
});

function getImagemProduto(produtoId) {
  if (!produtoId) return null;
  const prod = state.products.find(p => p.id === produtoId);
  return prod && prod.imageUrl ? prod.imageUrl : null;
}

function renderHistory() {
  if (state.quotes.length === 0) return;
  quotesList.innerHTML = state.quotes.map(q => {
    const imgUrl = getImagemProduto(q.produtoInternoId);
    const imgHtml = imgUrl ? "<img src='" + imgUrl + "' class='item-img'>" : "<div class='item-img-placeholder'>📦</div>";
    return "<div class='quote-item'>" + imgHtml + "<div class='item-info'><strong>" + q.rawName + "</strong> (Ref: " + q.refInterna + ")<br><small style='color: var(--text-muted);'>" + q.fornecedor + " | " + q.unidade + " | <span style='color: var(--success)'>" + q.matchStatus + "</span></small></div><div class='price'>R$ " + (q.precoKG?.toFixed(2) || '0.00') + "</div></div>";
  }).reverse().join('');
}

function renderAnalysis(analisados) {
  if (!analisados || analisados.length === 0) return;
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
  if (state.products.length === 0) {
    catalogManagerList.innerHTML = '<p class="empty-msg">Nenhum produto no catálogo ainda.</p>';
    return;
  }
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
EOF

echo "✅ Frontend V3 (Com Login Java Integrado) instaurado com sucesso!"

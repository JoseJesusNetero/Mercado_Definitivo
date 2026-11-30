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

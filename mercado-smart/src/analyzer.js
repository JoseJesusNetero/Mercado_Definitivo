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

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

// Procura textos do jogo que faltam em Traducao/textos.csv: `node tools/conferir_traducao.mjs`.
// O código é escrito em inglês (a origem da tabela). Acha os textos com espaço ou acento; um texto de uma palavra
// precisa ser conferido à mão. Também avisa se um parâmetro ({n}) não é igual na origem e na tradução.
import fs from "fs";
import path from "path";

const LIST = "Traducao/textos.csv";
const SKIP = /DevTools|[\\/]Life[\\/]|Animations|Places[\\/]|StudUI|ChatTag/;
const IGNORE_LINE = /^\s*--|warn\(|error\(|print\(|assert\(|GetService|rbxasset|\.Name = |FindFirstChild|WaitForChild|:Kick\(/;
// Raridades, modificadores e qualidades: são códigos, e shared/Label dá o nome deles.
const CODES = new Set(
	[...fs.readFileSync("src/shared/Label.luau", "utf8").matchAll(/\["([^"]+)"\] =/g)].map((match) => match[1])
);

function readRows(text) {
	const rows = [];
	let row = [""];
	let quoted = false;
	for (let i = 0; i < text.length; i++) {
		const char = text[i];
		if (quoted && char === '"' && text[i + 1] === '"') {
			row[row.length - 1] += '"';
			i++;
		} else if (char === '"') quoted = !quoted;
		else if (char === "," && !quoted) row.push("");
		else if (char === "\n" && !quoted) {
			rows.push(row);
			row = [""];
		} else if (char !== "\r") row[row.length - 1] += char;
	}
	return rows.slice(1);
}

// Todo espaço variável vira o mesmo sinal, tenha o nome que tiver.
const shape = (text) => text.replaceAll("\\n", "\n").replace(/\{[^}]*\}/g, "{}").trim();
const parameters = (text) => (text.match(/\{\w+/g) ?? []).sort().join();

function* files(folder) {
	for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
		const full = path.join(folder, entry.name);
		if (entry.isDirectory()) yield* files(full);
		else if (full.endsWith(".luau") && !SKIP.test(full)) yield full;
	}
}

const rows = readRows(fs.readFileSync(LIST, "utf8"));
const known = new Set(rows.map((row) => shape(row[1])));
if (known.size !== rows.length) console.log("Há origens repetidas na lista");
for (const [, source, , , translated] of rows) {
	// O arquivo guarda a quebra de linha de um jeito e o jogo de outro: o Roblox nunca acha o texto.
	if (/\n/.test(source)) console.log(`Origem com quebra de linha: ${source}`);
	if (!source || !translated || parameters(source) !== parameters(translated)) console.log(`Linha errada: ${source}`);
}

// "{x} starts in {y}" também vale se a lista tem "Eclipse starts in {time}".
function isCovered(text) {
	const parts = shape(text)
		.split("{}")
		.map((part) => part.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
	const pattern = new RegExp(`^${parts.join("[^]+?")}$`);
	return parts.length > 1 && [...known].some((source) => pattern.test(source));
}

let missing = 0;
for (const file of files("src")) {
	fs.readFileSync(file, "utf8").split(/\r?\n/).forEach((line, index) => {
		if (IGNORE_LINE.test(line)) return;
		for (const match of line.replace(/\s--\s.*$/, "").matchAll(/"((?:[^"\\]|\\.)*)"|`((?:[^`\\]|\\.)*)`/g)) {
			const text = match[1] ?? match[2];
			const words = text.replace(/\{[^}]*\}/g, "");
			if (CODES.has(text) || !/[a-zà-ú]{2}/i.test(words) || !/[À-ú]| /.test(words.trim())) continue;
			if (known.has(shape(text)) || isCovered(text)) continue;
			missing += 1;
			console.log(`${file.replaceAll("\\", "/")}:${index + 1}  ${text}`);
		}
	});
}
console.log(`${known.size} frases na lista, ${missing} textos para conferir`);

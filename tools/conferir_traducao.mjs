// Procura textos do jogo que faltam em Traducao/textos.csv: `node tools/conferir_traducao.mjs`.
// Acha só os que têm acento ou espaço; um texto de uma palavra sem acento precisa ser conferido à mão.
import fs from "fs";
import path from "path";

const LIST = "Traducao/textos.csv";
const SKIP = /DevTools|Cheat|[\\/]Life[\\/]|Animations|Places[\\/]|StudUI|ChatTag/;
const IGNORE_LINE = /^\s*--|warn\(|error\(|print\(|assert\(|GetService|rbxasset|\.Name = |FindFirstChild|WaitForChild|:Kick\(/;

function readSources(text) {
	const sources = [];
	for (const row of text.matchAll(/^,("(?:[^"]|"")*"|[^,\n]*),,,/gm)) {
		const raw = row[1];
		sources.push(raw.startsWith('"') ? raw.slice(1, -1).replaceAll('""', '"') : raw);
	}
	return sources;
}

// Todo espaço variável vira o mesmo sinal, tenha o nome que tiver.
const shape = (text) => text.replaceAll("\\n", "\n").replace(/\{[^}]*\}/g, "{}").trim();

function* files(folder) {
	for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
		const full = path.join(folder, entry.name);
		if (entry.isDirectory()) yield* files(full);
		else if (full.endsWith(".luau") && !SKIP.test(full)) yield full;
	}
}

const known = new Set(readSources(fs.readFileSync(LIST, "utf8")).map(shape));
// "{x} começa em {y}" também vale se a lista tem "Eclipse começa em {time}".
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
			if (!/[a-zà-ú]{2}/i.test(words) || !/[À-ú]| /.test(words.trim())) continue;
			if (known.has(shape(text)) || isCovered(text)) continue;
			missing += 1;
			console.log(`${file.replaceAll("\\", "/")}:${index + 1}  ${text}`);
		}
	});
}
console.log(`${known.size} frases na lista, ${missing} textos para conferir`);

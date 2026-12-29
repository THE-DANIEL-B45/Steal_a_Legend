// Desenha os anéis da loja de amuletos (AmuletConfig) em build/amuletos: a_<id>.png, e folha.png com todos, para aprovar.
// O Blender modela e fotografa (tools/desenhar_amuletos.py); o Chrome põe o contorno, o clarão e os brilhos.
// Uso: node tools/desenhar_amuletos.mjs [treadmill1 money5 ...]   Com --contorno, só refaz a segunda parte.
// Depois, subir com o OK do dono e pôr os ids em AmuletConfig.
import { execFile } from "node:child_process";
import { existsSync, mkdirSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { promisify } from "node:util";

const CHROME = process.env.CHROME ?? "C:/Program Files/Google/Chrome/Application/chrome.exe";
const BLENDER = process.env.BLENDER ?? "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe";
const OUT = resolve("build/amuletos");
const SIZE = 512, INK = "#17122a";
const KINDS = ["treadmill", "money", "diamonds", "hatch"];
const GLOW = { treadmill: "#ffae2b", money: "#5dff7a", diamonds: "#4fd2ff", hatch: "#ff7ad9" };
const names = process.argv.slice(2).filter((name) => !name.startsWith("--"));
const all = KINDS.flatMap((kind) => [1, 2, 3, 4, 5].map((level) => `${kind}${level}`));
const list = names.length ? names : all;
const run = promisify(execFile);
mkdirSync(OUT, { recursive: true });

if (!process.argv.includes("--contorno")) {
	// Dois Blenders ao mesmo tempo, cada um com metade.
	const parts = [list.filter((_, i) => i % 2 === 0), list.filter((_, i) => i % 2 === 1)].filter((part) => part.length);
	await Promise.all(parts.map((part) => run(BLENDER, ["-b", "--factory-startup", "--python-exit-code", "1", "--python", resolve("tools/desenhar_amuletos.py"), "--", OUT, ...part], { maxBuffer: 1e8 })));
}

const sparkle = (x, y, r, color) => `<path transform="translate(${x} ${y})" d="M0 ${-r}C${r * 0.12} ${-r * 0.12} ${r * 0.12} ${-r * 0.12} ${r} 0C${r * 0.12} ${r * 0.12} ${r * 0.12} ${r * 0.12} 0 ${r}C${-r * 0.12} ${r * 0.12} ${-r * 0.12} ${r * 0.12} ${-r} 0C${-r * 0.12} ${-r * 0.12} ${-r * 0.12} ${-r * 0.12} 0 ${-r}Z" fill="#fff" stroke="${color}" stroke-width="3" paint-order="stroke"/>`;
const SPARKLES = [[318, 78, 30], [150, 150, 20], [402, 196, 24], [90, 250, 18], [440, 92, 20]];
const page = (name) => {
	const level = Number(name.at(-1)), color = GLOW[name.slice(0, -1)];
	const glow = level < 3 ? "" : `<circle cx="256" cy="${level === 5 ? 200 : 180}" r="${110 + level * 18}" fill="url(#light)"/>`;
	return `<!doctype html><style>*{margin:0}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${SIZE}" height="${SIZE}"><defs>
	<radialGradient id="light"><stop offset="0" stop-color="${level === 5 ? "#b05cff" : color}" stop-opacity="${0.25 + level * 0.1}"/><stop offset="1" stop-color="${color}" stop-opacity="0"/></radialGradient>
	<filter id="sticker" x="-10%" y="-10%" width="120%" height="120%"><feMorphology in="SourceAlpha" operator="dilate" radius="4" result="fat"/><feGaussianBlur in="fat" stdDeviation=".8" result="smooth"/><feComponentTransfer in="smooth" result="edge"><feFuncA type="linear" slope="3" intercept="-.8"/></feComponentTransfer><feFlood flood-color="${INK}"/><feComposite in2="edge" operator="in" result="ink"/><feColorMatrix in="SourceGraphic" type="saturate" values="1.15" result="art"/><feMerge><feMergeNode in="ink"/><feMergeNode in="art"/></feMerge></filter></defs>
	${glow}<image href="3d_${name}.png" x="8" y="8" width="${SIZE - 16}" height="${SIZE - 16}" filter="url(#sticker)"/>${SPARKLES.slice(0, level).map(([x, y, r]) => sparkle(x, y, r, color)).join("")}</svg>`;
};
const shoot = (file, png, w, h, worker, clear = true) => run(CHROME, ["--headless", `--user-data-dir=${join(tmpdir(), `desenhar_loja_${worker}`)}`, "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", ...(clear ? ["--default-background-color=00000000"] : []), `--window-size=${w},${h}`, `--screenshot=${png}`, pathToFileURL(file).href]);
const waiting = [...list];
await Promise.all([0, 1, 2, 3].map(async (worker) => {
	for (let name = waiting.shift(); name; name = waiting.shift()) {
		writeFileSync(`${OUT}/${name}.html`, page(name));
		await shoot(`${OUT}/${name}.html`, `${OUT}/a_${name}.png`, SIZE, SIZE, worker);
	}
}));
const THEMES = ["#4fbf5a", "#8d48e0", "#e2473f", "linear-gradient(135deg,#ff6ad0,#7a3cff,#2fb8ff)", "#0b0618"];
writeFileSync(`${OUT}/folha.html`, `<!doctype html><style>body{margin:16px;background:#22253a;display:grid;grid-template-columns:repeat(5,250px);gap:12px}div{height:250px;border-radius:14px}img{width:250px;height:250px}</style>${all.map((name) => `<div style="background:${THEMES[name.at(-1) - 1]}">${existsSync(`${OUT}/a_${name}.png`) ? `<img src="a_${name}.png">` : ""}</div>`).join("")}`);
await shoot(`${OUT}/folha.html`, `${OUT}/folha.png`, 1330, 1068, 0, false);
console.log(`${list.length} imagens em ${OUT}`);

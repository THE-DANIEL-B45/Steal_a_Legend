// Desenha as imagens da roleta de qualidade (client/UI/QualityReel) em build/roleta/*.png.
// Uso: node tools/desenhar_roleta.mjs   (precisa do Chrome). Depois, subir os PNG e trocar os ids em HatchShowConfig.
import { execFileSync } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

const CHROME = process.env.CHROME ?? "C:/Program Files/Google/Chrome/Application/chrome.exe";
const OUT = resolve("build/roleta");
const W = 1000, H = 240;

let seed = 7;
const random = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const between = (a, b) => a + (b - a) * random();

// Estrela de quatro pontas, com brilho em volta.
const sparkle = (x, y, r, color = "#fff", opacity = 1) =>
	`<g opacity="${opacity}"><circle cx="${x}" cy="${y}" r="${r * 0.6}" fill="${color}" opacity=".6" filter="url(#${r > 60 ? "blur" : "soft"})"/>
	<path d="M${x} ${y - r}Q${x + r * 0.12} ${y - r * 0.12} ${x + r * 0.72} ${y}Q${x + r * 0.12} ${y + r * 0.12} ${x} ${y + r}Q${x - r * 0.12} ${y + r * 0.12} ${x - r * 0.72} ${y}Q${x - r * 0.12} ${y - r * 0.12} ${x} ${y - r}Z" fill="${color}"/></g>`;
const dots = (count, color) => Array.from({ length: count }, () =>
	`<circle cx="${between(20, W - 20)}" cy="${between(14, H - 14)}" r="${between(1.5, 4)}" fill="${color}" opacity="${between(0.4, 0.95)}"/>`).join("");
const gradient = (id, stops, vertical = true) =>
	`<linearGradient id="${id}" x1="0" y1="0" x2="${vertical ? 0 : 1}" y2="${vertical ? 1 : 0}">${stops.map(([o, c, a = 1]) => `<stop offset="${o}" stop-color="${c}" stop-opacity="${a}"/>`).join("")}</linearGradient>`;
// O mesmo desenho dos dois lados.
const mirror = (content) => `${content}<g transform="translate(${W} 0) scale(-1 1)">${content}</g>`;
const rays = (x, y, count, color, opacity) => `<g fill="${color}" opacity="${opacity}">${Array.from({ length: count }, (_, i) => {
	const a = (i / count) * Math.PI * 2, w = Math.PI / count / 1.6;
	return `<path d="M${x} ${y}L${x + 900 * Math.cos(a - w)} ${y + 900 * Math.sin(a - w)}L${x + 900 * Math.cos(a + w)} ${y + 900 * Math.sin(a + w)}Z"/>`;
}).join("")}</g>`;

function cloud(x, y, s, fill, shade) {
	const balls = [[-95, 10, 46], [-45, -22, 58], [22, -40, 68], [85, -8, 54], [135, 22, 40]];
	const draw = (dy, color) => balls.map(([bx, by, r]) => `<circle cx="${bx}" cy="${by + dy}" r="${r}" fill="${color}"/>`).join("") + `<rect x="-135" y="${10 + dy}" width="310" height="140" rx="40" fill="${color}"/>`;
	return `<g transform="translate(${x} ${y}) scale(${s})">${draw(0, fill)}<g transform="translate(8 26) scale(.93)">${draw(0, shade)}</g></g>`;
}

function column(x, top, s, broken) {
	const flutes = [14, 32, 50].map((fx) => `<rect x="${fx}" y="34" width="8" height="260" rx="4" fill="#7d849c" opacity=".55"/>`).join("");
	const cap = broken ? `<path d="M4 40L20 14L38 30L54 6L72 34V60H4Z" fill="#dfe3ee"/>`
		: `<rect x="-14" y="-6" width="104" height="20" rx="4" fill="#f4f6fb"/><rect x="-4" y="14" width="84" height="16" rx="6" fill="#bcc3d6"/>`;
	return `<g transform="translate(${x} ${top}) scale(${s})"><rect x="4" y="30" width="68" height="280" fill="url(#stone)"/>${flutes}${cap}</g>`;
}

function laurel(x, y, s, rotation, leaf, light) {
	let out = `<path d="M0 0Q70 -26 150 -8T300 -46" stroke="#8a4a08" stroke-width="7" fill="none" stroke-linecap="round"/>`;
	for (let i = 0; i < 8; i++) {
		const lx = 18 + i * 36, ly = -8 - Math.sin(i / 2.2) * 12 - i * 2.4, size = 1 - i * 0.055;
		for (const side of [-1, 1]) {
			out += `<g transform="translate(${lx} ${ly}) rotate(${side * 46 - 8}) scale(${size})"><path d="M0 0Q28 -26 72 0Q28 26 0 0Z" fill="${side < 0 ? light : leaf}"/><path d="M6 0H58" stroke="#fff" stroke-opacity=".45" stroke-width="3"/></g>`;
		}
	}
	return `<g transform="translate(${x} ${y}) rotate(${rotation}) scale(${s})">${out}</g>`;
}

// Asa aberta: três camadas de penas, as compridas por trás.
function wing(x, y, s) {
	let out = "";
	const rows = [[8, 205, "#fff3bf"], [7, 142, "#fffbe6"], [6, 88, "#ffffff"]];
	rows.forEach(([count, length, color], row) => {
		for (let i = 0; i < count; i++) {
			const t = i / (count - 1), size = length * (0.62 + 0.38 * Math.sin(0.5 + t * 1.75));
			out += `<g transform="translate(${-t * 34} ${-t * 50}) rotate(${-188 + t * 84})"><path d="M0 -13Q${size * 0.55} -21 ${size - 12} -13Q${size + 8} 0 ${size - 16} 11Q${size * 0.5} 17 0 13Z" fill="${color}" stroke="#d68200" stroke-width="3.5"/></g>`;
		}
	});
	out += `<path d="M16 22Q-12 -8 -30 -62Q-14 -84 4 -64Q30 -20 34 14Q30 32 16 22Z" fill="#fff" stroke="#d68200" stroke-width="3.5"/>`;
	return `<g transform="translate(${x} ${y}) scale(${s})">${out}</g>`;
}

function crystal(x, y, s, rotation) {
	return `<g transform="translate(${x} ${y}) rotate(${rotation}) scale(${s})"><path d="M0 -120L34 -78V60H-34V-78Z" fill="#ff9be6"/><path d="M0 -120L34 -78V60H8V-70Z" fill="#c43bff"/><path d="M0 -120L-34 -78V60H-14V-72Z" fill="#ffe3fb"/><path d="M0 -120L34 -78L8 -70L-14 -72L-34 -78Z" fill="#fff" opacity=".8"/></g>`;
}

const meander = (y, color, opacity) => `<path d="${Array.from({ length: 21 }, (_, i) => `M${i * 50} ${y}v-26h34v17h-17v-8`).join("")}" fill="none" stroke="${color}" stroke-width="6" opacity="${opacity}"/>`;

// Cada faixa deixa o centro livre para o nome.
const strips = {
	normal: { edge: "#eef1f8", art: () => `<defs>${gradient("bg", [[0, "#aab2c8"], [0.55, "#7f88a3"], [1, "#565e7a"]])}${gradient("stone", [[0, "#e9ecf5"], [1, "#a0a8bf"]])}</defs>
		<rect width="${W}" height="${H}" fill="url(#bg)"/><path d="M0 170Q250 110 500 165T1000 150V240H0Z" fill="#4b536e" opacity=".5"/>
		${mirror(column(34, 58, 0.9, false) + column(138, 96, 0.78, true) + `<path d="M218 240l16-34 34-8 22 20 10 22Z" fill="#c3cadb"/><path d="M234 206l34-8 8 20-24 6Z" fill="#edf0f7"/>`)}
		${meander(232, "#dfe4f2", 0.35)}${sparkle(250, 62, 22, "#fff", 0.75)}${sparkle(770, 84, 16, "#fff", 0.6)}` },
	bom: { edge: "#ffe7ae", art: () => `<defs>${gradient("bg", [[0, "#ffb52e"], [0.6, "#ff8a1f"], [1, "#e2560c"]])}</defs>
		<rect width="${W}" height="${H}" fill="url(#bg)"/>${rays(500, 260, 26, "#ffe28a", 0.32)}<circle cx="500" cy="262" r="170" fill="#fff0a8" opacity=".55" filter="url(#blur)"/>
		<path d="M0 206Q180 150 360 208T720 200T1000 190V240H0Z" fill="#b83c08" opacity=".45"/>
		${mirror(laurel(14, 214, 1, -14, "#4f9d1c", "#a5dc3c") + laurel(4, 74, 0.62, -6, "#5dab22", "#b9e650") + sparkle(296, 60, 26, "#fffbe0"))}${dots(22, "#fff3b8")}` },
	otimo: { edge: "#d6fff8", art: () => `<defs>${gradient("bg", [[0, "#0aa6c4"], [0.55, "#22cfc6"], [1, "#8af5dc"]])}</defs>
		<rect width="${W}" height="${H}" fill="url(#bg)"/><g fill="#fff" opacity=".16"><path d="M160 0h90L110 240H20Z"/><path d="M470 0h150L480 240H330Z"/><path d="M840 0h60L760 240H700Z"/></g>
		${mirror(cloud(70, 196, 0.98, "#ffffff", "#c9f7f3") + cloud(268, 236, 0.6, "#f2fffd", "#a9ece6") + sparkle(196, 76, 42) + sparkle(276, 130, 22) + sparkle(82, 50, 24) + sparkle(330, 50, 15))}${dots(26, "#fff")}` },
	perfeito: { edge: "#fffbd0", art: () => `<defs>${gradient("bg", [[0, "#ffe13b"], [0.55, "#ffbe0a"], [1, "#ee8a00"]])}</defs>
		<rect width="${W}" height="${H}" fill="url(#bg)"/>${rays(500, 120, 30, "#fffbd0", 0.42)}<ellipse cx="500" cy="120" rx="330" ry="110" fill="#fff6a8" opacity=".55" filter="url(#blur)"/>
		${mirror(`<path d="M0 226Q210 232 330 120" stroke="#fff" stroke-opacity=".75" stroke-width="6" fill="none"/>` + wing(262, 172, 0.92) + sparkle(296, 60, 36) + sparkle(330, 190, 20) + sparkle(40, 40, 24))}${dots(30, "#fffde0")}` },
	imaculado: { edge: "#ffe4fb", art: () => `<defs>${gradient("bg", [[0, "#4a14a8"], [0.45, "#b41fc4"], [1, "#ff4fa5"]])}</defs>
		<rect width="${W}" height="${H}" fill="url(#bg)"/>
		<g filter="url(#blur)"><ellipse cx="250" cy="60" rx="240" ry="50" fill="#5a7bff" opacity=".75"/><ellipse cx="760" cy="170" rx="260" ry="50" fill="#ffb3e6" opacity=".7"/><ellipse cx="520" cy="110" rx="180" ry="56" fill="#ff6fe0" opacity=".6"/></g>
		${rays(500, 120, 22, "#ffd9fb", 0.16)}
		${mirror(`<path d="M0 60Q170 20 340 150" stroke="#9ff4ff" stroke-width="7" stroke-opacity=".8" fill="none"/><path d="M0 84Q170 44 330 168" stroke="#ffe27a" stroke-width="5" stroke-opacity=".8" fill="none"/>`
			+ crystal(158, 210, 0.85, 24) + crystal(44, 206, 0.9, -16) + crystal(100, 200, 1.28, 3) + sparkle(100, 52, 46) + sparkle(238, 74, 32, "#ffe9a8") + sparkle(306, 196, 26, "#aef6ff") + sparkle(30, 38, 20))}${dots(46, "#fff")}` },
};

const filters = `<filter id="soft" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="9"/></filter><filter id="blur" x="-50%" y="-100%" width="200%" height="300%"><feGaussianBlur stdDeviation="28"/></filter>`;
const svg = (w, h, body) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><defs>${filters}</defs>${body}</svg>`;

const images = {};
for (const [name, { edge, art }] of Object.entries(strips)) {
	images[name] = [W, H, svg(W, H, `${art()}
		<rect width="${W}" height="70" fill="#fff" opacity=".13"/><rect x="5" y="5" width="${W - 10}" height="${H - 10}" fill="none" stroke="${edge}" stroke-opacity=".85" stroke-width="10"/>`)];
}
// Anel de luz e brilho: brancos, o jogo pinta.
images.anel = [1000, 1000, svg(1000, 1000, `<g fill="none" stroke="#fff"><circle cx="500" cy="500" r="400" stroke-width="80" opacity=".5" filter="url(#blur)"/><circle cx="500" cy="500" r="400" stroke-width="58" opacity=".75"/><circle cx="500" cy="500" r="424" stroke-width="10"/><circle cx="500" cy="500" r="356" stroke-width="12" opacity=".6"/></g>`)];
images.brilho = [256, 256, svg(256, 256, sparkle(128, 128, 118))];
// Seta dourada, apontando para a direita, com duas faces.
images.seta = [256, 256, svg(256, 256, `<path d="M52 34L216 128L52 222Z" fill="#1c1a2c" stroke="#1c1a2c" stroke-width="40" stroke-linejoin="round"/><path d="M52 34L216 128L52 222Z" fill="#ffd21f" stroke="#ffd21f" stroke-width="12" stroke-linejoin="round"/><path d="M48 128H220L52 226Z" fill="#f29a00"/><path d="M62 52L176 118H62Z" fill="#fff29a"/>`)];

mkdirSync(OUT, { recursive: true });
for (const [name, [w, h, body]] of Object.entries(images)) {
	const page = `${OUT}/${name}.html`;
	writeFileSync(page, `<!doctype html><style>*{margin:0}svg{display:block}</style>${body}`);
	execFileSync(CHROME, ["--headless", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000", `--window-size=${w},${h}`, `--screenshot=${OUT}/${name}.png`, pathToFileURL(page).href], { stdio: "ignore" });
}
const sheet = `${OUT}/folha.html`;
writeFileSync(sheet, `<style>body{margin:16px;background:#1a1e30;width:1040px}img{display:block;margin:8px 0}</style>${Object.keys(strips).map((n) => `<img src="${n}.png">`).join("")}<div style="display:flex;background:#456">${["anel", "brilho", "seta"].map((n) => `<img src="${n}.png" height="240">`).join("")}</div>`);
execFileSync(CHROME, ["--headless", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--window-size=1072,1540", `--screenshot=${OUT}/folha.png`, pathToFileURL(sheet).href], { stdio: "ignore" });

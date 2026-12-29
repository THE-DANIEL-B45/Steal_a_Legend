// Desenha os rastros (TrailConfig) em build/rastros:
//   p_<nome>.png: as partículas, em folhas de 2 x 2 (4 quadros de animação ou 4 variações);
//   c_<id>.png: a imagem do cartão da loja, com o boneco padrão correndo; folha.png: tudo junto, para aprovar.
// Uso: node tools/desenhar_rastros.mjs   (precisa do Chrome). Depois, subir com o OK do dono e pôr os ids em TrailConfig.
import { execFile } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { promisify } from "node:util";

const CHROME = process.env.CHROME ?? "C:/Program Files/Google/Chrome/Application/chrome.exe";
const OUT = resolve("build/rastros");
const CELL = 256, W = 640, H = 426;

const path = (d, fill, extra = "") => `<path d="${d}" fill="${fill}" ${extra}/>`;
const at = (x, y, s, r, body) => `<g transform="translate(${x} ${y}) rotate(${r}) scale(${s})">${body}</g>`;
const circle = (x, y, r, fill, extra = "") => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${extra}/>`;
const star = (points, outer, inner, turn = -90) => `M${Array.from({ length: points * 2 }, (_, i) => {
	const a = ((turn + (i * 180) / points) * Math.PI) / 180, r = i % 2 ? inner : outer;
	return `${(r * Math.cos(a)).toFixed(1)} ${(r * Math.sin(a)).toFixed(1)}`;
}).join("L")}Z`;
const line = (d, color, width) => `<path d="${d}" fill="none" stroke="${color}" stroke-width="${width}" stroke-linecap="round" stroke-linejoin="round"/>`;

const feather = (light, middle, dark) => path("M-6 104C-64 58 -66 -40 14 -106C64 -50 56 44 8 86Z", middle) + path("M-6 104C-64 58 -66 -40 14 -106C10 -40 4 40 -6 104Z", light) +
	path("M56 -10L30 -2L52 14Z M-52 18L-26 16L-46 40Z", dark) + line("M14 -100C10 -40 2 40 -12 108", dark, 7);
const flame = (sway, tall, colors) => path(`M0 104C-66 104 -82 50 -62 8C-54 -10 -40 -16 -40 -44C-20 -34 -14 -20 -12 -4C-4 -40 ${sway} -66 ${sway * 1.4} ${-tall}C${40 + sway} -58 76 -18 72 34C70 78 44 104 0 104Z`, colors[0]) +
	path(`M0 100C-44 100 -52 60 -38 34C-30 40 -24 44 -20 48C-14 14 ${sway * 0.6} -4 ${sway} ${-tall * 0.45}C${26 + sway * 0.5} -10 50 22 46 50C44 82 28 100 0 100Z`, colors[1]) +
	path(`M0 98C-24 98 -28 74 -16 58C-8 46 ${sway * 0.3} 38 ${sway * 0.5} 20C16 40 28 56 26 72C24 88 14 98 0 98Z`, colors[2]);
const flames = (colors) => [[-14, 104], [16, 92], [6, 108], [-20, 90]].map(([sway, tall]) => flame(sway, tall, colors));
const bubble = (r, main, light, dark) => circle(0, 0, r, main, `fill-opacity=".5"`) + `<circle r="${r - 5}" fill="none" stroke="${light}" stroke-width="11"/>` +
	line(`M${-r * 0.1} ${r * 0.72}A${r * 0.72} ${r * 0.72} 0 0 0 ${r * 0.7} ${r * 0.14}`, dark, 9) + `<ellipse cx="${-r * 0.36}" cy="${-r * 0.4}" rx="${r * 0.24}" ry="${r * 0.15}" transform="rotate(-40 ${-r * 0.36} ${-r * 0.4})" fill="#fff"/>`;
const heart = (light, main, dark) => path("M0 92C-120 10 -100 -84 -44 -84C-18 -84 -4 -66 0 -52C4 -66 18 -84 44 -84C100 -84 120 10 0 92Z", main) + path("M0 92C70 44 98 -4 90 -44C64 24 20 50 -30 68Z", dark) + `<ellipse cx="-46" cy="-44" rx="24" ry="15" transform="rotate(-38 -46 -44)" fill="${light}"/>`;
const petal = (light, main) => path("M-10 96C-90 30 -72 -62 -18 -92C-10 -74 0 -70 14 -88C78 -50 84 40 -10 96Z", main) + path("M-10 96C-90 30 -72 -62 -18 -92C-30 -20 -20 50 -10 96Z", light);
const leaf = (light, dark) => path("M0 106C-78 60 -74 -30 0 -106C74 -30 78 60 0 106Z", light) + path("M0 106C78 60 74 -30 0 -106Z", dark) + line("M0 -70V104M0 -20L-32 -44M0 24L-38 0M0 -20L32 -44M0 24L38 0", "#f3ffb8", 6);
const flake = (kind) => {
	const arm = [line("M0 0V-100M0 -62L-26 -88M0 -62L26 -88M0 -34L-20 -54M0 -34L20 -54", "#fff", 14), line("M0 0V-96M0 -48L-30 -74M0 -48L30 -74", "#fff", 17), line("M0 0V-78", "#fff", 14) + path("M0 -106L18 -82L0 -58L-18 -82Z", "#fff"), line("M0 0V-98M-18 -84H18M-24 -56H24", "#fff", 14)][kind];
	return [0, 60, 120, 180, 240, 300].map((r) => at(0, 0, 1, r, arm)).join("") + path(star(6, 28, 24), ["#8fdcff", "#b9ecff", "#8fdcff", "#b9ecff"][kind]);
};
const bolt = (kind) => {
	const shapes = ["M26 -108L-58 14L-8 14L-34 108L62 -26L10 -26L48 -108Z", "M-20 -108L-46 0L-8 -6L-26 104L56 -30L12 -22L44 -108Z", "M50 -104L-40 -20L2 -14L-52 50L-20 50L-62 104L48 26L14 20L64 -34L24 -40Z", "M10 -106L-52 30L-4 22L-14 106L52 -34L6 -22L30 -106Z"];
	return path(shapes[kind], "#ffd21f") + `<g transform="scale(.62) translate(-6 -8)">${path(shapes[kind], "#fffbd2")}</g>`;
};
// Morcego de frente: `lift` é a altura da ponta das asas.
const bat = (lift) => {
	const wing = path(`M14 -6C44 ${-34 + lift * 0.4} 76 ${lift - 26} 112 ${lift}C104 ${lift * 0.7 + 22} 100 ${lift * 0.6 + 34} 94 ${lift * 0.5 + 46}C84 ${lift * 0.4 + 26} 72 ${lift * 0.3 + 30} 64 ${lift * 0.25 + 48}C54 ${lift * 0.2 + 28} 40 34 32 44C26 36 18 34 10 36Z`, "#8a48e0") + line(`M18 0C50 ${-22 + lift * 0.4} 80 ${lift - 12} 106 ${lift + 2}`, "#cda2ff", 8);
	return wing + `<g transform="scale(-1 1)">${wing}</g>` + path("M-30 -22L-34 -62L-10 -42H10L34 -62L30 -22C40 20 24 56 0 60C-24 56 -40 20 -30 -22Z", "#5c2aa8") + path("M-10 -40H10L18 -30C10 4 -10 4 -18 -30Z", "#7a42cf") + circle(-13, -10, 10, "#ff4d6d") + circle(13, -10, 10, "#ff4d6d") + circle(-15, -13, 4, "#fff") + circle(11, -13, 4, "#fff") + path("M-12 12H-2L-7 26ZM2 12H12L7 26Z", "#fff");
};
const scarab = () => { const leg = line("M44 -20L84 -40L92 -62M50 14H96M42 46L80 66L84 92", "#7b3f00", 12);
	return leg + `<g transform="scale(-1 1)">${leg}</g>` + `<ellipse cy="22" rx="56" ry="72" fill="#1fb7a6"/>` + path("M0 -50C32 -50 56 -18 56 22C56 62 32 94 0 94Z", "#0f7f86") + path("M-52 -18C-52 -70 52 -70 52 -18Q0 -36 -52 -18Z", "#ffc93a") + circle(0, -66, 26, "#f2a21a") + line("M0 -26V92", "#ffe58a", 8) + `<ellipse cx="-28" cy="10" rx="9" ry="22" fill="#a9fff0"/>`; };
const ankh = () => `<ellipse cy="-52" rx="34" ry="44" fill="none" stroke="#ffc93a" stroke-width="24"/>` + path("M-13 -12H13L20 104H-20ZM-70 -6L-12 4V24L-70 34ZM70 -6L12 4V24L70 34Z", "#ffc93a") + line("M-4 24V94M-58 14H-14", "#fff0a8", 7);
const skull = () => path("M0 -84C62 -84 84 -42 80 0C78 30 58 40 50 48V82H-50V48C-58 40 -78 30 -80 0C-84 -42 -62 -84 0 -84Z", "#d6ff6a") + path("M80 0C78 30 58 40 50 48V82H14C50 40 60 -20 30 -78C70 -66 84 -36 80 0Z", "#8edb2c") + circle(-32, 0, 21, "#2d0f4d") + circle(32, 0, 21, "#2d0f4d") + path("M0 20L12 42H-12Z", "#2d0f4d") + line("M-18 60V80M0 60V80M18 60V80", "#2d0f4d", 8);
const drop = (light, main, dark) => path("M0 -104C30 -48 66 -8 66 36C66 76 36 100 0 100C-36 100 -66 76 -66 36C-66 -8 -30 -48 0 -104Z", main) + path("M66 36C66 76 36 100 0 100C-14 100 -28 96 -38 88C20 82 52 44 48 -14C60 2 66 18 66 36Z", dark) + `<ellipse cx="-28" cy="30" rx="13" ry="26" transform="rotate(14 -28 30)" fill="${light}"/>`;
const plump = (color, dark) => `<g stroke-linejoin="round" stroke-width="22">${path(star(5, 92, 48), color, `stroke="${color}"`)}</g>` + path("M0 0L55 78L22 62L0 48L-58 76L-46 14Z", dark, `opacity=".45"`) + `<ellipse cx="-20" cy="-34" rx="11" ry="22" transform="rotate(24 -20 -34)" fill="#fff"/>`;
const moon = () => path("M30 -100C-50 -96 -98 -40 -92 22C-86 78 -30 112 34 96C-16 74 -40 34 -34 -14C-30 -54 -6 -84 30 -100Z", "#ffe98a") + path("M34 96C-16 74 -40 34 -34 -14C-66 40 -40 92 34 96Z", "#ffc44a") + circle(-62, 14, 9, "#e8a838") + circle(-46, 50, 7, "#e8a838") + path(star(4, 40, 12), "#fff", `transform="translate(48 -8)"`);
const planet = () => circle(0, 0, 62, "#c46bff") + path("M50 -36C70 10 40 62 -10 61C30 40 50 4 50 -36Z", "#7c35d8") + line("M-48 -18Q0 0 52 -24", "#eac2ff", 9) + `<ellipse rx="104" ry="26" transform="rotate(-18)" fill="none" stroke="#7de3ff" stroke-width="14" pathLength="100" stroke-dasharray="62 38" stroke-dashoffset="-2" />`;
const crystal = (light, main, dark) => path("M0 -108L46 -40L30 92L-34 92L-48 -34Z", main) + path("M0 -108L46 -40L30 92L4 92L12 -28Z", dark) + path("M0 -108L-48 -34L-24 -20L12 -28Z", light) + path("M-30 0L-18 4L-20 66L-28 62Z", "#fff", `opacity=".8"`);
const rune = (d, color) => `<rect x="-62" y="-92" width="124" height="184" rx="30" fill="#3a4a7a"/><rect x="-62" y="-92" width="96" height="184" rx="30" fill="#5670ab"/>` + line(d, color, 17);
const coin = (width) => `<ellipse cx="${width > 90 ? 0 : 12}" rx="${width}" ry="96" fill="#d97c00"/><ellipse rx="${width}" ry="96" fill="#ffc526"/><ellipse rx="${width * 0.74}" ry="72" fill="#ffe36b"/>` + (width > 30 ? `<g transform="scale(${width / 96} 1)">${path("M12 -50L-30 8L-4 8L-16 50L32 -12L6 -12L24 -50Z", "#e88a00")}</g>` : "");
const gem = (a, b, c, d) => path("M-92 -28L-50 -76H50L92 -28L0 92Z", b) + path("M-92 -28L-50 -76L-34 -28ZM50 -76L34 -28H-34L0 -76Z", a) + path("M92 -28L34 -28L0 92Z", d) + path("M-92 -28H-34L0 92Z", c);
const crown = () => path("M-92 72L-102 -48L-48 4L0 -82L48 4L102 -48L92 72Z", "#ffc526") + path("M92 72L102 -48L48 4L56 72Z", "#f29000") + path("M-92 72L-102 -48L-48 4L-40 72Z", "#ffe98a") + circle(0, 34, 18, "#ff3d7f") + circle(-102, -54, 15, "#58d9ff") + circle(102, -54, 15, "#58d9ff") + circle(0, -88, 17, "#ff5fa8");

// `ink`: cor do contorno. Em TrailConfig, `fps` diz quais folhas são animação; nas outras cada partícula fica com um quadro.
const FIRE = ["#ff4a1c", "#ff9d1c", "#fff07a"];
const sheets = {
	pena: ["#5d7fa8", [["#fff", "#e3f1fb", "#9cc4e0"], ["#f4fbff", "#cfe8f8", "#8bb9da"], ["#fff", "#dbeeff", "#93b8e6"], ["#fff", "#eef6fb", "#a9c7d8"]].map((c, i) => at(0, 0, 0.94, [20, -30, 60, -70][i], feather(...c)))],
	folha: ["#14522a", [["#a8ec4e", "#4db33a"], ["#6fd84b", "#26913d"], ["#d8ea4a", "#8fbf2a"], ["#ffc34a", "#e5802a"]].map((c) => leaf(...c))],
	bolha: ["#0b4fa8", [92, 66, 80, 50].map((r) => bubble(r, "#6fdcff", "#d8f8ff", "#2f9df0"))],
	chama: ["#7a1206", flames(FIRE)],
	coracao: ["#8a0f4a", [heart("#ffe0ee", "#ff4f93", "#d41d6c"), petal("#ffb3d1", "#ff6fa8"), heart("#fff", "#ff8fc0", "#f0559a"), petal("#ff8a9f", "#e8335f")]],
	deserto: ["#5a2c00", [scarab(), ankh(), `<g>${path("M0 -96L104 76H-104Z", "#ffd36b")}${path("M0 -96L104 76H26Z", "#d98f2e")}${line("M-66 34H12M-40 -8H4", "#e8ae48", 8)}</g>`, scarab()]],
	floco: ["#2a78d6", [0, 1, 2, 3].map(flake)],
	veneno: ["#1c4a08", [skull(), drop("#f4ffb0", "#9be82e", "#4ea616"), bubble(76, "#a8f03a", "#e6ff9a", "#58a818"), drop("#f0c8ff", "#a04dff", "#6420b8")]],
	raio: ["#1f4fc4", [0, 1, 2, 3].map(bolt)],
	morcego: ["#160630", [-58, -14, 44, -14].map(bat)],
	estrela: ["#3b2a78", [["#ff5a66", "#c01f4a"], ["#ffd93a", "#f09a10"], ["#58e07a", "#1f9c58"], ["#5ab4ff", "#2766d8"]].map((c) => plump(...c))],
	noite: ["#1b1050", [moon(), path(star(4, 100, 26), "#fff6c0") + path(star(4, 50, 18, -45), "#ffe07a"), planet(), path(star(5, 92, 40), "#dcd2ff") + path("M0 0L54 75L0 40L-54 75Z", "#a894ff")]],
	fenix: ["#7a1206", [at(0, 0, 0.94, 20, feather("#fff3a0", "#ffb52e", "#f0401c")), flame(-14, 104, FIRE), at(0, 0, 0.94, -40, feather("#ffd06a", "#ff7a2e", "#b81a1a")), flame(16, 92, ["#ff7a1c", "#ffc93a", "#fffbd0"])]],
	aurora: ["#101a50", [crystal("#d8fff0", "#3df0b0", "#12a58c"), rune("M-22 -54V54M-22 -54L20 -28L-22 0L24 28L-22 54", "#6dffc8"), crystal("#f3d8ff", "#b36bff", "#6a2fd0"), rune("M-28 56V-54L28 -4M28 56V-54L-28 -4", "#8fe4ff")]],
	moeda: ["#6b3300", [96, 60, 16, 60].map(coin)],
	tesouro: ["#2a0f58", [crown(), gem("#d8fbff", "#6fd6ff", "#35b0ff", "#2272ea"), path(star(4, 104, 28), "#fff") + path(star(4, 56, 20, -45), "#ffe07a"), gem("#ffe0f4", "#ff86c8", "#ff4fa0", "#c01f80")]],
};

const inks = Object.entries(sheets).map(([name, [ink]]) => `<filter id="ink_${name}" x="-30%" y="-30%" width="160%" height="160%"><feMorphology in="SourceAlpha" operator="dilate" radius="6" result="fat"/><feGaussianBlur in="fat" stdDeviation="1" result="smooth"/><feComponentTransfer in="smooth" result="edge"><feFuncA type="linear" slope="3" intercept="-.8"/></feComponentTransfer><feFlood flood-color="${ink}"/><feComposite in2="edge" operator="in" result="line"/><feMerge><feMergeNode in="line"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`).join("");
const defs = `<defs>${inks}<filter id="soft" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="14"/></filter><filter id="wide" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="26"/></filter></defs>`;
const sprite = (name, frame, x, y, s, r = 0) => at(x, y, s, r, `<g filter="url(#ink_${name})">${sheets[name][1][frame]}</g>`);

const images = {};
for (const name of Object.keys(sheets)) {
	images[`p_${name}`] = [CELL * 2, CELL * 2, [0, 1, 2, 3].map((i) => sprite(name, i, CELL * (0.5 + (i % 2)), CELL * (0.5 + Math.floor(i / 2)), 0.93)).join("")];
}
// Bola de luz: branca, o jogo pinta.
images.p_bola = [256, 256, `<defs><radialGradient id="ball"><stop offset="0" stop-color="#fff"/><stop offset=".45" stop-color="#fff" stop-opacity=".82"/><stop offset=".75" stop-color="#fff" stop-opacity=".3"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs><circle cx="128" cy="128" r="126" fill="url(#ball)"/>`];

// O boneco padrão do Roblox correndo para a direita, um pouco virado para a câmera.
function runner() {
	const INK = "#1c1a33";
	const box = (w, h, fill, side, depth = 13) => `<rect x="${-w / 2}" y="0" width="${w}" height="${h}" rx="7" fill="${fill}"/><path d="M${w / 2 - depth} 0H${w / 2 - 7}Q${w / 2} 0 ${w / 2} 7V${h - 7}Q${w / 2} ${h} ${w / 2 - 7} ${h}H${w / 2 - depth}Z" fill="${side}"/>`;
	const skin = ["#ffd23a", "#e8a81a"], back = ["#dba21c", "#c08a12"];
	return `<filter id="body" x="-20%" y="-20%" width="140%" height="140%"><feMorphology in="SourceAlpha" operator="dilate" radius="5" result="fat"/><feFlood flood-color="${INK}"/><feComposite in2="fat" operator="in" result="line"/><feMerge><feMergeNode in="line"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
		<g transform="rotate(9)">` +
		[at(18, -46, 1, -68, box(38, 88, ...back)), at(-14, 42, 1, 62, box(42, 92, "#4b8f2a", "#3c7622")), at(20, 42, 1, -50, box(42, 92, "#7ccf43", "#58a82c")), at(0, -54, 1, 0, box(92, 100, "#2f86e8", "#1f62bd", 18)), at(-20, -46, 1, 58, box(40, 88, ...skin)),
			at(4, -128, 1, 0, `<rect x="-38" y="0" width="76" height="72" rx="20" fill="${skin[0]}"/><path d="M18 0Q38 0 38 20V52Q38 72 18 72Q28 60 28 36T18 0Z" fill="${skin[1]}"/><ellipse cx="-4" cy="28" rx="5" ry="9" fill="${INK}"/><ellipse cx="20" cy="28" rx="5" ry="9" fill="${INK}"/><path d="M-10 44Q8 62 26 44" fill="none" stroke="${INK}" stroke-width="6" stroke-linecap="round"/>`)]
			.map((piece) => `<g filter="url(#body)">${piece}</g>`).join("") + "</g>";
}

let seed = 1;
const random = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
// A mesma ideia do jogo: a bola de luz no corpo, a cauda que afina e as partículas espalhadas.
const cards = {
	zefiro: ["pena", ["#ffffff", "#a9dcf5"], "#3f7fb8"], driade: ["folha", ["#c8ff6a", "#2fa84a"], "#1c6b45"], poseidon: ["bolha", ["#8df0ff", "#1f78ea"], "#123f94"],
	hefesto: ["chama", ["#ffd84a", "#ff5a1c"], "#7a2418"], afrodite: ["coracao", ["#ffd0e6", "#ff4f98"], "#8a2468"], egito: ["deserto", ["#ffeaa0", "#dd9c3a"], "#8a5420"],
	niflheim: ["floco", ["#ffffff", "#78c4ff"], "#2450a8"], hidra: ["veneno", ["#d0ff4a", "#4cb82a"], "#3c1a66"], zeus: ["raio", ["#fff48a", "#4a90ff"], "#20307e"],
	hades: ["morcego", ["#b050ff", "#3a1078"], "#1e0f3e"], iris: ["estrela", ["#ff4a5a", "#ff9a28", "#ffe83a", "#48d85a", "#3a96ff", "#b050ff"], "#3d3a86"], nix: ["noite", ["#8a7cff", "#c848dc"], "#171048"],
	fenix: ["fenix", ["#fff48a", "#ff9a1c", "#ff3a3c"], "#74172c"], aurora: ["aurora", ["#2af09a", "#28a4ff", "#9a40ff"], "#101c52"], olimpo: ["moeda", ["#fff2a0", "#ffb81c"], "#96500f"],
	deuses: ["tesouro", ["#ffd02a", "#ff4298", "#9238ff", "#1cacff", "#2ceb98"], "#331068"],
};
const animated = ["chama", "morcego", "moeda"];
const upright = ["chama", "morcego", "raio", "veneno", "moeda", "deserto", "tesouro"];
Object.entries(cards).forEach(([id, [name, colors, back]], index) => {
	seed = 1000 + index * 77;
	const body = [470, 224], tail = [];
	const stripes = colors.length > 3;
	for (let i = 0; i < (stripes ? colors.length : 1); i++) {
		const n = stripes ? colors.length : 1, top = -84 + (168 / n) * i, bottom = top + 168 / n;
		tail.push(path(`M${body[0]} ${body[1] + top}C330 ${body[1] + top} 200 ${body[1] + top * 0.75 + 34} 20 ${body[1] + top * 0.3 + 8}L20 ${body[1] + bottom * 0.3 + 8}C200 ${body[1] + bottom * 0.75 + 34} 330 ${body[1] + bottom} ${body[0]} ${body[1] + bottom}Z`, stripes ? colors[i] : `url(#tail)`));
	}
	const bits = Array.from({ length: 9 }, (_, i) => {
		const t = (i + 0.5) / 9, x = 375 - t * 335, y = body[1] + 14 + [-88, 74, -8, 104, -100, 34, -52, 84, -4][i] * (1 - t * 0.25) + (random() - 0.5) * 14;
		return sprite(name, (i + (animated.includes(name) ? 0 : index)) % 4, x, y, 0.44 - t * 0.17, upright.includes(name) ? (random() - 0.5) * 36 : random() * 360);
	}).reverse().join("");
	images[`c_${id}`] = [W, H, `<defs><radialGradient id="bg" cx="72%" cy="50%" r="85%"><stop offset="0" stop-color="${back}"/><stop offset="0" stop-color="${back}"/><stop offset="1" stop-color="#0d0b24"/></radialGradient>
		<linearGradient id="tail" gradientUnits="userSpaceOnUse" x1="${body[0]}" y1="0" x2="20" y2="0">${colors.map((c, i) => `<stop offset="${i / (colors.length - 1)}" stop-color="${c}"/>`).join("")}</linearGradient>
		<linearGradient id="fade" x1="1" y1="0" x2="0" y2="0"><stop offset=".2" stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity=".12"/></linearGradient><mask id="mask"><rect width="${W}" height="${H}" fill="url(#fade)"/></mask></defs>
		<rect width="${W}" height="${H}" fill="url(#bg)"/>
		${Array.from({ length: 6 }, (_, i) => line(`M${30 + random() * 260} ${40 + i * 68}h${60 + random() * 90}`, "#fff", 5)).join("").replaceAll("fill=\"none\"", "fill=\"none\" opacity=\".14\"")}
		<g mask="url(#mask)"><g filter="url(#wide)" opacity=".8">${tail.join("")}</g>${tail.join("")}</g>
		${circle(...body, 128, colors[0], `filter="url(#wide)" opacity=".85"`)}${circle(...body, 104, colors[0], `filter="url(#soft)"`)}${circle(body[0], body[1], 74, "#fff", `filter="url(#soft)" opacity=".55"`)}
		${bits}${at(body[0], body[1] + 4, 1.16, 0, runner())}${sprite(name, animated.includes(name) ? 1 : (index + 1) % 4, 372, 346, 0.4, 8)}`];
});

// Cada Chrome precisa do seu perfil para rodar junto com os outros.
const AT_ONCE = 4;
const run = promisify(execFile);
const shoot = (page, png, w, h, worker = 0) => run(CHROME, ["--headless", `--user-data-dir=${join(tmpdir(), `desenhar_rastros_${worker}`)}`, "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--default-background-color=00000000", `--window-size=${w},${h}`, `--screenshot=${png}`, pathToFileURL(page).href]);
mkdirSync(OUT, { recursive: true });
const waiting = Object.entries(images);
async function work(worker) {
	for (let entry = waiting.shift(); entry; entry = waiting.shift()) {
		const [name, [w, h, body]] = entry;
		const page = `${OUT}/${name}.html`;
		writeFileSync(page, `<!doctype html><meta charset="utf-8"><style>*{margin:0}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}">${defs}${body}</svg>`);
		await shoot(page, `${OUT}/${name}.png`, w, h, worker);
	}
}
await Promise.all(Array.from({ length: AT_ONCE }, (_, worker) => work(worker)));
const row = (prefix, css) => Object.keys(images).filter((n) => n.startsWith(prefix)).map((n) => `<img src="${n}.png" style="${css}">`).join("");
writeFileSync(`${OUT}/folha.html`, `<!doctype html><style>body{margin:16px;background:#2b3050;width:1360px}img{margin:5px;border-radius:12px}</style>${row("c_", "width:328px")}<br>${row("p_", "width:148px;background:#5d7a99")}`);
await shoot(`${OUT}/folha.html`, `${OUT}/folha.png`, 1392, 1290);
console.log(`${Object.keys(images).length} imagens em ${OUT}`);

// Desenha a imagem de cada passe e produto de Robux (StoreConfig) em build/loja/<chave>.png, e build/loja/folha.png com todas.
// Uso: node tools/desenhar_loja.mjs   (precisa do Chrome). Depois, subir cada PNG no item dele, com o OK do dono.
// O Roblox corta a imagem em círculo: tudo o que importa fica a menos de 240 do centro. Sem palavras: só números, "min" e "h".
import { execFile } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { promisify } from "node:util";

const CHROME = process.env.CHROME ?? "C:/Program Files/Google/Chrome/Application/chrome.exe";
const OUT = resolve("build/loja");
const SIZE = 512, C = SIZE / 2, INK = "#15122e";

const at = (x, y, s, r, body) => `<g transform="translate(${x} ${y}) rotate(${r}) scale(${s})">${body}</g>`;
// Contorno escuro em volta de tudo o que está dentro, como nos ícones do jogo.
const sticker = (body) => `<g filter="url(#sticker)">${body}</g>`;
const poly = (points, fill, extra = "") => `<polygon points="${points.map((p) => p.join(",")).join(" ")}" fill="${fill}" ${extra}/>`;
const path = (d, fill, extra = "") => `<path d="${d}" fill="${fill}" ${extra}/>`;

const sparkle = (x, y, r, color = "#fff") =>
	`<circle cx="${x}" cy="${y}" r="${r * 0.6}" fill="${color}" opacity=".55" filter="url(#soft)"/>` +
	path(`M${x} ${y - r}Q${x + r * 0.12} ${y - r * 0.12} ${x + r * 0.72} ${y}Q${x + r * 0.12} ${y + r * 0.12} ${x} ${y + r}Q${x - r * 0.12} ${y + r * 0.12} ${x - r * 0.72} ${y}Q${x - r * 0.12} ${y - r * 0.12} ${x} ${y - r}Z`, color);

const THEMES = {
	green: ["#d6ff7a", "#3fce57", "#0c7d4b"], blue: ["#b4f3ff", "#2fa4ff", "#1b3fc0"], purple: ["#f0c8ff", "#a04dff", "#4a1bb0"],
	orange: ["#fff19a", "#ffa21f", "#e0480c"], gold: ["#fffbd0", "#ffd02e", "#f08a00"], pink: ["#ffd9a8", "#ff4fa0", "#7b2be0"],
	red: ["#ffd3a0", "#ff5a55", "#b3154a"], teal: ["#d9ffe9", "#25cfae", "#0b6f86"], cosmic: ["#ffd0f4", "#d13be0", "#3a1a9c"],
};
function background(theme, center = [C, C - 20]) {
	const [light, middle, dark] = THEMES[theme];
	const rays = Array.from({ length: 16 }, (_, i) => {
		const a = (i / 16) * Math.PI * 2 + 0.1, w = Math.PI / 34;
		const end = (angle) => `${center[0] + 520 * Math.cos(angle)} ${center[1] + 520 * Math.sin(angle)}`;
		return `M${center}L${end(a - w)}L${end(a + w)}Z`;
	}).join("");
	return `<defs><radialGradient id="bg" cx="50%" cy="45%" r="70%"><stop offset="0" stop-color="${light}"/><stop offset=".45" stop-color="${middle}"/><stop offset="1" stop-color="${dark}"/></radialGradient></defs>
		<rect width="${SIZE}" height="${SIZE}" fill="url(#bg)"/><path d="${rays}" fill="#fff" opacity=".26"/>
		<circle cx="${center[0]}" cy="${center[1]}" r="150" fill="#fff" opacity=".42" filter="url(#blur)"/>
		<circle cx="${C}" cy="${C}" r="246" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="9"/>`;
}
const label = (text, y = 432, size = 84, color = ["#fffde0", "#ffd21f"]) => {
	const id = `t${color[1].slice(1)}`;
	const common = `x="${C}" y="${y}" text-anchor="middle" font-family="Montserrat Black, Segoe UI Black, Arial Black, sans-serif" font-weight="900" font-size="${size}"`;
	return `<defs><linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset=".2" stop-color="${color[0]}"/><stop offset=".85" stop-color="${color[1]}"/></linearGradient></defs>
		<text ${common} transform="translate(0 7)" fill="${INK}" stroke="${INK}" stroke-width="24" stroke-linejoin="round">${text}</text>
		<text ${common} fill="url(#${id})">${text}</text>`;
};

// Maço de notas visto de cima, de canto.
function bills(band = "#ffc928") {
	const p = (u, t, down = 0) => [-120 + u * 140 + t * 110, -10 - u * 70 + t * 65 + down];
	const sheet = (y) => `<path d="M${p(0, 0, y)}L${p(0, 1, y)}L${p(1, 1, y)}" fill="none" stroke="#0d5c2c" stroke-opacity=".45" stroke-width="4"/>`;
	const [x, y] = p(0.17, 0.5), [x2, y2] = p(0.83, 0.5);
	return poly([p(0, 0), p(1, 0), p(1, 1), p(0, 1)], "#7bee62") + poly([p(0, 0), p(0, 1), p(0, 1, 58), p(0, 0, 58)], "#2fb246") + poly([p(0, 1), p(1, 1), p(1, 1, 58), p(0, 1, 58)], "#1c8c3b") +
		poly([p(0.06, 0.08), p(0.94, 0.08), p(0.94, 0.92), p(0.06, 0.92)], "none", `stroke="#c9ffa8" stroke-width="5"`) + sheet(20) + sheet(39) +
		`<ellipse cx="${x}" cy="${y}" rx="15" ry="11" fill="#2fb246"/><ellipse cx="${x2}" cy="${y2}" rx="15" ry="11" fill="#2fb246"/>` +
		poly([p(0.34, 0), p(0.66, 0), p(0.66, 1), p(0.34, 1)], band) + poly([p(0.34, 1), p(0.66, 1), p(0.66, 1, 58), p(0.34, 1, 58)], "#e58a00") + poly([p(0.34, 0), p(0.42, 0), p(0.42, 1), p(0.34, 1)], "#fff0a0");
}
const diamond = () => {
	const l = [-118, -34], a = [-64, -92], b = [64, -92], r = [118, -34], m1 = [-46, -34], m2 = [46, -34], top = [0, -92], tip = [0, 112];
	return poly([l, a, m1], "#8fe9ff") + poly([a, top, m1], "#d8fbff") + poly([top, m2, m1], "#7ddcff") + poly([top, b, m2], "#b9f4ff") + poly([b, r, m2], "#4fbcff") +
		poly([l, m1, tip], "#45b4ff") + poly([m1, m2, tip], "#25c8ff") + poly([m2, r, tip], "#2272ea") + poly([[-36, -26], [-14, -26], [-4, 50]], "#fff", `opacity=".6"`);
};
// Tênis com a asa de Hermes.
const SHOES = { blue: ["#38a8ff", "#1e62d8"], red: ["#ff5a6b", "#c3164c"], gold: ["#ffc42e", "#ee7d00"] };
function shoe(color) {
	const [main, dark] = SHOES[color];
	const feather = (dx, dy, l, r, fill) => at(dx, dy, 1, r, path(`M0 0Q${-l * 0.35} -34 ${-l} -20Q${-l * 0.6} 22 0 18Z`, fill));
	return feather(-52, -10, 128, 38, "#dfe9ff") + feather(-48, 8, 112, 14, "#f3f7ff") + feather(-44, 26, 88, -10, "#fff") +
		path("M-104 -76Q-72 -58 -38 -84L-14 -98L48 -26Q100 -12 122 14Q134 30 130 48H-118Q-124 -10 -104 -76Z", main) + path("M-118 48Q-122 14 -114 -30Q-60 22 30 14Q90 10 126 24Q132 36 130 48Z", dark) +
		`<g stroke="#fff" stroke-width="13" stroke-linecap="round"><path d="M-2 -56L24 -76M20 -32L46 -52"/></g>` +
		path("M-124 44H132Q142 80 108 82H-108Q-134 80 -124 44Z", "#fff") + path("M-122 64H134Q130 82 108 82H-108Q-126 82 -122 64Z", "#b9c6e6") + path("M-92 -52Q-66 -42 -40 -58", "none", `stroke="#fff" stroke-opacity=".7" stroke-width="9" stroke-linecap="round"`);
}
const bolt = () => poly([[28, -140], [-92, 22], [-14, 22], [-44, 140], [96, -38], [16, -38], [66, -140]], "#ffb000") + poly([[28, -140], [-92, 22], [-54, 22], [58, -118], [66, -140]], "#fff29a") + poly([[-14, 22], [-44, 140], [96, -38], [62, -38]], "#ff7a00");
const balloon = (main, dark) => path("M-6 104Q26 140 -8 176T4 236", "none", `stroke="#fff" stroke-width="8" stroke-linecap="round"`) + poly([[-18, 116], [18, 116], [0, 92]], dark) +
	path("M0 -112C70 -112 96 -56 88 -6C78 54 34 98 0 100C-34 98 -78 54 -88 -6C-96 -56 -70 -112 0 -112Z", main) + path("M88 -6C78 54 34 98 0 100C-26 98 -56 72 -74 34C-10 66 62 40 88 -6Z", dark) + `<ellipse cx="-40" cy="-58" rx="18" ry="30" transform="rotate(28 -40 -58)" fill="#fff" opacity=".85"/>`;
const chest = () => path("M-128 -8Q-128 -96 -56 -96H56Q128 -96 128 -8Z", "#e8433f") + path("M-128 -8Q-128 -96 -56 -96H-40Q-104 -84 -100 -8Z", "#ff8a6a") + `<rect x="-128" y="-8" width="256" height="112" rx="10" fill="#b8243c"/>` +
	[-104, 74].map((x) => `<rect x="${x}" y="-92" width="30" height="196" fill="#ffc62b"/><rect x="${x}" y="-92" width="10" height="196" fill="#fff0a0"/>`).join("") + `<rect x="-132" y="-20" width="264" height="26" rx="6" fill="#ffc62b"/><rect x="-28" y="-34" width="56" height="62" rx="12" fill="#ffe26b"/><circle cx="0" cy="-8" r="10" fill="${INK}"/><rect x="-5" y="-6" width="10" height="22" fill="${INK}"/>`;
const crown = () => path("M-136 84L-150 -62L-72 6L0 -108L72 6L150 -62L136 84Z", "#ffc526") + path("M-136 84L-150 -62L-72 6L-50 84Z", "#ffe983") + path("M136 84L150 -62L72 6L84 84Z", "#f59300") + `<rect x="-140" y="66" width="280" height="46" rx="12" fill="#ffdf57"/>` +
	[[-150, -66, "#ff5fa8"], [0, -112, "#58d9ff"], [150, -66, "#ff5fa8"]].map(([x, y, c]) => `<circle cx="${x}" cy="${y}" r="21" fill="${c}"/><circle cx="${x - 6}" cy="${y - 7}" r="7" fill="#fff"/>`).join("") + poly([[0, 8], [26, 38], [0, 68], [-26, 38]], "#e8335f") + poly([[0, 8], [0, 68], [-26, 38]], "#ff86a4");
// Ovo rachando, com as setas de "mais rápido".
const egg = () => path("M0 -136C74 -136 112 -28 108 30C104 100 56 132 0 132C-56 132 -104 100 -108 30C-112 -28 -74 -136 0 -136Z", "#fff1cf") + path("M108 30C104 100 56 132 0 132C-46 132 -86 110 -101 66C-20 106 76 70 100 -26C107 -6 109 14 108 30Z", "#ffc583") +
	path("M-108 14L-72 -14L-44 20L-8 -20L26 18L60 -18L107 12", "none", `stroke="${INK}" stroke-width="13" stroke-linejoin="round"`) + path("M-44 20L-30 58M26 18L14 52", "none", `stroke="${INK}" stroke-width="10" stroke-linecap="round"`) + `<ellipse cx="-44" cy="-74" rx="16" ry="30" transform="rotate(28 -44 -74)" fill="#fff"/>`;
const chevrons = () => [0, 62].map((x) => poly([[x - 40, -58], [x - 4, -58], [x + 48, 0], [x - 4, 58], [x - 40, 58], [x + 10, 0]], "#b8ff3f") + poly([[x - 40, 58], [x - 4, 58], [x + 48, 0], [x + 10, 0]], "#46c22c")).join("");
const temple = () => poly([[0, -132], [150, -52], [-150, -52]], "#fff") + poly([[0, -106], [96, -62], [-96, -62]], "#b98cff") + `<rect x="-140" y="-54" width="280" height="26" fill="#ffd24a"/>` +
	[-112, -24, 64].map((x) => `<rect x="${x}" y="-30" width="48" height="116" fill="#f4f0ff"/><rect x="${x + 30}" y="-30" width="18" height="116" fill="#b9aee0"/><rect x="${x + 10}" y="-30" width="7" height="116" fill="#d6cdf4"/>`).join("") + `<rect x="-140" y="84" width="280" height="24" fill="#fff"/><rect x="-158" y="106" width="316" height="26" fill="#cfc4f2"/>`;
const magnet = () => path("M-104 96V-14A104 104 0 0 1 104 -14V96H44V-14A44 44 0 0 0 -44 -14V96Z", "#ff4455") + path("M44 96V-14A44 44 0 0 0 0 -58V-118A104 104 0 0 1 104 -14V96Z", "#c9143f") + path("M-88 40V-14A88 88 0 0 1 -30 -96", "none", `stroke="#ffb0a8" stroke-width="13" stroke-linecap="round"`) + `<rect x="-104" y="56" width="60" height="44" fill="#fff"/><rect x="44" y="56" width="60" height="44" fill="#cdd6ee"/>`;
// Cabeça do Cervo Celestial, de frente, com os chifres de cristal.
function deer() {
	const antler = `<g fill="none" stroke-linecap="round" stroke-linejoin="round"><path d="M34 -62Q58 -112 118 -124Q142 -132 142 -178M70 -104Q66 -142 88 -176M112 -124Q150 -122 172 -146" stroke="#17b95c" stroke-width="25"/><path d="M34 -66Q58 -114 116 -128M70 -108Q66 -142 88 -176" stroke="#9dffb0" stroke-width="9"/></g>`;
	const ear = path("M52 -40Q112 -66 134 -30Q104 6 58 -2Z", "#fff") + path("M70 -32Q104 -46 118 -28Q96 -10 70 -12Z", "#ffc1cf");
	const side = antler + ear;
	return side + `<g transform="scale(-1 1)">${side}</g>` + path("M0 -84C48 -84 70 -52 64 -8C58 34 44 56 40 88Q34 126 0 126Q-34 126 -40 88C-44 56 -58 34 -64 -8C-70 -52 -48 -84 0 -84Z", "#fff") + path("M64 -8C58 34 44 56 40 88Q34 126 0 126V104Q26 70 34 20Q42 -34 34 -74Q72 -54 64 -8Z", "#cfe0ee") +
		`<ellipse cx="0" cy="98" rx="21" ry="15" fill="${INK}"/><ellipse cx="-6" cy="93" rx="6" ry="4" fill="#fff"/>` + [-34, 34].map((x) => `<ellipse cx="${x}" cy="6" rx="12" ry="17" fill="${INK}"/><circle cx="${x - 3}" cy="-1" r="5" fill="#fff"/>`).join("") + poly([[0, -70], [15, -48], [0, -20], [-15, -48]], "#ffc928") + poly([[0, -70], [0, -20], [-15, -48]], "#fff0a0");
}
// Fênix Celestial de asas abertas.
function phoenix() {
	const wing = [["#ff9d1c", 1], ["#ffcf3a", 0.8], ["#fff7cf", 0.58]].map(([fill, s]) => at(24, 10, s, 0, path("M0 0Q50 -40 60 -128Q92 -112 96 -76Q124 -98 146 -92Q152 -58 134 -34Q160 -34 168 -18Q150 22 112 28Q124 38 122 50Q60 78 0 44Z", fill))).join("");
	const tail = [["#ff9d1c", 1], ["#ffe17a", 0.66]].map(([fill, s]) => at(0, 56, s, 0, path("M-24 0Q-70 58 -48 112Q-28 84 -16 80Q-14 124 0 146Q14 124 16 80Q28 84 48 112Q70 58 24 0Z", fill))).join("");
	return tail + wing + `<g transform="scale(-1 1)">${wing}</g>` + path("M0 -66C34 -66 48 -34 42 6C38 48 20 80 0 82C-20 80 -38 48 -42 6C-48 -34 -34 -66 0 -66Z", "#fffdf0") + path("M42 6C38 48 20 80 0 82Q22 30 16 -62Q48 -44 42 6Z", "#ffdf9a") +
		path("M-34 -62L-44 -112L-18 -88L0 -126L18 -88L44 -112L34 -62Z", "#ffc526") + path("M-34 -62L-44 -112L-18 -88L-14 -62Z", "#fff0a0") + `<circle cx="-16" cy="-30" r="8" fill="${INK}"/><circle cx="16" cy="-30" r="8" fill="${INK}"/>` + poly([[-13, -16], [13, -16], [0, 10]], "#ff8a00");
}
// Portal de região: arco com o caminho das lendas dentro.
const portal = () => path("M-128 118V-24A128 128 0 0 1 128 -24V118Z", "#8d96c4") + path("M-128 118V-24A128 128 0 0 1 -40 -145Q-96 -92 -98 -24V118Z", "#c9d1f2") + path("M-84 118V-22A84 84 0 0 1 84 -22V118Z", "#ffb02e") + path("M-84 118V-22A84 84 0 0 1 84 -22V8Q30 -34 0 10T-84 24Z", "#7a35d8") + `<circle cx="22" cy="-46" r="20" fill="#fff3a8"/>` + path("M-84 76L-40 26L-6 62L34 14L84 70V118H-84Z", "#24a56a") + poly([[0, -170], [24, -146], [0, -118], [-24, -146]], "#4fe0ff");

const confetti = (seed) => Array.from({ length: 34 }, () => {
	seed = (seed * 16807) % 2147483647;
	const a = (seed % 628) / 100, d = 150 + (seed % 83), colors = ["#ffe14a", "#5dff9b", "#62d5ff", "#ff7ac0", "#fff"];
	return `<rect x="-7" y="-11" width="14" height="22" rx="3" fill="${colors[seed % 5]}" transform="translate(${C + d * Math.cos(a)} ${C + d * Math.sin(a)}) rotate(${seed % 180})"/>`;
}).join("");
const glints = (...list) => list.map(([x, y, r]) => sparkle(x, y, r)).join("");

// Pilha que cresce com o pacote; a partir do 5º, com baú.
const PILES = [
	[[0, 0, 1.12]],
	[[-52, 30, 0.86], [46, -12, 0.96]],
	[[-78, 30, 0.76], [78, 30, 0.76], [0, -26, 0.98]],
	[[-86, -34, 0.68], [86, -34, 0.68], [-62, 46, 0.8], [66, 46, 0.8], [0, -8, 0.96]],
	[[-78, -30, 0.62], [78, -30, 0.62], [0, -56, 0.82]],
	[[-112, 8, 0.6], [112, 8, 0.6], [-72, -58, 0.66], [72, -58, 0.66], [0, -84, 0.9]],
];
function pile(draw, level) {
	const items = PILES[level - 1].map(([x, y, s]) => at(C + x, 206 + y, s, 0, sticker(draw()))).join("");
	return level > 4 ? items + at(C, 282, level > 5 ? 0.92 : 0.86, 0, sticker(chest())) : items;
}
const pack = (draw, theme, level, text) => background(level === 6 ? "gold" : theme) + pile(draw, level) + glints([96, 150, 26], [414, 132, 32], [120, 330, 18], [402, 316, 20]) + label(text, 442, 80);
const two = (y, size) => label("2x", y, size, ["#ffffff", "#8dff5a"]);

const images = {
	doubleMoney: background("teal") + at(120, 330, 0.62, -8, sticker(bills())) + at(396, 330, 0.62, 8, sticker(bills())) + at(C, 244, 0.88, 0, sticker(deer())) + glints([92, 206, 24], [424, 218, 28]) + two(452, 118),
	vip: background("red") + at(C, 224, 1.12, -6, sticker(crown())) + glints([92, 316, 24], [424, 300, 30], [330, 92, 22]) + label("VIP", 440, 116),
	fastHatch: background("orange") + at(200, 256, 1.1, -8, sticker(egg())) + at(342, 300, 0.96, 0, sticker(chevrons())) + glints([92, 128, 26], [388, 150, 34], [330, 92, 18]),
	extraSlots: background("purple") + at(C, 214, 1.08, 0, sticker(temple())) + glints([86, 300, 22], [430, 296, 26], [400, 108, 22]) + label("+2", 442, 124),
	autoCollect: background("blue") + at(C, 184, 1.02, 0, sticker(magnet())) + at(154, 356, 0.62, -8, sticker(bills())) + at(358, 360, 0.62, 8, sticker(diamond())) + glints([92, 150, 26], [424, 160, 30], [C, 318, 24], [C, 410, 18]),
	starter: background("cosmic") + at(C, 246, 1.06, 0, sticker(phoenix())) + glints([100, 376, 26], [410, 380, 30], [C + 110, 80, 22]),
	regionPack: background("green") + at(C, 210, 1, 0, sticker(portal())) + at(136, 372, 0.6, -6, sticker(bills())) + at(382, 366, 0.6, 8, sticker(diamond())) + at(C, 398, 0.68, 0, sticker(shoe("blue"))) + glints([104, 160, 26], [412, 176, 28]),
	boost10: background("orange") + at(C, 200, 1.08, 6, sticker(bolt())) + two(300, 150) + glints([110, 140, 26], [404, 150, 32]) + label("10 min", 420, 76),
	boost: background("red") + at(150, 210, 0.86, -8, sticker(bolt())) + at(366, 210, 0.86, 14, sticker(bolt())) + at(C, 190, 1.08, 4, sticker(bolt())) + two(300, 150) + glints([110, 110, 22], [410, 104, 28]) + label("30 min", 420, 76),
	velocidade10: background("purple") + at(C + 14, 216, 1.12, -10, sticker(shoe("blue"))) + glints([104, 130, 24], [404, 120, 30]) + label("10 min", 420, 80),
	velocidade30: background("purple") + at(206, 172, 0.84, -10, sticker(shoe("red"))) + at(304, 264, 0.96, -10, sticker(shoe("red"))) + glints([110, 290, 24], [410, 130, 30]) + label("30 min", 424, 80),
	velocidade70: background("gold") + at(168, 176, 0.74, -12, sticker(shoe("gold"))) + at(366, 176, 0.74, -8, sticker(shoe("gold"))) + at(C + 10, 262, 1, -10, sticker(shoe("gold"))) + glints([90, 300, 24], [420, 300, 28], [C, 84, 24]) + label("70 min", 430, 80),
};
const party = (text, list) => background("pink") + confetti(text.length * 911 + 7) + list.map(([x, y, s, r, main, dark]) => at(x, y, s, r, sticker(balloon(main, dark)))).join("") + two(306, 140) + glints([92, 250, 24], [424, 250, 28]) + label(text, 424, 78);
const PINK = ["#ff4f93", "#c31a6d"], GOLD = ["#ffd23a", "#f08c00"], SKY = ["#3fc1ff", "#1a6fe0"], LIME = ["#8dea45", "#36a52c"], VIOLET = ["#b56bff", "#6c26cf"];
images.party15 = party("15 min", [[188, 182, 0.9, -12, ...SKY], [326, 176, 0.94, 12, ...PINK]]);
images.party45 = party("45 min", [[122, 212, 0.68, -20, ...LIME], [390, 212, 0.68, 20, ...VIOLET], [188, 170, 0.82, -10, ...SKY], [326, 170, 0.82, 10, ...GOLD], [C, 160, 0.96, 0, ...PINK]]);
[["money5", "5 min"], ["money30", "30 min"], ["money70", "70 min"], ["money180", "3 h"], ["money420", "7 h"], ["money960", "16 h"]].forEach(([key, text], i) => (images[key] = pack(bills, "green", i + 1, text)));
[20, 120, 300, 750, 1700, 3800].forEach((amount, i) => (images[`diamonds${amount}`] = pack(diamond, "blue", i + 1, String(amount))));

const filters = `<filter id="soft" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="9"/></filter><filter id="blur" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="34"/></filter>
	<filter id="sticker" x="-20%" y="-20%" width="140%" height="150%"><feMorphology in="SourceAlpha" operator="dilate" radius="9" result="fat"/><feGaussianBlur in="fat" stdDeviation="1.2" result="smooth"/><feComponentTransfer in="smooth" result="edge"><feFuncA type="linear" slope="3" intercept="-.8"/></feComponentTransfer><feFlood flood-color="${INK}"/><feComposite in2="edge" operator="in" result="ink"/>
	<feOffset in="ink" dy="10" result="low"/><feComponentTransfer in="low" result="shadow"><feFuncA type="linear" slope=".35"/></feComponentTransfer><feMerge><feMergeNode in="shadow"/><feMergeNode in="ink"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`;

// Cada Chrome precisa do seu perfil para rodar junto com os outros.
const AT_ONCE = 4;
const run = promisify(execFile);
const shoot = (page, png, w, h, worker = 0) => run(CHROME, ["--headless", `--user-data-dir=${join(tmpdir(), `desenhar_loja_${worker}`)}`, "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", `--window-size=${w},${h}`, `--screenshot=${png}`, pathToFileURL(page).href]);
mkdirSync(OUT, { recursive: true });
const waiting = Object.entries(images);
async function work(worker) {
	for (let entry = waiting.shift(); entry; entry = waiting.shift()) {
		const [name, body] = entry;
		const page = `${OUT}/${name}.html`;
		writeFileSync(page, `<!doctype html><meta charset="utf-8"><style>*{margin:0}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${SIZE}" height="${SIZE}"><defs>${filters}</defs>${body}</svg>`);
		await shoot(page, `${OUT}/${name}.png`, SIZE, SIZE, worker);
	}
}
await Promise.all(Array.from({ length: AT_ONCE }, (_, worker) => work(worker)));
const sheet = `${OUT}/folha.html`;
writeFileSync(sheet, `<!doctype html><style>body{margin:20px;background:#22253a;display:grid;grid-template-columns:repeat(7,200px);gap:18px}img{width:200px;height:200px;border-radius:50%}</style>${Object.keys(images).map((n) => `<img src="${n}.png">`).join("")}`);
await shoot(sheet, `${OUT}/folha.png`, 1550, 910);
console.log(`${Object.keys(images).length} imagens em ${OUT}`);

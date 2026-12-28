// Desenha os cenários das regiões (Índice e Criaturas) e o ovo rachado em build/regioes/*.png.
// Uso: node tools/desenhar_regioes.mjs   (precisa do Chrome). Depois, subir os PNG e trocar os ids em RegionArtConfig e Icons.
import { execFileSync } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

const CHROME = process.env.CHROME ?? "C:/Program Files/Google/Chrome/Application/chrome.exe";
const OUT = resolve("build/regioes");
const W = 1200, H = 190;

let seed = 11;
const random = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const between = (a, b) => a + (b - a) * random();
const many = (count, draw) => Array.from({ length: count }, (_, i) => draw(i)).join("");
const sky = (...stops) => `<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">${stops.map((c, i) => `<stop offset="${i / (stops.length - 1)}" stop-color="${c}"/>`).join("")}</linearGradient></defs><rect width="${W}" height="${H}" fill="url(#sky)"/>`;
const at = (x, y, s, body, turn = 0) => `<g transform="translate(${x} ${y}) rotate(${turn}) scale(${s})">${body}</g>`;
const ball = (x, y, r, fill, extra = "") => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${extra}/>`;
const glow = (x, y, r, fill, opacity = 0.7) => ball(x, y, r, fill, `opacity="${opacity}" filter="url(#blur)"`);
const dots = (count, fill, low = 0, high = H) => many(count, () => ball(between(0, W), between(low, high), between(1, 3), fill, `opacity="${between(0.4, 1)}"`));
const rays = (x, y, fill, opacity, count = 24) => `<g fill="${fill}" opacity="${opacity}">${many(count, (i) => {
	const a = (i / count) * Math.PI * 2, w = Math.PI / count / 1.7, far = 1300;
	return `<path d="M${x} ${y}L${x + far * Math.cos(a - w)} ${y + far * Math.sin(a - w)}L${x + far * Math.cos(a + w)} ${y + far * Math.sin(a + w)}Z"/>`;
})}</g>`;
const hills = (y, height, step, fill) => {
	let d = `M0 ${H}V${y}`;
	for (let x = 0; x < W; x += step) d += `Q${x + step / 2} ${y - between(height * 0.5, height)} ${x + step} ${y}`;
	return `<path d="${d}V${H}Z" fill="${fill}"/>`;
};
const peaks = (y, height, step, fill, light, cap) => {
	let out = "";
	for (let x = -step / 2; x < W; x += step * 0.7) {
		const h = between(height * 0.6, height), top = y - h, c = x + step / 2;
		out += `<path d="M${x} ${H}L${x} ${y}L${c} ${top}L${x + step} ${y}V${H}Z" fill="${fill}"/><path d="M${c} ${top}L${x + step} ${y}V${H}H${c + step * 0.1}Z" fill="${light}"/>`;
		if (cap) out += `<path d="M${c} ${top}L${c + step * 0.17} ${top + h * 0.34}L${c + step * 0.06} ${top + h * 0.26}L${c - step * 0.03} ${top + h * 0.38}L${c - step * 0.1} ${top + h * 0.25}L${c - step * 0.17} ${top + h * 0.34}Z" fill="${cap}"/>`;
	}
	return out;
};

const tree = (leaf, light, trunk) => `<path d="M-9 0L-6 -60H6L10 0Z" fill="${trunk}"/>${ball(0, -92, 42, leaf)}${ball(-32, -72, 28, leaf)}${ball(32, -72, 28, leaf)}${ball(-8, -104, 24, light)}${ball(-34, -80, 14, light)}${ball(24, -84, 15, light)}`;
const mushroom = (cap, spot) => `<path d="M-9 0L-7 -30H7L9 0Z" fill="#fff3dc"/><path d="M-34 -26Q-30 -66 0 -66Q30 -66 34 -26Q0 -16 -34 -26Z" fill="${cap}"/>${ball(-14, -44, 6, spot)}${ball(8, -52, 7, spot)}${ball(20, -36, 5, spot)}`;
const column = (shaft, dark, trim, base) => `<rect x="-24" y="-12" width="48" height="12" fill="${base}"/><path d="M-13 -12L-17 -108H17L13 -12Z" fill="${shaft}"/><path d="M3 -12L5 -108H17L13 -12Z" fill="${dark}"/><rect x="-21" y="-118" width="42" height="10" rx="4" fill="${trim}"/><rect x="-26" y="-130" width="52" height="12" fill="${base}"/>`;
const palm = `<path d="M-6 0Q2 -50 -4 -96L6 -96Q12 -50 8 0Z" fill="#8a5228"/>${[-160, -125, -90, -55, -20].map((a) => `<g transform="translate(1 -96) rotate(${a})"><path d="M0 0Q30 -20 66 4Q30 6 0 6Z" fill="#2fa04a"/><path d="M0 0Q30 -20 66 4Q30 -6 0 0Z" fill="#62cc52"/></g>`).join("")}`;
const pine = (color, snow) => many(4, (i) => { const w = 44 - i * 9, y = -12 - i * 24; return `<path d="M${-w} ${y}L0 ${y - 44}L${w} ${y}Z" fill="${color}"/><path d="M${-w * 0.42} ${y - 25}L0 ${y - 44}L${w * 0.42} ${y - 25}L${w * 0.14} ${y - 20}L${-w * 0.12} ${y - 27}Z" fill="${snow}"/>`; }) + `<rect x="-5" y="-12" width="10" height="12" fill="#5b3a2c"/>`;
const coral = (color, light) => `<g stroke="${color}" stroke-width="13" stroke-linecap="round" fill="none"><path d="M0 4V-70M0 -24Q-28 -30 -30 -62M0 -38Q28 -42 30 -84M-29 -48Q-46 -52 -48 -74"/></g><g stroke="${light}" stroke-width="4" stroke-linecap="round" fill="none"><path d="M-3 0V-68M27 -56V-82M-32 -52V-62"/></g>`;
const fish = (body, fin) => `<path d="M-26 0Q0 -26 28 0Q0 26 -26 0Z" fill="${body}"/><path d="M-22 0L-46 -17V17Z" fill="${fin}"/><path d="M-4 -14Q6 -30 14 -10Z" fill="${fin}"/><path d="M4 -13Q-3 0 4 13" stroke="#fff" stroke-width="5" fill="none"/>${ball(17, -4, 3.5, "#182040")}`;
const torii = `<g fill="#e02c2c"><path d="M-56 0L-50 -112H-36L-40 0ZM56 0L50 -112H36L40 0Z"/><rect x="-62" y="-92" width="124" height="11"/></g><path d="M-86 -130Q0 -112 86 -130L80 -108Q0 -96 -80 -108Z" fill="#2a2f6b"/><path d="M-76 -112Q0 -100 76 -112L74 -102Q0 -90 -74 -102Z" fill="#ff4a3d"/><rect x="-9" y="-104" width="18" height="24" fill="#ffc83c"/>`;
const pagoda = many(3, (i) => { const w = 48 - i * 12, y = -i * 42; return `<rect x="${-w * 0.7}" y="${y - 30}" width="${w * 1.4}" height="30" fill="#c42a34"/><rect x="${-w * 0.5}" y="${y - 23}" width="${w}" height="13" fill="#ffc94a"/><path d="M${-w - 12} ${y - 26}Q${-w * 0.6} ${y - 34} ${-w * 0.5} ${y - 46}H${w * 0.5}Q${w * 0.6} ${y - 34} ${w + 12} ${y - 26}Z" fill="#2a2f6b"/>`; }) + `<rect x="-3" y="-152" width="6" height="24" fill="#ffc83c"/>`;
const crystal = (a, b, c) => `<path d="M0 -120L34 -78V20H-34V-78Z" fill="${a}"/><path d="M0 -120L34 -78V20H8V-70Z" fill="${b}"/><path d="M0 -120L-34 -78V20H-14V-72Z" fill="${c}"/>`;
const star = (x, y, r, fill = "#fff") => `<path d="M${x} ${y - r}Q${x} ${y} ${x + r} ${y}Q${x} ${y} ${x} ${y + r}Q${x} ${y} ${x - r} ${y}Q${x} ${y} ${x} ${y - r}Z" fill="${fill}"/>`;

const scenes = {
	1: () => sky("#58d2f0", "#a9f0c0", "#e9ffb0") + rays(600, 210, "#fffbd0", 0.35) + hills(130, 60, 170, "#7fd86a") + hills(152, 46, 120, "#4dbb52")
		+ [[60, 1.15], [178, 0.85], [292, 0.7], [470, 0.55], [640, 0.6], [790, 0.55], [930, 0.75], [1040, 0.9], [1150, 1.2]].map(([x, s], i) => at(x, 178, s, i % 3 == 1 ? tree("#e0429a", "#ff86c4", "#7a4628") : tree(i % 2 ? "#2f9e4a" : "#3fb648", "#8be04e", "#7a4628"))).join("")
		+ hills(182, 14, 90, "#2c8a3c") + at(236, 186, 0.8, mushroom("#e53a3a", "#fff")) + at(388, 188, 0.55, mushroom("#d8369a", "#ffd6f0")) + at(870, 188, 0.7, mushroom("#e53a3a", "#fff")) + at(985, 189, 0.5, mushroom("#28b8d8", "#dffaff"))
		+ dots(34, "#fffce0", 40),
	2: () => sky("#2f8fe8", "#8fd4ff", "#fff0c8") + glow(600, 60, 90, "#fff6c0", 0.8) + `<rect y="108" width="${W}" height="30" fill="#2470cc"/>` + many(24, () => `<rect x="${between(0, W)}" y="${between(112, 134)}" width="${between(14, 44)}" height="3" fill="#bfe8ff" opacity=".8"/>`)
		+ [[330, 126, 160, 64], [560, 138, 130, 52], [720, 130, 190, 60]].map(([x, y, w, h]) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="#f0dfb8"/><rect x="${x}" y="${y}" width="${w}" height="9" fill="#fff6de"/><rect x="${x + 16}" y="${y + 20}" width="${w - 32}" height="7" fill="#d2b684"/>`).join("")
		+ `<rect y="160" width="${W}" height="30" fill="#e6c98e"/><path d="${many(26, (i) => `M${i * 48 + 4} 184v-16h30v12h-16v-5`)}" stroke="#2456b8" stroke-width="5" fill="none"/>`
		+ [[44, 1.06], [152, 1.06], [252, 0.9], [946, 0.9], [1046, 1.06], [1156, 1.06]].map(([x, s]) => at(x, 170, s, column("#d8392f", "#a82420", "#f4b834", "#2456b8"))).join("")
		+ [100, 1100].map((x) => `<path d="M${x - 150} 12H${x + 150}V30H${x - 150}Z" fill="#fff6de"/><path d="M${x - 150} 28H${x + 150}V36H${x - 150}Z" fill="#f4b834"/>`).join("")
		+ [204, 996].map((x) => at(x, 172, 0.55, tree("#6f9c4a", "#a3c866", "#7a5233"))).join("")
		+ at(410, 126, 0.9, `<path d="M-34 0V-38Q-22 -30 -14 -10H14Q22 -30 34 -38V0Z" fill="#fff" stroke="#d2b684" stroke-width="4"/>`),
	3: () => sky("#2a0d24", "#7a1c22", "#ff7a1c") + glow(600, 180, 200, "#ffb030", 0.6) + peaks(150, 90, 260, "#4a2230", "#341726")
		+ [[140, 1.1], [1050, 1.15], [610, 0.6]].map(([x, s]) => at(x, 178, s, `<path d="M-150 10L-34 -140H34L150 10Z" fill="#3a1a28"/><path d="M4 -140H34L150 10H30Z" fill="#27101d"/><path d="M-34 -140Q0 -124 34 -140L20 -116L26 -60L8 -84L2 -20L-12 -92L-24 -70L-20 -116Z" fill="#ff8a14"/><path d="M-22 -138Q0 -128 22 -138L8 -110L2 -70L-8 -112Z" fill="#ffe066"/>`)).join("")
		+ [140, 1050].map((x) => glow(x, 14, 40, "#ff9a30", 0.9)).join("") + `<path d="M0 172Q150 158 300 172T600 172T900 172T1200 168V190H0Z" fill="#ff7a10"/><path d="M0 180Q150 168 300 181T600 180T900 181T1200 178V190H0Z" fill="#ffd042"/>`
		+ [[330, 1], [900, 0.9]].map(([x, s]) => at(x, 168, s, `<path d="M-40 6V-6H-14L-22 -30H-52Q-50 -50 -24 -50H50V-34Q30 -32 22 -14V-6H42V6Z" fill="#59607c"/><rect x="-24" y="-50" width="74" height="8" fill="#a3aeca"/>`)).join("")
		+ [420, 800].map((x) => at(x, 60, 1, `<g fill="none" stroke="#c07a30" stroke-width="9"><circle r="22"/>${many(8, (i) => `<path d="M0 -24V-36" transform="rotate(${i * 45})"/>`)}</g>`)).join("") + dots(60, "#ffc040"),
	4: () => sky("#7cf0ff", "#1fa8e0", "#10439c") + `<g fill="#fff" opacity=".2">${many(9, (i) => `<path d="M${i * 150 - 20} 0h${between(30, 70)}l-90 190h-${between(40, 80)}Z"/>`)}</g>` + hills(150, 60, 210, "#1a63bc")
		+ [[600, 0.95], [210, 0.6], [990, 0.6]].map(([x, s]) => at(x, 166, s, `<path d="M-110 -96L0 -140L110 -96Z" fill="#d8f2f6"/><path d="M-70 -100L0 -128L70 -100Z" fill="#2c74d8"/><rect x="-110" y="-96" width="220" height="13" fill="#f4c44c"/>${[-90, -46, -2, 42, 80].map((c) => `<rect x="${c - 6}" y="-83" width="20" height="78" fill="#e4f6f8"/><rect x="${c + 6}" y="-83" width="8" height="78" fill="#9cc8dc"/>`).join("")}<rect x="-122" y="-8" width="244" height="18" fill="#bfe2ec"/>`)).join("")
		+ hills(180, 18, 130, "#f0d696") + [[50, 1.35, "#ff5c68", "#ffa8ae"], [128, 0.9, "#ff9238", "#ffd09a"], [330, 0.7, "#de46be", "#ffa6ea"], [850, 0.75, "#ff9238", "#ffd09a"], [1075, 0.95, "#de46be", "#ffa6ea"], [1156, 1.35, "#ff5c68", "#ffa8ae"]].map(([x, s, a, b]) => at(x, 188, s, coral(a, b))).join("")
		+ [[390, 56, 0.8, "#ffb52e", "#ff7a1c"], [450, 96, 0.6, "#ffb52e", "#ff7a1c"], [790, 50, 0.9, "#ff5ea8", "#c42a86"], [880, 86, 0.55, "#ff5ea8", "#c42a86"]].map(([x, y, s, a, b]) => at(x, y, s, fish(a, b))).join("")
		+ many(36, () => ball(between(0, W), between(10, 170), between(3, 8), "none", `stroke="#e8fcff" stroke-width="2" opacity=".8"`)),
	5: () => sky("#0e1f5c", "#2f62c8", "#a8dcff") + dots(50, "#fff", 0, 80) + `<g filter="url(#soft)" fill="none" stroke-linecap="round"><path d="M-20 60Q200 -10 420 50T840 40T1220 30" stroke="#38f0b0" stroke-width="26" opacity=".75"/><path d="M-20 84Q240 20 460 74T900 64T1220 56" stroke="#8a6cff" stroke-width="16" opacity=".75"/></g>`
		+ peaks(158, 120, 250, "#4f7fd0", "#3a63b4", "#fff") + hills(168, 26, 200, "#e4f2ff")
		+ [[36, 1.15], [112, 0.9], [184, 0.7], [420, 0.5], [788, 0.5], [1020, 0.7], [1092, 0.9], [1168, 1.15]].map(([x, s], i) => at(x, 184, s, pine(i % 2 ? "#1f6e7c" : "#195a86", "#fff"))).join("")
		+ at(600, 178, 0.95, `<path d="M-116 -38Q-96 6 -56 8H56Q96 6 116 -38Q118 -66 100 -72Q104 -34 66 -26H-66Q-104 -34 -100 -72Q-118 -66 -116 -38Z" fill="#8a4f2c"/><path d="M-84 -10H84" stroke="#5e3420" stroke-width="5"/><rect x="-4" y="-126" width="8" height="102" fill="#5e3420"/><path d="M-52 -116H52Q42 -78 52 -46H-52Q-42 -78 -52 -116Z" fill="#fff"/><path d="M-52 -116H-26Q-20 -78 -26 -46H-52Q-42 -78 -52 -116ZM0 -116H26Q20 -78 26 -46H0Z" fill="#dc3434"/>${[-54, -18, 18, 54].map((x, i) => ball(x, -20, 14, i % 2 ? "#2f62c8" : "#f4c44c", `stroke="#fff" stroke-width="3"`)).join("")}`)
		+ hills(188, 10, 90, "#fff") + dots(50, "#fff"),
	6: () => sky("#ff8a3c", "#ffc65a", "#fff0b0") + rays(600, 110, "#fff6c8", 0.4) + ball(600, 104, 58, "#fff3a8") + ball(600, 104, 46, "#ffdf50")
		+ [[230, 150, 126], [420, 100, 80], [960, 160, 132], [790, 90, 70]].map(([x, w, h]) => `<path d="M${x - w} 176L${x} ${176 - h}L${x + w} 176Z" fill="#e8a94e"/><path d="M${x} ${176 - h}L${x + w} 176H${x + w * 0.25}Z" fill="#c07a30"/><path d="M${x - w * 0.17} ${176 - h * 0.83}L${x} ${176 - h}L${x + w * 0.17} ${176 - h * 0.83}Z" fill="#fff0a0"/>`).join("")
		+ hills(166, 24, 240, "#f2bf66") + hills(182, 18, 170, "#dd9a48")
		+ [[46, 1.25], [118, 0.9], [1082, 0.9], [1154, 1.25]].map(([x, s]) => at(x, 184, s, palm)).join("")
		+ [330, 880].map((x) => at(x, 182, 1, `<path d="M-13 0L-9 -96L0 -112L9 -96L13 0Z" fill="#2a56c0"/><path d="M0 -112L9 -96L13 0H2Z" fill="#1c3c94"/><path d="M-9 -96L0 -112L9 -96Z" fill="#ffd042"/><path d="M-6 -78H6M-7 -58H7M-8 -38H8" stroke="#ffd042" stroke-width="5"/>`)).join(""),
	7: () => sky("#3a1468", "#a8369c", "#ff9ab8") + ball(600, 86, 78, "#ffe2a0", `filter="url(#soft)" opacity=".8"`) + ball(600, 86, 62, "#fff0c4") + ball(578, 72, 12, "#f4d490") + ball(622, 102, 8, "#f4d490") + hills(160, 60, 190, "#6c2a8c") + hills(174, 34, 150, "#4c1c70")
		+ at(600, 186, 1.02, torii) + [[312, 0.95], [890, 0.95]].map(([x, s]) => at(x, 184, s, pagoda)).join("")
		+ [[50, 1.35], [168, 0.95], [1034, 0.95], [1150, 1.35]].map(([x, s]) => at(x, 188, s, tree("#ff7cb8", "#ffc4e0", "#5c3240"))).join("")
		+ [228, 420, 780, 974].map((x, i) => `<path d="M${x} 0V${26 + (i % 2) * 14}" stroke="#2a1440" stroke-width="3"/>${glow(x, 44 + (i % 2) * 14, 24, "#ff7a30", 0.8)}<rect x="${x - 13}" y="${26 + (i % 2) * 14}" width="26" height="34" rx="9" fill="#ff4a24"/><rect x="${x - 5}" y="${30 + (i % 2) * 14}" width="10" height="26" rx="5" fill="#ffd05a"/>`).join("")
		+ many(46, () => `<ellipse cx="${between(0, W)}" cy="${between(0, H)}" rx="6" ry="3.4" fill="#ffd0e6" transform="rotate(0)"/>`),
	0: () => sky("#1c1a6a", "#7a3ae0", "#f060c0") + glow(300, 60, 110, "#28d8f0", 0.6) + glow(880, 120, 130, "#ffb0e0", 0.6) + rays(600, 100, "#fff", 0.14, 28)
		+ [[60, 1.15, 0], [130, 0.75, 14], [6, 0.8, -12], [1140, 1.15, 0], [1070, 0.75, -14], [1196, 0.8, 12]].map(([x, s, t], i) => at(x, 182, s, i % 2 ? crystal("#8af0ff", "#2a9ce8", "#e0fcff") : crystal("#ff9be6", "#c43bff", "#ffe3fb"), t)).join("")
		+ dots(70, "#fff") + [[220, 60, 26], [330, 120, 16], [470, 42, 18], [720, 140, 18], [840, 50, 26], [960, 104, 18], [600, 90, 14]].map(([x, y, r]) => star(x, y, r)).join(""),
};

const filters = `<filter id="soft" x="-50%" y="-100%" width="200%" height="300%"><feGaussianBlur stdDeviation="9"/></filter><filter id="blur" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="26"/></filter>`;
const svg = (w, h, body) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><defs>${filters}</defs>${body}</svg>`;

const images = {};
for (const [id, draw] of Object.entries(scenes)) images[`regiao${id}`] = [W, H, svg(W, H, draw())];
// Ovo rachado com carinha triste.
const SHELL = "M128 18C182 18 222 96 222 156C222 210 182 240 128 240C74 240 34 210 34 156C34 96 74 18 128 18Z";
images.ovo = [256, 256, svg(256, 256, `<path d="${SHELL}" fill="#fff" stroke="#fff" stroke-width="28" stroke-linejoin="round"/><path d="${SHELL}" fill="#fff1d2" stroke="#2a1622" stroke-width="13"/>
	<path d="M196 72Q214 116 214 156C214 204 178 232 128 232Q104 232 86 225Q176 214 196 72Z" fill="#f0cf98"/><path d="M60 122Q72 74 100 50" stroke="#fff" stroke-width="13" stroke-linecap="round" fill="none"/>
	<path d="M128 18L142 52L116 70L146 92L128 112" stroke="#2a1622" stroke-width="10" fill="none" stroke-linejoin="round" stroke-linecap="round"/><path d="M144 52L176 58M116 70L88 78" stroke="#2a1622" stroke-width="8" stroke-linecap="round"/>
	<g stroke="#2a1622" stroke-width="10" stroke-linecap="round" fill="none"><path d="M66 124L96 114M190 124L160 114"/><path d="M98 202Q128 172 158 202"/></g><ellipse cx="86" cy="150" rx="13" ry="17" fill="#2a1622"/><ellipse cx="170" cy="150" rx="13" ry="17" fill="#2a1622"/><circle cx="90" cy="143" r="5" fill="#fff"/><circle cx="174" cy="143" r="5" fill="#fff"/>
	<path d="M66 168Q50 192 64 200Q80 202 78 184Q76 176 66 168Z" fill="#48b8ff" stroke="#2a1622" stroke-width="5"/>`)];

mkdirSync(OUT, { recursive: true });
const shoot = (name, w, h, html) => {
	const page = `${OUT}/${name}.html`;
	writeFileSync(page, html);
	execFileSync(CHROME, ["--headless", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--default-background-color=00000000", `--window-size=${w},${h}`, `--screenshot=${OUT}/${name}.png`, pathToFileURL(page).href], { stdio: "ignore" });
};
for (const [name, [w, h, body]] of Object.entries(images)) shoot(name, w, h, `<!doctype html><style>*{margin:0}svg{display:block}</style>${body}`);
shoot("folha", 1232, 1880, `<style>body{margin:16px;background:#1a1e30}img{display:block;margin:8px 0}</style>${Object.keys(images).map((n) => `<img src="${n}.png">`).join("")}`);

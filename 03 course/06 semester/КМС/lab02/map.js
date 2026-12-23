// ---- 1) ОПИСАНИЕ ЗОН (координаты в процентах) ----
// Можешь использовать rect (x,y,w,h) или poly (points).
const ZONES = [
	// Примерные зоны для гильотины (ПОДГОНЯЙ ПОД ТВОЁ ФОТО!)
	{
		id: 'panel',
		label: 'Панель управления',
		type: 'rect',
		x: 35,
		y: 10,
		w: 34,
		h: 17,
	},
	{
		id: 'table',
		label: 'Рабочий стол',
		type: 'poly',
		points: [
			[12, 43],
			[6, 50],
			[6, 54],
			[92, 54],
			[92, 50],
			[87, 43],
		],
	},
	{
		id: 'knife',
		label: 'Ножевая зона',
		type: 'rect',
		x: 27,
		y: 30,
		w: 43,
		h: 10,
	},
	{
		id: 'left',
		label: 'Левый упор/кроншт.',
		type: 'poly',
		points: [
			[17, 30],
			[21, 30],
			[21, 39],
			[18, 43],
			[13.5, 43],
			[13.5, 41],
		],
	},
	{
		id: 'right',
		label: 'Правый упор/кроншт.',
		type: 'poly',
		points: [
			[84.5, 30],
			[88, 30],
			[92.5, 40],
			[92.5, 43],
			[89, 43],
			[84.5, 39],
		],
	},
	{
		id: 'emerg',
		label: 'Аварийная остановка',
		type: 'rect',
		x: 15.5,
		y: 62.6,
		w: 3,
		h: 3,
	},
	{
		id: 'base',
		label: 'Нижний отсек/привод',
		type: 'poly',
		points: [
			[19, 61],
			[19, 66],
			[15.5, 66],
			[15.5, 89],
			[90, 89],
			[90, 61],
		],
	},
]

// ---- 2) РЕНДЕР ЗОН В SVG ----
const overlay = document.getElementById('overlay')
const hud = document.getElementById('hud')

function createRectZone(z) {
	const el = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
	el.setAttribute('x', z.x)
	el.setAttribute('y', z.y)
	el.setAttribute('width', z.w)
	el.setAttribute('height', z.h)
	return el
}

function createPolyZone(z) {
	const el = document.createElementNS('http://www.w3.org/2000/svg', 'polygon')
	const pts = z.points.map(([x, y]) => `${x},${y}`).join(' ')
	el.setAttribute('points', pts)
	return el
}

function speak(text) {
	// Если не нужна озвучка — просто удали вызов speak()
	if (!('speechSynthesis' in window)) return
	window.speechSynthesis.cancel()
	const u = new SpeechSynthesisUtterance(text)
	u.lang = 'ru-RU'
	u.rate = 1.0
	window.speechSynthesis.speak(u)
}

function onZoneClick(zone) {
	hud.innerHTML = `<b>${zone.label}</b> (id: ${zone.id})`
	// Включи озвучку, если надо:
	// speak(zone.label);
	console.log('Clicked zone:', zone)
}

function render() {
	overlay.innerHTML = ''
	for (const z of ZONES) {
		const el = z.type === 'poly' ? createPolyZone(z) : createRectZone(z)
		el.classList.add('zone')
		el.dataset.id = z.id
		el.addEventListener('click', e => {
			e.stopPropagation()
			onZoneClick(z)
		})
		overlay.appendChild(el)
	}
}

render()

// Клик вне зон — сброс
document.getElementById('wrap').addEventListener('click', () => {
	hud.textContent =
		'Нажми на зону — появится её название (и при желании можно озвучить).'
	// window.speechSynthesis?.cancel();
})

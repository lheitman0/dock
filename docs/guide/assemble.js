import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { STLLoader } from "three/addons/loaders/STLLoader.js";
import { CSS2DObject, CSS2DRenderer } from "three/addons/renderers/CSS2DRenderer.js";

// Pieces exported from the parametric dock model (mm, z up; the table is z = 0).
// lift = how far the piece rises when the view is exploded.
const PIECES = {
  foot: { color: 0x7a1f1f, dish: true, lift: 70 },
  platter: { color: 0x7a1f1f, dish: true, lift: 70 },
  tray: { color: 0x2a2b2e, lift: 0 },
  strip: { color: 0xf0a020, lift: 0 },
  board: { color: 0x2e8b57, lift: 18 },
  mini: { color: 0x151515, lift: 30 },
  plug: { color: 0x8a8a8a, lift: 30 },
  cord: { color: 0x555555, lift: 30 },
  light: { color: 0x3a6fd8, lift: 18 },
  felt: { color: 0xd8d3c8, lift: 34 },
  sensor: { color: 0xd72638, lift: 46 },
  chip: { color: 0x151515, lift: 46 },
  jumpers: { color: 0x333333, lift: 46 },
  lid: { color: 0x3a3b3f, lid: true, lift: 80 },
};

// Labels sit on the first piece listed, above its top face.
const LABELS = [
  { n: 1, text: "LED strip, lit side facing out", pieces: ["strip"], at: [58, -34, 12] },
  { n: 2, text: "Board + SuperMini, USB toward the tower", pieces: ["board", "mini", "plug"] },
  { n: 3, text: "Light module", pieces: ["light"] },
  { n: 4, text: "Sensor: chip corner over the middle", pieces: ["sensor", "chip", "felt", "jumpers"] },
  { n: 5, text: "USB cord: down, out the notch, under the rim", pieces: ["cord"], at: [-13, -40, 6] },
  { n: 6, text: "Lid", pieces: ["lid"], at: [-50, 0, 30] },
];

const STEPS = [
  { title: "The whole insert", text: "The printed tray stands on the table inside the dish's hollow foot. Light shines out through the slots near the bottom and escapes under the rim; the sensor touches the ceramic right under the phone.", show: null, cam: "overview" },
  { n: 1, title: "LED strip", text: "Lay it around the inside of the wall, lit side facing out against the row of slots, resting on the floor. Start and end at the cord notch, with the wired end at the notch. The loop is about 39 cm, so trim at the last cut mark that fits. Push it down into the slot behind the small fingers on the floor; at the left end the board's pocket holds it. No glue needed.", show: ["strip"], cam: "overview" },
  { n: 2, title: "Board + SuperMini", text: "After the SuperMini is soldered to the Gikfun board (<a href=\"board.html\" target=\"_blank\">board guide</a>), the board drops into the left pocket and rests on the four posts. The SuperMini's USB-C port faces the tower.", show: ["board", "mini", "plug"], cam: "left" },
  { n: 3, title: "Light module", text: "Into the right pocket, screw terminals toward the tower so you can reach them. It sits on two rails along its long edges, so the terminal pins underneath hang free and it lies flat.", show: ["light"], cam: "right" },
  { n: 4, title: "Sensor", text: "Stick a felt pad on the tower's solid top ledge (not over the open shaft). Lay the TMAG5273 on it chip side up: the corner with the sensor chip over the middle of the tower, the pin end hanging over the shaft. The jumpers go down the shaft and out of the window at its base. Without felt the chip sits about 1.5 mm below the ceramic; one pad closes that and presses it up. If the dish rocks on the tower, use thinner felt; if the reading is weak, add a layer.", show: ["felt", "sensor", "chip", "jumpers"], cam: "tower" },
  { n: 5, title: "USB cord", text: "Plug the cable into the SuperMini, run it down to the floor and out through the notch. Face the notch side toward the back of the desk, where the cord should leave from under the dish.", show: ["cord", "plug"], cam: "front" },
  { n: 6, title: "Lid", text: "Bundle the wires with small zip ties and tuck them below the top of the walls, then press the lid down until it sits flat on the walls; the sensor tower comes up through its hole. Lift it off by that hole.", show: ["lid"], cam: "overview", lid: true },
  { title: "Close up", text: "Set the tray into the hollow, put the dish on, and plug the cord into a phone charger. With the dish on, the sensor chip is pressed against the ceramic (shown cut in half here).", show: null, cam: "overview", dish: "cut", lid: true },
];

const CAMS = {
  overview: { pos: [-170, 200, 250], target: [0, 12, 0] },
  left: { pos: [-110, 120, 110], target: [-42, 10, 0] },
  right: { pos: [110, 120, 110], target: [40, 10, 0] },
  tower: { pos: [95, 140, 150], target: [6, 22, 0] },
  front: { pos: [-60, 90, 170], target: [-15, 6, 20] },
};

const view = document.getElementById("view");
const status = document.getElementById("status");
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(devicePixelRatio);
renderer.localClippingEnabled = true;
view.appendChild(renderer.domElement);
const labelRenderer = new CSS2DRenderer();
Object.assign(labelRenderer.domElement.style, { position: "absolute", top: "0", left: "0", pointerEvents: "none" });
view.appendChild(labelRenderer.domElement);

const scene = new THREE.Scene();
scene.background = new THREE.Color(0xf4f2ee);
const camera = new THREE.PerspectiveCamera(35, 1, 1, 3000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
scene.add(new THREE.HemisphereLight(0xffffff, 0xb8b2a6, 1.6));
const sun = new THREE.DirectionalLight(0xffffff, 1.6);
sun.position.set(-120, 260, 160);
scene.add(sun);
const glowLight = new THREE.PointLight(0xff8a33, 0, 260, 1.4);
glowLight.position.set(0, 6, 0);
scene.add(glowLight);

const table = new THREE.Mesh(new THREE.CircleGeometry(420, 64), new THREE.MeshStandardMaterial({ color: 0xe9e4da, roughness: 0.95 }));
table.rotation.x = -Math.PI / 2;
table.position.y = -0.05;
scene.add(table);

// The model is z-up; turn it so z points up the screen.
const model = new THREE.Group();
model.rotation.x = -Math.PI / 2;
scene.add(model);

// Cut away the near half of the dish (model y < 0) so the insert shows through.
const cutPlane = new THREE.Plane(new THREE.Vector3(0, 0, -1), 0);
const meshes = {};
const loader = new STLLoader();

await Promise.all(
  Object.entries(PIECES).map(async ([name, p]) => {
    const geo = await loader.loadAsync(`viewer/${name}.stl`);
    geo.computeVertexNormals();
    const mat = new THREE.MeshStandardMaterial({ color: p.color, roughness: 0.6, metalness: 0.05, side: p.dish ? THREE.DoubleSide : THREE.FrontSide, transparent: true });
    const mesh = new THREE.Mesh(geo, mat);
    model.add(mesh);
    meshes[name] = mesh;
  }),
);
status.remove();

const labels = LABELS.map((l) => {
  const el = document.createElement("div");
  el.className = "label";
  el.innerHTML = `<span class="n">${l.n}</span>${l.text}`;
  const obj = new CSS2DObject(el);
  if (l.at) obj.position.set(...l.at);
  else {
    const box = new THREE.Box3();
    for (const n of l.pieces) box.union(new THREE.Box3().setFromBufferAttribute(meshes[n].geometry.attributes.position));
    const c = box.getCenter(new THREE.Vector3());
    obj.position.set(c.x, c.y, box.max.z + 6);
  }
  meshes[l.pieces[0]].add(obj);
  return { ...l, obj };
});

let dishMode = "off";
let explode = 0;
let current = 0;

function apply() {
  const step = STEPS[current];
  const mode = step.dish ?? dishMode;
  for (const [name, p] of Object.entries(PIECES)) {
    const m = meshes[name];
    m.position.z = p.lift * explode;
    if (p.dish) {
      m.visible = mode !== "off";
      m.material.clippingPlanes = mode === "cut" ? [cutPlane] : [];
      m.material.opacity = 1;
      continue;
    }
    if (p.lid) m.visible = !!step.lid;
    const lit = !step.show || step.show.includes(name) || name === "tray";
    m.material.opacity = lit ? 1 : 0.18;
    m.material.depthWrite = lit;
  }
  for (const l of labels) l.obj.visible = meshes[l.pieces[0]].visible && (!step.show || l.pieces.some((p) => step.show.includes(p)));
  document.querySelectorAll("#dish button").forEach((b) => b.classList.toggle("on", b.dataset.v === mode));
}

let camTween = null;
function flyTo(name) {
  const c = CAMS[name];
  camTween = { from: camera.position.clone(), to: new THREE.Vector3(...c.pos), tFrom: controls.target.clone(), tTo: new THREE.Vector3(...c.target), t: 0 };
}

const stepsEl = document.getElementById("steps");
STEPS.forEach((s, i) => {
  const li = document.createElement("li");
  li.innerHTML = `<b>${s.n ? `<span class="n">${s.n}</span>` : ""}${s.title}</b><p>${s.text}</p>`;
  li.onclick = () => select(i);
  stepsEl.appendChild(li);
});
function select(i) {
  current = i;
  stepsEl.querySelectorAll("li").forEach((li, j) => li.classList.toggle("on", j === i));
  flyTo(STEPS[i].cam);
  apply();
}

document.querySelectorAll("#dish button").forEach((b) => (b.onclick = () => { dishMode = b.dataset.v; if (STEPS[current].dish) select(0); apply(); }));
document.getElementById("explode").oninput = (e) => { explode = +e.target.value; apply(); };
document.querySelectorAll("#glow button").forEach((b) => (b.onclick = () => {
  const on = b.dataset.v === "on";
  document.querySelectorAll("#glow button").forEach((x) => x.classList.toggle("on", x === b));
  meshes.strip.material.emissive.set(on ? 0xff8a33 : 0x000000);
  meshes.strip.material.emissiveIntensity = on ? 1.4 : 0;
  glowLight.intensity = on ? 9000 : 0;
}));

function resize() {
  const w = view.clientWidth, h = view.clientHeight;
  renderer.setSize(w, h);
  labelRenderer.setSize(w, h);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}
addEventListener("resize", resize);
resize();
camera.position.set(...CAMS.overview.pos);
controls.target.set(...CAMS.overview.target);
select(0);

renderer.setAnimationLoop(() => {
  if (camTween) {
    camTween.t = Math.min(1, camTween.t + 0.04);
    const k = 1 - Math.pow(1 - camTween.t, 3);
    camera.position.lerpVectors(camTween.from, camTween.to, k);
    controls.target.lerpVectors(camTween.tFrom, camTween.tTo, k);
    if (camTween.t === 1) camTween = null;
  }
  controls.update();
  renderer.render(scene, camera);
  labelRenderer.render(scene, camera);
});

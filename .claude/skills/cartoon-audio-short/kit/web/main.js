// Kit entry point: renderer, post chain (ink -> lens blur pre+main -> bloom -> NEUTRAL tone map -> grade -> flash),
// and window.renderFrame(f), a pure function of the frame that the Playwright renderer calls.
import * as THREE from "three";
import { EffectComposer, RenderPass, EffectPass, BloomEffect, ToneMappingEffect, ToneMappingMode, BlendFunction, Effect } from "postprocessing";
import { InkPass, noInkFallback } from "./engine/ink";
import { LensBlur } from "./engine/lensblur";
import { GradeEffect, GRADES, gradeFor } from "./engine/grade";
import { World } from "./world.js";
import { FPS, SHOTS, shotAt, camAt, dofAt, flashAt } from "./story.js";

const W = 1080, H = 1920;

const canvas = document.getElementById("c");
const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, stencil: false, powerPreference: "high-performance", preserveDrawingBuffer: true });
renderer.setPixelRatio(1);
renderer.setSize(W, H, false);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.NoToneMapping;
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.info.autoReset = false;
{
  const gl = renderer.getContext();
  const dbg = gl.getExtension("WEBGL_debug_renderer_info");
  window.gpuInfo = dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : "unknown";
}

const scene = new THREE.Scene();
scene.background = null;
const camera = new THREE.PerspectiveCamera(40, W / H, 0.2, 1500);

const world = new World();
scene.add(world.root);

// flash: white overlay after the grade, matching the 4-frame hook/transition flash
const flashFrag = /* glsl */ `
uniform float uAmt;
void mainImage(const in vec4 inputColor, const in vec2 uv, out vec4 outputColor) {
  outputColor = vec4(mix(inputColor.rgb, vec3(1.0), uAmt), inputColor.a);
}`;
class FlashEffect extends Effect {
  constructor() { super("FlashEffect", flashFrag, { blendFunction: BlendFunction.NORMAL, uniforms: new Map([["uAmt", new THREE.Uniform(0)]]) }); }
  set amount(v) { this.uniforms.get("uAmt").value = v; }
}

const depthTexture = new THREE.DepthTexture(W, H, THREE.UnsignedIntType);
const composer = new EffectComposer(renderer, { frameBufferType: THREE.HalfFloatType, multisampling: 4, depthTexture });
composer.addPass(new RenderPass(scene, camera));
const ink = new InkPass(scene, camera);
composer.addPass(ink);
const lens = new LensBlur({ maxCoC: 24, nearScale: 1.2 });
composer.addPass(new EffectPass(camera, lens.pre));
composer.addPass(new EffectPass(camera, lens.main));
const bloom = new BloomEffect({ blendFunction: BlendFunction.ADD, intensity: 0.5, luminanceThreshold: 1.0, luminanceSmoothing: 0.2, mipmapBlur: true, levels: 6, radius: 0.6 });
const mip = bloom.mipmapBlurPass;
const setSize = mip.setSize.bind(mip);
mip.setSize = (w, h) => setSize(Math.round((1920 * w) / Math.max(h, 1)), 1920);
composer.addPass(new EffectPass(camera, bloom));
composer.addPass(new EffectPass(camera, new ToneMappingEffect({ mode: ToneMappingMode.NEUTRAL })));
const grade = new GradeEffect(GRADES.day, 1);
composer.addPass(new EffectPass(camera, grade));
const flash = new FlashEffect();
composer.addPass(new EffectPass(camera, flash));

const fwd = new THREE.Vector3(), fpt = new THREE.Vector3();

function renderFrame(f) {
  const s = shotAt(f);
  const c = camAt(s.id, f);
  camera.position.set(c.pos[0], c.pos[1], c.pos[2]);
  camera.up.set(0, 1, 0);
  camera.lookAt(c.look[0], c.look[1], c.look[2]);
  if (c.roll) camera.rotateZ((c.roll * Math.PI) / 180);
  camera.fov = c.fov ?? 40;
  camera.near = 0.2;
  camera.far = 1500;
  camera.updateProjectionMatrix();
  camera.updateMatrixWorld();

  const target = world.update(s.id, f, camera, scene);
  noInkFallback(world.root);

  const d = dofAt(f);
  camera.getWorldDirection(fwd);
  if (d.focus) fpt.set(d.focus(f)[0], d.focus(f)[1], d.focus(f)[2]);
  else fpt.copy(target);
  lens.focus = Math.max(0.3, fpt.sub(camera.position).dot(fwd));
  lens.cInf = d.cInf ?? 0;
  gradeFor(grade, s.light);
  flash.amount = flashAt ? flashAt(f) : 0;
  composer.render(1 / FPS);
  return true;
}

window.renderFrame = renderFrame;
window.TOTAL = SHOTS[SHOTS.length - 1].b;
window.FPS = FPS;
window.ready = true;
renderFrame(0);

// Example world: a cobbled corner with two houses and one neighbour card. Copy and rewrite per short.
import * as THREE from "three";
import { LIGHTS, LOOK } from "./engine/lights";
import { TONE, CHAR, untone, twoTone } from "./engine/shade";
import { NOINK } from "./engine/ink";
import { Pool, Actor, Fx, person, blob, lidAt } from "./engine/actors";
import { townsfolk } from "./engine/toonbase";
import { cobbleHD, grassHD, stoneHD, roofHD, facadeHD } from "./engine/paint";
import { Batch, boxGeo, V, lam } from "./engine/build";
import { SHOTS } from "./story.js";

const D0 = 0;

export class World {
  root = new THREE.Group();
  pool = new Pool();
  actors = [];
  fxs = [];
  sky;
  skyMat;
  fog = new THREE.Fog("#b8d0ec", 25, 300);
  hemi;
  sun;
  v = new THREE.Vector3();
  sph = new THREE.Sphere();
  fr = new THREE.Frustum();
  m4 = new THREE.Matrix4();

  constructor() {
    const R = this.root;
    this.skyMat = new THREE.ShaderMaterial({
      uniforms: { c0: { value: new THREE.Color() }, c1: { value: new THREE.Color() }, c2: { value: new THREE.Color() },
        c3: { value: new THREE.Color() }, c4: { value: new THREE.Color() }, e: { value: new THREE.Vector4() } },
      vertexShader: "varying vec3 vP; void main(){ vP = normalize(position); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
      fragmentShader: `uniform vec3 c0, c1, c2, c3, c4; uniform vec4 e; varying vec3 vP;
        void main(){ float el = asin(clamp(normalize(vP).y, -1.0, 1.0));
          vec3 c = mix(c0, c1, smoothstep(0.0, e.x, el));
          c = mix(c, c2, smoothstep(e.x, e.y, el));
          c = mix(c, c3, smoothstep(e.y, e.z, el));
          c = mix(c, c4, smoothstep(e.z, e.w, el));
          gl_FragColor = vec4(c, 1.0); }`,
      side: THREE.BackSide, depthWrite: false, fog: false,
    });
    this.sky = new THREE.Mesh(new THREE.SphereGeometry(1100, 48, 24), this.skyMat);
    this.sky.renderOrder = -1;
    this.sky.frustumCulled = false;
    this.sky.layers.set(NOINK);
    R.add(this.sky);

    this.hemi = new THREE.HemisphereLight("#cfe6ff", "#6c5c8c", 1.1);
    this.sun = new THREE.DirectionalLight("#fff0d6", 2.8);
    this.sun.castShadow = true;
    this.sun.shadow.mapSize.set(2048, 2048);
    R.add(this.hemi, this.sun, this.sun.target);

    const M = {
      cobble: lam("cobble", () => ({ map: cobbleHD() })),
      grass: lam("grass", () => ({ map: grassHD() })),
      wall: lam("wall", () => ({ map: stoneHD("wallEX", ["#cbbda8", "#c0b19b", "#d3c7b2", "#b7a892"], "#9a8b78") })),
      roof: lam("roof", () => ({ map: roofHD("#a5503f") })),
      timber: twoTone(new THREE.MeshLambertMaterial({ color: "#5a4030" })),
      plaster: twoTone(new THREE.MeshLambertMaterial({ color: "#e2d6bf" })),
    };
    const b = new Batch();
    b.add(new THREE.PlaneGeometry(90, 90).rotateX(-Math.PI / 2), M.grass, new THREE.Matrix4().makeTranslation(0, -0.02, 0));
    b.add(new THREE.PlaneGeometry(22, 16).rotateX(-Math.PI / 2), M.cobble, new THREE.Matrix4().makeTranslation(4, 0, 3));
    b.add(boxGeo(V(-7, 0, -3.2), V(7, 4.6, -0.4)), M.wall);
    b.add(boxGeo(V(-7, 0, 2.6), V(-2.4, 4.2, 6.4)), M.plaster);
    b.add(boxGeo(V(2.2, 0, 2.2), V(6.4, 3.8, 6.0)), M.plaster);
    for (const [x, z] of [[-7.05, -3.3], [-2.35, 2.5], [2.15, 2.1]]) b.add(boxGeo(V(x, 0, z), V(x + 0.12, 4.4, z + 0.12)), M.timber);
    b.build(R);

    this.actorPool = [new Actor(R)];
    this.fxPool = [new Fx(R)];
  }

  actor(i) { while (this.actors.length <= i) this.actors.push(new Actor(this.root)); return this.actors[i]; }
  fx(i) { while (this.fxs.length <= i) this.fxs.push(new Fx(this.root)); return this.fxs[i]; }

  update(id, f, cam, scene) {
    const t = f / 30, s = SHOTS[id - 1], L = LIGHTS[s.light], K = LOOK[s.light];
    const focus = new THREE.Vector3(...cam.getWorldDirection(new THREE.Vector3()).multiplyScalar(5).add(cam.position));
    const dist = cam.position.distanceTo(focus);

    const az = THREE.MathUtils.degToRad(L.az), el = THREE.MathUtils.degToRad(L.el);
    const fw = cam.getWorldDirection(new THREE.Vector3());
    const hx = fw.x * Math.cos(az) - fw.z * Math.sin(az), hz = fw.z * Math.cos(az) + fw.x * Math.sin(az);
    const sunDir = new THREE.Vector3(hx * Math.cos(el), Math.sin(el), hz * Math.cos(el)).normalize();
    this.hemi.color.set(L.sky); this.hemi.groundColor.set(L.ground); this.hemi.intensity = L.hemiI;
    this.sun.color.set(L.sunCol); this.sun.intensity = L.sunI;
    const Rr = THREE.MathUtils.clamp(dist * 1.15 + 7, 12, 60);
    this.sun.position.copy(focus).addScaledVector(sunDir, 160);
    this.sun.target.position.copy(focus);
    const sc = this.sun.shadow.camera;
    sc.left = -Rr; sc.right = Rr; sc.top = Rr; sc.bottom = -Rr; sc.near = 20; sc.far = 380; sc.updateProjectionMatrix();
    this.sun.shadow.bias = L.bias; this.sun.shadow.normalBias = L.normalBias * (Rr / 12);

    TONE.uLitCol.value.set(...L.lit); TONE.uShadeCol.value.set(...L.shade); TONE.uShadeLift.value.set(...L.lift);
    TONE.uLambert.value = L.lambert; TONE.uSideK.value = L.sideK; TONE.uTerm.value = L.term;
    TONE.uBounce.value.set(...K.bounce); TONE.uSat.value = K.sat;
    CHAR.uCharTint.value.set(...L.charTint); CHAR.uCharShade.value = L.charShade; CHAR.uGrad.value = L.charGrad;
    CHAR.uBodyGrad.value = L.bodyGrad; CHAR.uSideTint.value.set(...L.sideTint);

    const su = this.skyMat.uniforms;
    K.sky.c.forEach((h, i) => untone(h, su["c" + i].value));
    const e = K.sky.e.map((d) => THREE.MathUtils.degToRad(d));
    su.e.value.set(e[1], e[2], e[3], e[4]);
    this.sky.position.copy(cam.position);
    untone(L.fog, this.fog.color); this.fog.near = L.fogNear; this.fog.far = L.fogFar;
    scene.fog = this.fog; scene.background = null;

    const right = new THREE.Vector3().setFromMatrixColumn(cam.matrixWorld, 0);
    const stage = { places: [], fx: [] };
    const who = { i: 1, o: townsfolk(0), okey: "f0" };
    const fo = { mode: "stand", expr: "smile", blink: lidAt(t, 1), wave: 0.4 + 0.3 * Math.sin(t * 4) };
    stage.places.push(person({ pos: cam.position, right, sun: sunDir, light: s.light }, who, 0.9, D0, 0.4, { side: false, mirror: false }, fo, {}, 1));
    blob(stage, { pos: cam.position, right, sun: sunDir, light: s.light }, 0.9, D0, 0.4, 1);

    this.fr.setFromProjectionMatrix(this.m4.multiplyMatrices(cam.projectionMatrix, cam.matrixWorldInverse));
    let ai = 0;
    const used = [];
    for (const p of stage.places) {
      const sc2 = p.scale ?? 1;
      if (!this.fr.intersectsSphere(this.sph.set(this.v.set(p.x, p.y + 1.1 * sc2, p.z), 3.5))) continue;
      const a = this.actor(ai++);
      const [w, h] = p.size ?? [300, 500];
      a.r = this.pool.req(p.key, w, h, p.k ?? 1, p.draw);
      a.mesh.visible = true;
      a.mesh.position.set(p.x, p.y, p.z);
      a.mesh.rotation.set(0, p.yaw ?? Math.atan2(cam.position.x - p.x, cam.position.z - p.z), p.roll ?? 0);
      a.mesh.scale.set(p.mirror ? -sc2 : sc2, sc2, sc2);
      used.push(a);
    }
    for (let i = ai; i < this.actors.length; i++) this.actors[i].mesh.visible = false;
    let fi = 0;
    const fused = [];
    for (const p of stage.fx) {
      if (!this.fr.intersectsSphere(this.sph.set(this.v.set(p.x, p.y, p.z), Math.max(p.w, p.h)))) continue;
      const e2 = this.fx(fi++);
      e2.r = this.pool.req(p.key, p.cw, p.ch, 1, p.draw);
      e2.use(!!p.soft);
      e2.mesh.visible = true;
      e2.mesh.position.set(p.x, p.y, p.z);
      if (p.flat) e2.mesh.rotation.set(-Math.PI / 2, 0, p.rot ?? 0);
      else { e2.mesh.quaternion.copy(cam.quaternion); e2.mesh.rotateZ(p.rot ?? 0); }
      e2.mesh.scale.set(p.w, p.h, 1);
      fused.push(e2);
    }
    for (let i = fi; i < this.fxs.length; i++) this.fxs[i].mesh.visible = false;
    this.pool.flush();
    for (const a of used) a.bind();
    for (const e2 of fused) e2.bind();
    return focus;
  }
}

// Writes one Google Vids Edit prompt per cut. The blocking video is the main input;
// @Gambar1 is Shizuku's character sheet.
import { writeFileSync } from 'node:fs';
const head = (camera) => `Turn this grey 3D blocking video into a finished hand-drawn 2D anime film shot. Keep the camera movement, framing, timing and every position EXACTLY as in this video: ${camera} Full-bleed picture from the very first frame to the last: no paper border, no frame, no vignette, no fade-in. Only replace the flat grey shapes with the real scene and character.`;
const ref = `References: @Gambar1 is Shizuku - her face, hair, eyes, hairpin, earrings and full costume must look exactly like @Gambar1 in every frame.`;
const look = `Shizuku: very long flowing dark-brown hair with loose strands and side bangs, soft violet eyes, a gold eight-pointed star hairpin with a violet-blue crystal and thin gold chain tassels on the left side of her head (screen right when she faces the camera), long gold earrings with violet-blue diamond-shaped crystals, high sheer black collar with gold thorn-vine filigree, off-shoulder white lace bodice, long sheer black sleeves with gold thorn ornaments and small crystals, long layered black skirt with gold trim.`;
const map = `Mapping: the BLACK figure is Shizuku (@Gambar1), a young anime woman; never show the block. The small YELLOW cylinder at the side of her head is her gold star hairpin. The low grey walls are the waist-high weathered stone parapet of an old bell tower top. The two posts with a beam and the grey cylinder behind her are a dark wooden belfry frame holding a large old bronze bell. The dark grey background is the night sky.`;
const scene = (sky) => `Scene: the open top of an old stone bell tower above a sleeping European-style city of tiled roofs with a few warm windows far below. ${sky} Cool silver moonlight from camera left, faint warm glow from the city below. Style: clean delicate line art, soft cel shading, painterly watercolour backgrounds, deep indigo and grey-violet shadows with gold and pale violet highlights, gentle film grain. No text, no extra people.`;
const dark = 'Late night, an almost starless dark indigo sky with ONE faint small star flickering high in the sky.';
const cuts = {
  c001: `${head('a locked low camera far from the tower that tilts slowly down from the empty sky to the tower top, same speed, no zoom, no cuts.')}
Mapping: the tall grey block is the old stone bell tower seen from far away; the wide low boxes below are dark tiled rooftops of the sleeping city; the dark grey background is the night sky. The tiny figure on the tower top is a girl in silhouette.
Action: no people visible except a tiny silhouette on the tower top at the end. The single faint star flickers weakly, as if about to go out. Wind moves thin clouds. No dialogue.
${scene(dark)} No halo, no glowing rings, no magic effects.`,
  c002: `${head('a locked camera behind her at chest height, full shot of her back, no movement, no zoom, no cuts.')}
${ref}
${map}
${look}
Action: Shizuku stands still at the parapet with her back to the camera, looking up at the one faint star; the night wind lifts her long hair and the black sleeves and gold chains sway. A quiet breath, nothing else happens. No dialogue.
${scene(dark)} No halo, no glowing rings, no magic effects.`,
  c003: `${head('a locked close-up from slightly below her face, no movement, no zoom, no cuts.')}
${ref}
${map}
${look}
Action: close-up of Shizuku's face looking up at the sky, brows slightly drawn with worry, the one faint star reflected in her violet eyes; hair strands move in the wind. She whispers in Japanese, lips moving softly: "…まだ、消えないで。"
${scene(dark)} No halo, no glowing rings, no magic effects.`,
  c004: `${head('a locked extreme close-up beside her head on the hairpin, no movement, no zoom, no cuts.')}
${ref}
${map}
${look}
Action: extreme close-up of the gold star hairpin in her dark-brown hair. Her slender fingers in the sheer black sleeve with gold thorn ornaments rise into the frame and gently touch the violet-blue crystal; the crystal begins to glow violet-gold, the light growing over 2 seconds and sparkling on the gold chains. No dialogue.
${scene(dark)} No halo, no glowing rings around her.`,
  c005: `${head('a low camera in front of her, medium shot from the waist up looking up at her, a slow smooth push in, same path and speed, no cuts.')}
${ref}
${map}
${look}
Action: Shizuku slowly raises her right hand high toward the sky, palm open, eyes determined; the hairpin crystal glows; behind her a thin delicate gold magic circle with fine runes unfolds in the sky and her long hair lifts in the rising light. This magic circle is the ONLY magic effect and appears only behind her. No dialogue.
${scene(dark)}`,
  c006: `${head('a camera behind her that cranes up and slightly right from low behind the belfry to high above, ending with the sky filling the frame and her small at the bottom, same path and speed, no zoom, no cuts.')}
${ref}
${map}
${look}
Action: seen from behind, Shizuku stands with her right hand raised; a thin thread of gold light runs from her hand up to the one faint star; the star flares bright, and then hundreds of stars bloom one after another across the whole sky above the city, until the sky is full of stars and a faint milky way; the bronze bell swings once. No dialogue.
${scene('Late night; the sky starts almost starless with one faint star and ends full of bright stars.')} No halo around her, no extra rings.`,
  c007: `${head('a locked medium close-up in front of her at eye level, no movement, no zoom, no cuts.')}
${ref}
${map}
${look}
Action: under a sky now full of bright stars, Shizuku lowers her hand and rests her chin on her fingers, the same pose as in @Gambar1, and smiles softly with half-closed eyes; starlight sparkles in her violet eyes; her hair moves gently. She says softly in Japanese, lips moving: "おかえり。"
${scene('Late night, the sky full of bright stars and a faint milky way.')} No halo, no glowing rings, no magic effects.`,
};
for (const [k, v] of Object.entries(cuts)) { writeFileSync(new URL(`./${k}.txt`, import.meta.url), v + '\n'); console.log(k, v.length, 'chars'); }

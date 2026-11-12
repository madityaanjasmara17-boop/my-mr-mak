# Mr. Mak AI 3D — Google Colab notebook source (percent format).
# Build the .ipynb with:  node tools/colab/ai-3d/build-notebook.mjs
# Tested on Colab free T4 (torch 2.14.1+cu130, Python 3.13).

# %% [markdown]
# # Mr. Mak AI 3D — Teks → 3D, Gambar → 3D, Banyak gambar → 3D
#
# Membuat model **3D bertekstur (.glb)** dari teks, satu gambar, atau beberapa gambar objek yang sama dari sudut berbeda — gratis di Colab **T4**.
#
# **Cara pakai:** Runtime → Change runtime type → **T4 GPU**, lalu **Runtime → Run all**. Pertama kali ±10 menit (sel 1 menampilkan persen). Tampilan Gradio muncul di bawah sel 3 — privat, hanya akun Anda; centang `LINK_PUBLIK` bila ingin membuka dari HP (link itu bisa dipakai siapa pun yang memilikinya). Hasil (.glb + video putar + gambar input) diunduh dari UI, tersimpan di `/content/output/`, dan **otomatis terkirim ke Google Drive** `MyDrive/Mr-Mak-Colab/ai-3d/hasil/` lewat Google Drive API (sel 0; isi sekali Secrets `GDRIVE_*` dari `node scripts/gdrive.mjs colab-secrets`, kalau belum ada sel 0 memakai izin Google Drive biasa).
#
# Waktu di T4: gambar → 3D ±1 menit, banyak gambar → 3D ±1 menit, teks → 3D ±2 menit (pemakaian teks pertama +3 menit untuk mengunduh SDXL).
#
# | Bagian | Proyek | Lisensi |
# |---|---|---|
# | Gambar → 3D | [microsoft/TRELLIS](https://github.com/microsoft/TRELLIS) @ `193e050` · [TRELLIS-image-large](https://huggingface.co/microsoft/TRELLIS-image-large) | MIT |
# | Teks → gambar | [SDXL base 1.0](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0) + [SDXL-Lightning](https://huggingface.co/ByteDance/SDXL-Lightning) + [sdxl-vae-fp16-fix](https://huggingface.co/madebyollin/sdxl-vae-fp16-fix) | CreativeML OpenRAIL++-M (boleh komersial, ikuti aturan pemakaian) / MIT |
# | Hapus latar | [rembg](https://github.com/danielgatis/rembg) (u2net) | MIT |
# | Render & tekstur | [nvdiffrast](https://github.com/NVlabs/nvdiffrast) v0.4.0, [diff-gaussian-rasterization](https://github.com/autonomousvision/mip-splatting), [spconv](https://github.com/traveller59/spconv) | NVIDIA Source Code License (non-komersial untuk *kodenya*) · Gaussian-Splatting license (riset) · Apache-2.0 |
#
# Banyak gambar = objek **utuh** yang sama dari beberapa sudut (bukan close-up tangan/kepala). Hasil AI belum ber-rig, poligonnya tinggi, dan sisi yang tidak terlihat ditebak AI — rapikan di Blender sebelum masuk game. Teks paling bagus dalam bahasa Inggris.

# %%
#@title 0. Kirim hasil otomatis ke Google Drive (API Mr. Mak Drive)
#@markdown Setiap hasil generate langsung terkirim ke **`MyDrive/Mr-Mak-Colab/ai-3d/hasil/<waktu>/`** lewat **Google Drive API** dengan OAuth client *Mr. Mak Drive* (sama dengan MCP `gdrive` di komputer), plus salinan notebook dan `riwayat.md`.
#@markdown **Sekali saja:** di komputer jalankan `node scripts/gdrive.mjs colab-secrets`, lalu tempel 3 nilainya di **Secrets** Colab (ikon kunci di kiri) dengan nama `GDRIVE_CLIENT_ID`, `GDRIVE_CLIENT_SECRET`, `GDRIVE_REFRESH_TOKEN`, dan nyalakan *Notebook access*.
#@markdown Secret belum ada atau token kedaluwarsa (aplikasi mode Testing: 7 hari) → sel ini otomatis memakai `drive.mount` (klik *Connect*) supaya hasil tetap terkirim.
KIRIM_KE_DRIVE = True #@param {type:"boolean"}
METODE = "api" #@param ["api", "mount"]
import os, json, time, shutil, hashlib, datetime, threading, mimetypes, requests
NAMA_AI = "ai-3d"                 # sama dengan tools/colab/<nama>
FOLDER_HASIL = "/content/output"          # tempat AI menyimpan hasil
DRIVE_DIR = f"Mr-Mak-Colab/{NAMA_AI}"
MOUNT_ROOT = f"/content/drive/MyDrive/{DRIVE_DIR}"
_LOG = f"/content/riwayat_{NAMA_AI}.md"
_riwayat = globals().setdefault("_riwayat", {"hash": None, "files": {}})
_kunci_drive = globals().setdefault("_kunci_drive", threading.Lock())
_drive = {"mode": None}
mimetypes.add_type("model/gltf-binary", ".glb"); mimetypes.add_type("text/markdown", ".md")

class _DriveAPI:
    """Drive API v3 dengan refresh token OAuth (client Desktop 'Mr. Mak Drive')."""
    FILES, UPLOAD, FOLDER = "https://www.googleapis.com/drive/v3/files", "https://www.googleapis.com/upload/drive/v3/files", "application/vnd.google-apps.folder"
    def __init__(self, client_id, client_secret, refresh_token):
        self.cred = dict(client_id=client_id, client_secret=client_secret, refresh_token=refresh_token, grant_type="refresh_token")
        self.token, self.exp, self.ids = None, 0, {"": "root"}
    def _h(self):
        if time.time() > self.exp - 60:
            r = requests.post("https://oauth2.googleapis.com/token", data=self.cred, timeout=30); j = r.json()
            if r.status_code != 200: raise RuntimeError(f"token Google ditolak: {j.get('error')} {j.get('error_description', '')}".strip())
            self.token, self.exp = j["access_token"], time.time() + j["expires_in"]
        return {"Authorization": f"Bearer {self.token}"}
    def _cari(self, parent, name, folder=False):
        q = "name='%s' and '%s' in parents and trashed=false" % (name.replace("\\", "\\\\").replace("'", "\\'"), parent)
        if folder: q += f" and mimeType='{self.FOLDER}'"
        r = requests.get(self.FILES, headers=self._h(), params={"q": q, "fields": "files(id)", "pageSize": 1}, timeout=60); r.raise_for_status()
        f = r.json()["files"]; return f[0]["id"] if f else None
    def folder(self, path):
        path = path.strip("/")
        if path not in self.ids:
            induk_path, _, nama = path.rpartition("/"); induk = self.folder(induk_path)
            fid = self._cari(induk, nama, True)
            if not fid:
                r = requests.post(self.FILES, headers=self._h(), params={"fields": "id"}, json={"name": nama, "mimeType": self.FOLDER, "parents": [induk]}, timeout=60); r.raise_for_status()
                fid = r.json()["id"]
            self.ids[path] = fid
        return self.ids[path]
    def upload(self, lokal, path, timpa=False):
        """File lokal → path Drive 'a/b/nama.ext' (tipe asli, tanpa konversi). timpa=True mengganti isi file bernama sama."""
        folder_path, _, nama = path.rpartition("/"); induk = self.folder(folder_path)
        mime = mimetypes.guess_type(lokal)[0] or "application/octet-stream"; size = os.path.getsize(lokal)
        h = {**self._h(), "X-Upload-Content-Type": mime, "X-Upload-Content-Length": str(size)}
        fid = self._cari(induk, nama) if timpa else None
        if fid: r = requests.patch(f"{self.UPLOAD}/{fid}", headers=h, params={"uploadType": "resumable"}, json={}, timeout=60)
        else: r = requests.post(self.UPLOAD, headers=h, params={"uploadType": "resumable"}, json={"name": nama, "parents": [induk]}, timeout=60)
        r.raise_for_status()
        with open(lokal, "rb") as f:
            r = requests.put(r.headers["Location"], data=f, headers={"Content-Type": mime, "Content-Length": str(size)}, timeout=3600)
        r.raise_for_status(); return r.json()["id"]
    def baca_teks(self, path):
        folder_path, _, nama = path.rpartition("/"); fid = self._cari(self.folder(folder_path), nama)
        if not fid: return None
        r = requests.get(f"{self.FILES}/{fid}", headers=self._h(), params={"alt": "media"}, timeout=60); r.raise_for_status(); return r.text

def _siapkan_drive():
    if not KIRIM_KE_DRIVE: return print("[drive] KIRIM_KE_DRIVE mati: hasil hanya di Colab.")
    if METODE == "api":
        try:
            from google.colab import userdata
            api = _DriveAPI(*(userdata.get(k) for k in ("GDRIVE_CLIENT_ID", "GDRIVE_CLIENT_SECRET", "GDRIVE_REFRESH_TOKEN")))
            api.folder(f"{DRIVE_DIR}/notebook")
            _drive.update(mode="api", api=api); return print(f"[drive] Google Drive API tersambung. Setiap hasil otomatis terkirim ke MyDrive/{DRIVE_DIR}/hasil/")
        except Exception as e:
            print(f"[drive] API Drive belum bisa dipakai ({str(e)[:200]}), pindah ke drive.mount.")
            print("        Isi Secrets GDRIVE_CLIENT_ID / GDRIVE_CLIENT_SECRET / GDRIVE_REFRESH_TOKEN dari `node scripts/gdrive.mjs colab-secrets` (token habis -> `node scripts/gdrive.mjs login` dulu).")
    try:
        if not os.path.ismount("/content/drive"):
            from google.colab import drive; drive.mount("/content/drive")
        os.makedirs(f"{MOUNT_ROOT}/notebook", exist_ok=True)
        _drive.update(mode="mount"); print(f"[drive] drive.mount tersambung. Setiap hasil otomatis terkirim ke MyDrive/{DRIVE_DIR}/hasil/")
    except Exception as e:  # izin ditolak / gagal: AI tetap jalan, hasil hanya di Colab
        print("[drive] Google Drive tidak tersambung, hasil hanya tersimpan di Colab:", e)

def drive_aktif():
    return KIRIM_KE_DRIVE and _drive["mode"] is not None

def _tulis(lokal, rel, timpa=False):
    """Kirim satu file lokal ke MyDrive/Mr-Mak-Colab/<NAMA_AI>/<rel> lewat API (atau drive.mount bila API tidak bisa)."""
    if _drive["mode"] == "api": return _drive["api"].upload(lokal, f"{DRIVE_DIR}/{rel}", timpa)
    tujuan = f"{MOUNT_ROOT}/{rel}"; os.makedirs(os.path.dirname(tujuan), exist_ok=True); shutil.copyfile(lokal, tujuan)

def _waktu():
    wib = datetime.timezone(datetime.timedelta(hours=7))
    return datetime.datetime.now(wib).strftime("%Y-%m-%d_%H-%M-%S")

def _notebook():
    from google.colab import _message
    nb = _message.blocking_request("get_ipynb", timeout_sec=30)["ipynb"]
    for cell in nb.get("cells", []):
        if cell.get("cell_type") == "code":
            cell["outputs"], cell["execution_count"] = [], None
    return nb

def _catat(baris):
    """Tambah satu baris ke riwayat.md (salinan lokal yang diawali dari isi Drive), lalu kirim ulang."""
    if not os.path.exists(_LOG):
        lama = None
        try:
            if _drive["mode"] == "api": lama = _drive["api"].baca_teks(f"{DRIVE_DIR}/riwayat.md")
            elif os.path.exists(f"{MOUNT_ROOT}/riwayat.md"): lama = open(f"{MOUNT_ROOT}/riwayat.md", encoding="utf-8").read()
        except Exception as e: print("[drive] riwayat.md lama tidak terbaca:", e)
        with open(_LOG, "w", encoding="utf-8") as f:
            f.write(lama or f"# Riwayat {NAMA_AI}\n\n| Waktu (WIB) | Notebook | Hasil | Catatan |\n| --- | --- | --- | --- |\n")
    with open(_LOG, "a", encoding="utf-8") as f: f.write(baris)
    _tulis(_LOG, "riwayat.md", timpa=True)

def simpan_ke_drive(catatan="", diam=False, files=None, notebook=True):
    """Kirim ke Drive. files=None: semua file baru di FOLDER_HASIL; files=[path, ...]: hanya file itu
    (dipanggil UI setiap kali selesai generate). Hasil: daftar lokasi Drive yang baru terkirim."""
    if not drive_aktif(): return []
    with _kunci_drive:
        waktu, nama_nb, baru = _waktu(), None, []
        if notebook:
            try:
                nb = _notebook()
                h = hashlib.sha256(json.dumps([c.get("source") for c in nb.get("cells", [])], ensure_ascii=False).encode()).hexdigest()
                if h != _riwayat["hash"]:
                    nama_nb = f"{NAMA_AI}_{waktu}.ipynb"; tmp = f"/content/{nama_nb}"
                    with open(tmp, "w", encoding="utf-8") as f: json.dump(nb, f, ensure_ascii=False, indent=1)
                    _tulis(tmp, f"notebook/{nama_nb}"); os.remove(tmp)
                    _riwayat["hash"] = h
            except Exception as e:
                print("[drive] notebook tidak terkirim:", e)
        if files is None:
            files = [os.path.join(a, n) for a, _, fs in os.walk(FOLDER_HASIL) for n in fs]
        for sumber in (os.path.abspath(p) for p in files):
            try:
                if not os.path.isfile(sumber): continue
                tanda = (os.path.getsize(sumber), os.path.getmtime(sumber))
                if _riwayat["files"].get(sumber) == tanda: continue
                rel = os.path.relpath(sumber, FOLDER_HASIL)
                if rel.startswith(".."): rel = os.path.basename(sumber)
                rel = rel.replace(os.sep, "/")
                _tulis(sumber, f"hasil/{waktu}/{rel}")
                _riwayat["files"][sumber] = tanda
                baru.append(f"hasil/{waktu}/{rel}")
            except Exception as e:
                print(f"[drive] gagal mengirim {sumber}:", e)
        if not (nama_nb or baru or catatan): return []
        try: _catat(f"| {waktu} | {nama_nb or '-'} | {'<br>'.join(b.replace('|', '/') for b in baru) or '-'} | {catatan.replace('|', '/') or '-'} |\n")
        except Exception as e: print("[drive] riwayat.md tidak terkirim:", e)
        lokasi = [f"MyDrive/{DRIVE_DIR}/{b}" for b in baru]
        if not diam: print("[drive] terkirim:", *(lokasi or [f"MyDrive/{DRIVE_DIR}/riwayat.md"]), sep="\n  ")
        return lokasi

def _kirim(paths):
    """Dipakai fungsi generate: kirim file hasil ke Drive tanpa pernah menggagalkan generate."""
    try: return simpan_ke_drive(files=list(paths), notebook=False, diam=True)
    except Exception as e:
        print("[drive] gagal kirim:", e); return []

def _otomatis(result):
    try: simpan_ke_drive(diam=True)
    except Exception as e: print("[drive] gagal menyimpan:", e)

_siapkan_drive()
ip = get_ipython()
for fn in list(ip.events.callbacks["post_run_cell"]):
    if getattr(fn, "__name__", "") == "_otomatis": ip.events.unregister("post_run_cell", fn)
ip.events.register("post_run_cell", _otomatis)
if drive_aktif(): simpan_ke_drive("riwayat dimulai", diam=True)

# %%
#@title 1. Instal (±7 menit pertama kali, progres dalam persen)
#@markdown Memakai torch bawaan Colab. Ekstensi CUDA dikompilasi untuk T4; bobot TRELLIS diunduh bersamaan.
import os, re, subprocess, time, torch
from IPython.display import HTML, display
assert torch.cuda.is_available(), "GPU belum aktif: Runtime → Change runtime type → T4 GPU, lalu Run all lagi."

SCRIPT = r"""
set -e
trap 'echo "INSTALL_FAILED baris $LINENO"' ERR
cd /content
echo "@@ clone"
[ -d TRELLIS ] || git clone -q --recurse-submodules https://github.com/microsoft/TRELLIS.git
cd TRELLIS && git checkout -q 193e0502b5cb3eb5997ec457d5340e95d09b158e && git submodule update -q --init --recursive && cd ..
(  # unduh bobot TRELLIS, DINOv2 dan u2net sambil kompilasi berjalan
  python -c "from huggingface_hub import snapshot_download as s; s('microsoft/TRELLIS-image-large', allow_patterns=['pipeline.json','ckpts/ss_dec_*','ckpts/ss_flow_*','ckpts/slat_dec_*','ckpts/slat_flow_*'])"
  mkdir -p /root/.cache/torch/hub/checkpoints /root/.u2net
  D=/root/.cache/torch/hub/checkpoints/dinov2_vitl14_reg4_pretrain.pth
  [ -s $D ] || wget -q -O $D https://dl.fbaipublicfiles.com/dinov2/dinov2_vitl14/dinov2_vitl14_reg4_pretrain.pth
  U=/root/.u2net/u2net.onnx
  [ -s $U ] || wget -q -O $U https://github.com/danielgatis/rembg/releases/download/v0.0.0/u2net.onnx
) > /content/prefetch.log 2>&1 &
PREFETCH=$!
python -c "import torch,torchvision;print(f'torch=={torch.__version__}\ntorchvision=={torchvision.__version__}')" > /content/constraints.txt
export PIP_CONSTRAINT=/content/constraints.txt
echo "@@ deps"
uv pip install --system -q pillow imageio imageio-ffmpeg tqdm easydict opencv-python-headless scipy ninja \
  rembg onnxruntime trimesh xatlas pyvista pymeshfix igraph transformers diffusers accelerate gradio==5.* \
  "git+https://github.com/EasternJournalist/utils3d.git@9a4eb15e4021b67b12c460c7057d642626897ec8"
echo "@@ spconv"
uv pip install --system -q spconv-cu126==2.3.8
pip uninstall -y -q xformers 2>/dev/null || true   # tidak cocok dengan torch Colab; diganti glue SDPA di sel 2
export TORCH_CUDA_ARCH_LIST="7.5" MAX_JOBS=2        # 2 job: RAM Colab gratis cuma 12 GB
echo "@@ nvdiffrast"
python -c "import importlib.metadata as m; assert m.version('nvdiffrast') >= '0.4'" 2>/dev/null || \
  pip install -v --no-build-isolation --force-reinstall --no-deps git+https://github.com/NVlabs/nvdiffrast.git@v0.4.0
echo "@@ dgr"
if ! python -c "import diff_gaussian_rasterization" 2>/dev/null; then
  rm -rf /tmp/ext && mkdir -p /tmp/ext && git clone -q --recursive https://github.com/autonomousvision/mip-splatting.git /tmp/ext/mip-splatting
  DGR=/tmp/ext/mip-splatting/submodules/diff-gaussian-rasterization
  sed -i '1i #include <cstdint>' $DGR/cuda_rasterizer/rasterizer_impl.h
  pip install -v --no-build-isolation $DGR
fi
echo "@@ prefetch"
wait $PREFETCH
echo INSTALL_DONE
"""
STAGES = {"clone": (0, 4, "Mengunduh kode TRELLIS"), "deps": (4, 14, "Instal paket Python"),
          "spconv": (14, 17, "Instal spconv"), "nvdiffrast": (17, 62, "Kompilasi nvdiffrast"),
          "dgr": (62, 88, "Kompilasi rasterizer"), "prefetch": (88, 99, "Menunggu unduhan bobot TRELLIS")}

open("/content/install.sh", "w").write(SCRIPT)
log_path = "/content/install.log"
proc = subprocess.Popen(["bash", "/content/install.sh"], stdout=open(log_path, "w"), stderr=subprocess.STDOUT)
bar, t0 = display(HTML(""), display_id=True), time.time()
while True:
    done = proc.poll() is not None
    log = open(log_path, errors="ignore").read()
    marks = re.findall(r"^@@ (\w+)$", log, re.M)
    stage = marks[-1] if marks else "clone"
    a, b, desc = STAGES[stage]
    steps = re.findall(r"\[(\d+)/(\d+)\]", log.split(f"@@ {stage}")[-1])
    frac = int(steps[-1][0]) / int(steps[-1][1]) if steps else 0
    pct = 100 if "INSTALL_DONE" in log else int(a + (b - a) * frac)
    m, s = divmod(int(time.time() - t0), 60)
    bar.update(HTML(f"<progress value='{pct}' max='100' style='width:360px'></progress> "
                    f"<b>{pct}%</b> · {'Selesai' if pct == 100 else desc} · {m}:{s:02d}"))
    if done: break
    time.sleep(2)
if proc.returncode != 0 or "INSTALL_DONE" not in log:
    print("\n".join(log.splitlines()[-30:]))
    raise RuntimeError("Instalasi gagal — log lengkap di /content/install.log")

# %%
#@title 2. Muat AI (±1 menit)
#@markdown Glue kecil (tanpa mengubah model TRELLIS): stub `kaolin`, `open3d` opsional, dan `xformers.ops`
#@markdown diganti `torch.scaled_dot_product_attention` (xformers tidak cocok dengan torch Colab, flash-attn tidak jalan di T4).
import sys, gc, pathlib, imageio
S = pathlib.Path("/content/stubs")
(S / "kaolin/utils").mkdir(parents=True, exist_ok=True)
(S / "kaolin/__init__.py").write_text("")
(S / "kaolin/utils/__init__.py").write_text("")
(S / "kaolin/utils/testing.py").write_text("def check_tensor(*a, **k):\n    return True\n")
(S / "xformers/ops").mkdir(parents=True, exist_ok=True)
(S / "xformers/__init__.py").write_text("")
(S / "xformers/ops/__init__.py").write_text('''
import torch.nn.functional as F
from . import fmha

def memory_efficient_attention(q, k, v, attn_bias=None):
    """Pengganti xformers: q, k, v berbentuk [B, N, H, C]."""
    if attn_bias is not None:
        return attn_bias._attend(q, k, v)
    return F.scaled_dot_product_attention(q.transpose(1, 2), k.transpose(1, 2), v.transpose(1, 2)).transpose(1, 2)
''')
(S / "xformers/ops/fmha.py").write_text('''
import torch
import torch.nn.functional as F

def _sdpa(q, k, v, mask=None):  # [B, L, H, C]
    return F.scaled_dot_product_attention(q.transpose(1, 2), k.transpose(1, 2), v.transpose(1, 2),
                                          attn_mask=mask).transpose(1, 2)

def _pack(x, lens, L):  # [M, H, C] -> [B, L, H, C]
    dev = x.device
    n = torch.tensor(lens, device=dev)
    b = torch.repeat_interleave(torch.arange(len(lens), device=dev), n)
    pos = torch.arange(x.shape[0], device=dev) - (torch.cumsum(n, 0) - n)[b]
    out = x.new_zeros(len(lens), L, *x.shape[1:])
    out[b, pos] = x
    return out, b, pos

class BlockDiagonalMask:
    """Attention per segmen (varlen) seperti xformers BlockDiagonalMask."""
    def __init__(self, q_seqlen, kv_seqlen):
        self.q = [int(s) for s in q_seqlen]
        self.kv = [int(s) for s in kv_seqlen]

    @classmethod
    def from_seqlens(cls, q_seqlen, kv_seqlen=None):
        return cls(q_seqlen, kv_seqlen if kv_seqlen is not None else q_seqlen)

    def _attend(self, q, k, v):  # [1, M, H, C]
        q, k, v = q[0], k[0], v[0]
        B = len(self.q)
        if B == 1:
            return _sdpa(q[None], k[None], v[None])
        if len(set(self.q)) == 1 and len(set(self.kv)) == 1:   # semua segmen sama panjang
            out = _sdpa(q.view(B, self.q[0], *q.shape[1:]), k.view(B, self.kv[0], *k.shape[1:]),
                        v.view(B, self.kv[0], *v.shape[1:]))
            return out.reshape(1, -1, *out.shape[2:])
        qp, b, pos = _pack(q, self.q, max(self.q))
        kp, _, _ = _pack(k, self.kv, max(self.kv))
        vp, _, _ = _pack(v, self.kv, max(self.kv))
        mask = torch.arange(kp.shape[1], device=q.device)[None] < torch.tensor(self.kv, device=q.device)[:, None]
        return _sdpa(qp, kp, vp, mask[:, None, None, :])[b, pos][None]
''')
t2 = pathlib.Path("/content/TRELLIS/trellis/pipelines/trellis_text_to_3d.py")
src = t2.read_text()
if "__future__" not in src:
    t2.write_text("from __future__ import annotations\n" + src.replace(
        "import open3d as o3d\n", "try:\n    import open3d as o3d\nexcept ImportError:\n    o3d = None\n", 1))

os.environ.update(ATTN_BACKEND="sdpa", SPARSE_ATTN_BACKEND="xformers", SPCONV_ALGO="native",
                  CUMM_DISABLE_JIT="1", SPCONV_DISABLE_JIT="1")   # cumm/spconv: pakai inti jadi, jangan kompilasi ulang
for p in ["/content/TRELLIS", "/content/stubs"]:
    if p not in sys.path: sys.path.insert(0, p)
import numpy as np
from PIL import Image
from trellis.pipelines import TrellisImageTo3DPipeline
from trellis.utils import render_utils, postprocessing_utils
from huggingface_hub import hf_hub_download, snapshot_download

trellis = TrellisImageTo3DPipeline.from_pretrained("microsoft/TRELLIS-image-large")
trellis.cuda()
os.makedirs("/content/output", exist_ok=True)

def _p(progress, span, frac, desc):
    if progress is not None:
        progress(span[0] + (span[1] - span[0]) * frac, desc=desc)

def image_to_3d(images, seed=0, ss_steps=12, slat_steps=12, simplify=0.95, texture_size=1024,
                remove_bg=True, name=None, progress=None, span=(0.0, 1.0)):
    """images: PIL.Image atau list PIL.Image (objek utuh yang sama dari beberapa sudut).
    Hasil: (path .glb, path video putar .mp4, gambar input yang sudah dibersihkan)."""
    if not isinstance(images, (list, tuple)): images = [images]
    t0 = time.time()
    ss = dict(steps=int(ss_steps), cfg_strength=7.5)
    sl = dict(steps=int(slat_steps), cfg_strength=3.0)
    _p(progress, span, 0.02, "Membentuk 3D")
    with torch.no_grad():
        if len(images) == 1:
            out = trellis.run(images[0], seed=int(seed), formats=["gaussian", "mesh"], preprocess_image=remove_bg,
                              sparse_structure_sampler_params=ss, slat_sampler_params=sl)
        else:
            out = trellis.run_multi_image(images, seed=int(seed), formats=["gaussian", "mesh"],
                                          preprocess_image=remove_bg, mode="stochastic",
                                          sparse_structure_sampler_params=ss, slat_sampler_params=sl)
    _p(progress, span, 0.6, "Membuat mesh & tekstur")
    glb = postprocessing_utils.to_glb(out["gaussian"][0], out["mesh"][0], simplify=simplify,
                                      texture_size=int(texture_size), verbose=progress is not None)
    name = name or time.strftime("model_%Y%m%d_%H%M%S")
    glb_path, vid_path = f"/content/output/{name}.glb", f"/content/output/{name}.mp4"
    glb.export(glb_path)
    _p(progress, span, 0.95, "Render video pratinjau")
    imageio.mimsave(vid_path, render_utils.render_video(out["gaussian"][0], num_frames=60)["color"], fps=20)
    clean = trellis.preprocess_image(images[0]) if remove_bg else images[0]
    png_path = f"/content/output/{name}.png"
    clean.save(png_path)
    del out; gc.collect(); torch.cuda.empty_cache()
    _p(progress, span, 0.98, "Mengirim ke Google Drive")
    global drive_terakhir
    drive_terakhir = _kirim([glb_path, vid_path, png_path]) if "_kirim" in globals() else []
    _p(progress, span, 1.0, "Selesai")
    print(f"Selesai {time.time()-t0:.0f} dtk → {glb_path} | {len(glb.vertices)} verteks, {len(glb.faces)} segitiga")
    if drive_terakhir: print("Terkirim ke Drive:", *drive_terakhir, sep="\n  ")
    else: print("Belum terkirim ke Drive (lihat pesan sel 0 (isi Secrets GDRIVE_* atau izinkan Google Drive)).")
    return glb_path, vid_path, clean

# Teks → gambar: SDXL-Lightning 4 langkah. Diunduh saat teks → 3D pertama kali dipakai, dimuat langsung
# ke GPU, lalu dilepas lagi supaya TRELLIS punya VRAM cukup (RAM Colab gratis cuma 12 GB).
SDXL = "stabilityai/stable-diffusion-xl-base-1.0"
STYLE = ", single object, whole object fully visible, centered, plain white background, 3D render, game asset, soft studio lighting"

def load_sdxl():
    from diffusers import StableDiffusionXLPipeline, UNet2DConditionModel, EulerDiscreteScheduler, AutoencoderKL
    from safetensors.torch import load_file
    from accelerate import init_empty_weights
    snapshot_download(SDXL, allow_patterns=["model_index.json", "scheduler/*", "tokenizer*/*", "unet/config.json",
                      "text_encoder/config.json", "text_encoder/model.fp16.safetensors",
                      "text_encoder_2/config.json", "text_encoder_2/model.fp16.safetensors"])
    lightning = hf_hub_download("ByteDance/SDXL-Lightning", "sdxl_lightning_4step_unet.safetensors")
    with init_empty_weights():
        unet = UNet2DConditionModel.from_config(UNet2DConditionModel.load_config(SDXL, subfolder="unet"))
    unet.load_state_dict(load_file(lightning, device="cuda"), assign=True)
    vae = AutoencoderKL.from_pretrained("madebyollin/sdxl-vae-fp16-fix", torch_dtype=torch.float16).to("cuda")
    pipe = StableDiffusionXLPipeline.from_pretrained(SDXL, unet=unet.to(torch.float16), vae=vae,
                                                     torch_dtype=torch.float16, variant="fp16").to("cuda")
    pipe.scheduler = EulerDiscreteScheduler.from_config(pipe.scheduler.config, timestep_spacing="trailing")
    pipe.vae.enable_tiling()
    return pipe

def text_to_image(prompt, seed=0, size=1024, progress=None, span=(0.0, 1.0)):
    _p(progress, span, 0.0, "Memuat SDXL (pertama kali mengunduh ±7 GB)")
    pipe = load_sdxl()
    try:
        _p(progress, span, 0.7, "Membuat gambar dari teks")
        g = torch.Generator("cuda").manual_seed(int(seed))
        img = pipe(prompt + STYLE, num_inference_steps=4, guidance_scale=0, generator=g, width=size, height=size).images[0]
    finally:
        del pipe; gc.collect(); torch.cuda.empty_cache()
    return img

def text_to_3d(prompt, seed=0, progress=None, **kw):
    img = text_to_image(prompt, seed, progress=progress, span=(0.0, 0.25))
    return image_to_3d(img, seed=seed, progress=progress, span=(0.25, 1.0), **kw) + (img,)

print(f"AI siap | VRAM terpakai {torch.cuda.memory_allocated()/1e9:.1f} GB")

# %%
#@title 3. Tampilan Gradio (Teks → 3D · Gambar → 3D · Banyak gambar → 3D)
#@markdown UI tampil **di bawah sel ini** (privat, hanya akun Anda). Centang `LINK_PUBLIK` hanya bila perlu
#@markdown dibuka di HP — link `gradio.live` bisa dipakai siapa pun yang memilikinya (±72 jam).
LINK_PUBLIK = False #@param {type:"boolean"}
import gradio as gr
gr.close_all()   # tutup UI lama bila sel ini dijalankan ulang

def _info_drive():
    d = globals().get("drive_terakhir") or []
    if d: gr.Info("Terkirim ke Google Drive: " + os.path.dirname(d[0]) + "/", duration=8)
    else: gr.Warning("Belum terkirim ke Google Drive: lihat pesan sel 0 (isi Secrets GDRIVE_* atau izinkan Google Drive).")

def ui_text(prompt, seed, quality, tex, progress=gr.Progress(track_tqdm=True)):
    glb, vid, clean, img = text_to_3d(prompt, seed=seed, ss_steps=quality, slat_steps=quality, texture_size=tex, progress=progress)
    _info_drive()
    return img, vid, glb, glb

def ui_image(img, seed, quality, tex, rembg_on, progress=gr.Progress(track_tqdm=True)):
    glb, vid, clean = image_to_3d(img, seed=seed, ss_steps=quality, slat_steps=quality, texture_size=tex,
                                  remove_bg=rembg_on, progress=progress)
    _info_drive()
    return clean, vid, glb, glb

def ui_multi(files, seed, quality, tex, progress=gr.Progress(track_tqdm=True)):
    imgs = [Image.open(f if isinstance(f, str) else f.name).convert("RGBA") for f in files]
    glb, vid, clean = image_to_3d(imgs, seed=seed, ss_steps=quality, slat_steps=quality, texture_size=tex, progress=progress)
    _info_drive()
    return clean, vid, glb, glb

def settings():
    seed = gr.Number(0, label="Seed (ganti untuk variasi)", precision=0)
    q = gr.Slider(8, 50, 12, step=1, label="Langkah sampling (lebih tinggi = lebih detail, lebih lama)")
    tex = gr.Radio([512, 1024, 2048], value=1024, label="Ukuran tekstur")
    return seed, q, tex

def outputs():
    with gr.Row():
        a = gr.Image(label="Gambar input", height=280)
        v = gr.Video(label="Pratinjau putar", height=280, autoplay=True)
    return [a, v, gr.Model3D(label="Model 3D (.glb)", height=420), gr.File(label="Unduh .glb")]

with gr.Blocks(title="Mr. Mak AI 3D") as demo:
    gr.Markdown("## Mr. Mak AI 3D — TRELLIS + SDXL-Lightning\nHasil: file **.glb** bertekstur, siap dibuka di Blender / Roblox Studio. "
                "Setiap hasil otomatis terkirim ke Google Drive `MyDrive/Mr-Mak-Colab/ai-3d/hasil/`.")
    with gr.Tab("Teks → 3D"):
        p = gr.Textbox(label="Deskripsi objek (bahasa Inggris paling bagus)", value="a wooden treasure chest with iron bands")
        s1 = settings(); b1 = gr.Button("Buat 3D", variant="primary"); o1 = outputs()
        b1.click(ui_text, [p, *s1], o1)
    with gr.Tab("Gambar → 3D"):
        i = gr.Image(type="pil", image_mode="RGBA", label="Satu gambar objek")
        r = gr.Checkbox(True, label="Hapus latar belakang otomatis")
        s2 = settings(); b2 = gr.Button("Buat 3D", variant="primary"); o2 = outputs()
        b2.click(ui_image, [i, *s2, r], o2)
    with gr.Tab("Banyak gambar → 3D"):
        fs = gr.File(file_count="multiple", file_types=["image"], label="2–4 gambar objek utuh yang sama dari sudut berbeda")
        s3 = settings(); b3 = gr.Button("Buat 3D", variant="primary"); o3 = outputs()
        b3.click(ui_multi, [fs, *s3], o3)

demo.queue(default_concurrency_limit=1)
if LINK_PUBLIK:
    demo.launch(share=True, debug=False)
else:
    # Gradio menulis URL file hasil sebagai localhost; root_path = alamat proxy Colab supaya gambar, video dan .glb tampil.
    from google.colab.output import eval_js
    root = eval_js("google.colab.kernel.proxyPort(7860)").rstrip("/")
    demo.launch(share=False, inline=True, height=1100, server_port=7860, root_path=root, debug=False)

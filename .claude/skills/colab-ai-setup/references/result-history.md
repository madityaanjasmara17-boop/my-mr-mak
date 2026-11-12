# Result history in Colab (the user picks what to keep)

Every Colab AI keeps a **history of its results inside the Colab runtime** and
sends nothing anywhere by itself: no Google Drive, no upload, no automatic
download. The user looks at the history and **chooses which results to keep**;
only those are downloaded.

```
/content/riwayat/
  riwayat.json                         one entry per generate: number, time, note, files
  001_<YYYY-MM-DD_HH-MM-SS>/…          the files that generate produced (copies)
  002_<YYYY-MM-DD_HH-MM-SS>/…
```

The history lives as long as the runtime. A disconnect, a GPU timeout or
Runtime → Disconnect and delete runtime deletes it, so tell the user to pick and
download what they want before the session ends. The notebook code is kept
separately on this computer by [colab-save-local](../../colab-save-local/SKILL.md)
(`tools/colab/<name>/`, with its own `history/` of notebook versions).

## Who chooses

- The **user** chooses which results to keep. The agent shows the history (the
  list in the notebook or the **Riwayat** tab) and asks; it never downloads,
  uploads or deletes results on its own pick.
- The agent may download a result only when the user picked it, or when a
  calling skill needs that output for its next step (a Whisper transcript for
  `video-watch`, masks for `img2threejs`). Downloads land in the user's
  Downloads folder through AdFree Browser; move them from there to the place the user or
  the calling skill names.
- Google Drive is not used for Colab results. `drive.mount`, the Drive API and
  the `gdrive` MCP are used for a result only when the user asks for that file to
  go to Drive.

## The cell

Add it as the **first code cell** of every Colab AI. Set `NAMA_AI` to the
`tools/colab/<name>` folder name.

```python
#@title 0. Riwayat hasil (pilih sendiri yang mau disimpan)
#@markdown Setiap hasil generate dicatat di **`/content/riwayat/`** dan **tidak dikirim ke mana pun**.
#@markdown Lihat daftarnya dengan `tampilkan_riwayat()` (atau tab **Riwayat** di UI), lalu unduh yang kamu pilih dengan `unduh_riwayat([nomor, ...])`.
#@markdown Riwayat hilang saat runtime berakhir, jadi unduh yang mau disimpan sebelum menutup.
import os, json, shutil, datetime, threading, zipfile
NAMA_AI = "nama-ai"                 # sama dengan tools/colab/<nama>
RIWAYAT_DIR = "/content/riwayat"
_INDEX = f"{RIWAYAT_DIR}/riwayat.json"
_kunci_riwayat = globals().setdefault("_kunci_riwayat", threading.Lock())
os.makedirs(RIWAYAT_DIR, exist_ok=True)

def _waktu():
    wib = datetime.timezone(datetime.timedelta(hours=7))
    return datetime.datetime.now(wib).strftime("%Y-%m-%d_%H-%M-%S")

def _baca_index():
    try:
        with open(_INDEX, encoding="utf-8") as f: return json.load(f)
    except (FileNotFoundError, json.JSONDecodeError): return []

def _tulis_index(index):
    with open(_INDEX, "w", encoding="utf-8") as f: json.dump(index, f, ensure_ascii=False, indent=1)

def catat_hasil(paths, catatan=""):
    """Dipanggil fungsi generate setelah file hasil ditulis: salin ke riwayat. Tidak pernah menggagalkan generate.
    Hasil: nomor riwayat, atau None kalau tidak ada file."""
    try:
        with _kunci_riwayat:
            index = _baca_index()
            nomor, waktu = (index[-1]["nomor"] + 1 if index else 1), _waktu()
            folder = f"{RIWAYAT_DIR}/{nomor:03d}_{waktu}"
            os.makedirs(folder, exist_ok=True)
            files = []
            for i, p in enumerate(paths):
                if not p or not os.path.isfile(p): continue
                tujuan = os.path.join(folder, os.path.basename(p))
                if os.path.exists(tujuan): tujuan = os.path.join(folder, f"{i}_{os.path.basename(p)}")
                shutil.copy2(p, tujuan); files.append(tujuan)
            if not files:
                os.rmdir(folder); return None
            index.append({"nomor": nomor, "waktu": waktu, "catatan": catatan, "files": files})
            _tulis_index(index)
            return nomor
    except Exception as e:
        print("[riwayat] gagal mencatat:", e); return None

def tampilkan_riwayat():
    """Daftar semua hasil, gambar dengan pratinjau kecil."""
    from IPython.display import display, Image
    index = _baca_index()
    if not index: print("[riwayat] belum ada hasil."); return
    for e in index:
        print(f"#{e['nomor']}  {e['waktu']}  {e['catatan'] or ''}")
        for f in e["files"]:
            print("    ", os.path.basename(f), f"({os.path.getsize(f) // 1024} KB)" if os.path.exists(f) else "(hilang)")
            if f.lower().endswith((".png", ".jpg", ".jpeg", ".webp")) and os.path.exists(f): display(Image(f, width=192))

def unduh_riwayat(nomor, ke_browser=True):
    """Kemas hasil bernomor pilihan ke satu ZIP. ke_browser=True mengunduhnya lewat browser;
    False (dipakai Gradio) hanya mengembalikan path ZIP."""
    pilih = {int(n) for n in nomor}
    entri = [e for e in _baca_index() if e["nomor"] in pilih]
    if not entri: print("[riwayat] nomor tidak ada:", sorted(pilih)); return None
    zip_path = f"/content/{NAMA_AI}_pilihan_{_waktu()}.zip"
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for e in entri:
            for f in e["files"]:
                if os.path.exists(f): z.write(f, f"{e['nomor']:03d}_{e['waktu']}/{os.path.basename(f)}")
    if ke_browser:
        from google.colab import files; files.download(zip_path)
    return zip_path

def hapus_riwayat(nomor):
    """Hapus hasil bernomor (hanya kalau pengguna memintanya, misalnya untuk mengosongkan disk)."""
    pilih = {int(n) for n in nomor}
    with _kunci_riwayat:
        index = _baca_index()
        for e in index:
            if e["nomor"] in pilih and e["files"]: shutil.rmtree(os.path.dirname(e["files"][0]), ignore_errors=True)
        _tulis_index([e for e in index if e["nomor"] not in pilih])

print(f"[riwayat] siap: {len(_baca_index())} hasil di {RIWAYAT_DIR}. Tidak ada yang dikirim otomatis.")
```

## Record each result from the generate function

Every function that writes a result calls `catat_hasil` right after writing it,
including results made from a Gradio button, and the UI shows the number:

```python
# after the file(s) are written
nomor = catat_hasil([glb_path, vid_path, png_path], catatan=prompt[:80]) if "catat_hasil" in globals() else None

# in the Gradio handler (Gradio 4+)
if nomor: gr.Info(f"Tersimpan di riwayat #{nomor}. Pilih yang mau diunduh di tab Riwayat.")
```

Save every useful output as a file before recording it, including the input
image a text → 3D step generated, so the history entry holds the whole result.

## The Riwayat tab (Gradio)

When the AI has a Gradio UI, add a tab where the user picks and downloads:

```python
def _pilihan_riwayat():
    index = _baca_index()
    pilihan = [f"{e['nomor']:03d} · {e['waktu']} · {e['catatan'] or ', '.join(os.path.basename(f) for f in e['files'])}" for e in index]
    gambar = [f for e in index for f in e["files"] if f.lower().endswith((".png", ".jpg", ".jpeg", ".webp")) and os.path.exists(f)]
    return gr.update(choices=pilihan, value=[]), gambar

def _unduh_pilihan(dipilih):
    if not dipilih: gr.Warning("Pilih dulu hasil yang mau diunduh."); return None
    return unduh_riwayat([s.split(" ")[0] for s in dipilih], ke_browser=False)

with gr.Tab("Riwayat"):
    segarkan = gr.Button("Muat ulang riwayat")
    galeri = gr.Gallery(label="Pratinjau", columns=4, height="auto")
    pilih = gr.CheckboxGroup(label="Pilih hasil yang mau disimpan")
    unduh = gr.Button("Unduh yang dipilih (ZIP)")
    berkas = gr.File(label="File unduhan")
segarkan.click(_pilihan_riwayat, outputs=[pilih, galeri])
unduh.click(_unduh_pilihan, inputs=pilih, outputs=berkas)
```

`files.download` does not work from a Gradio thread, so the tab hands the ZIP
to `gr.File` and the user clicks it.

## Rules

- Nothing is sent out of Colab by itself: no Drive cell, no `post_run_cell`
  upload hook, no Colab Secrets for Drive.
- After a test run, call `tampilkan_riwayat()` and check the new entry is there.
  Missing means the generate function does not call `catat_hasil`.
- In the report, tell the user how many results are in the history and that
  they choose which to download (`unduh_riwayat([...])` or the Riwayat tab)
  before the runtime ends.
- Only files the AI generated go into the history. Weights, pip packages,
  cloned repositories and datasets stay out of it.

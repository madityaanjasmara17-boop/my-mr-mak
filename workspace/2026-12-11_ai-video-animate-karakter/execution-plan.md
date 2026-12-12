# AI Video Animate Karakter · Execution plan

Tick an item (`- [x]`) only after it works and is checked.

## Phase 1 · Understand
- [x] Inspect user inputs (`elaina.jpg` & `animasi_tari_remaja_blocking.mp4`) and check Colab GPU/RAM limits (Tesla T4 14.6 GB VRAM, 12.7 GB RAM)
- [x] Compare open-source models and record sources in `sources.md` and decisions in `notes.md`

## Phase 2 · Build & Test in Colab
- [x] Connect to Google Colab in AdFree Browser (`colab-mcp`), switch runtime to T4 GPU, add intro + Result History (`catat_hasil`) + GPU check cells
- [ ] Install pinned dependencies and verify imports on Colab T4
- [ ] Upload `elaina.jpg` and `animasi_tari_remaja_blocking.mp4` into Colab runtime
- [ ] Build and visually test motion extractors (DWPose vs Depth Anything V2 / foreground depth) on `animasi_tari_remaja_blocking.mp4`
- [ ] Load `Wan2.1-VACE-1.3B` + Self-Forcing LoRA + subprocess UMT5 8-bit encoder, verify VRAM & speed
- [ ] Build unlimited long-video motion-transfer engine (rolling extension+control segments, permanent character reference lock, LAB color match, seam smoothing, checkpoint/resume, target-duration loop/extend, original audio mux)
- [ ] Run end-to-end full 16s generation of `elaina.jpg` following `animasi_tari_remaja_blocking.mp4`, visually inspect frames across all segments, tune if needed
- [ ] Add Gradio UI with **Riwayat** tab (select & ZIP download) and verify `tampilkan_riwayat()`

## Phase 3 · Verify & Deliver
- [ ] Run `Restart session and run all` from a clean runtime and verify every cell succeeds end-to-end
- [ ] Save final cleaned notebook to `tools/colab/ai-video-animate/ai-video-animate.ipynb` (code only, no outputs)
- [ ] Update `execution-log.md` and deliver final report with history details and download instructions

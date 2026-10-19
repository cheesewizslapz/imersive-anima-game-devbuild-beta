# Image AI on an 8 GB laptop: light models, consistent turnarounds, and training a style LoRA

**For:** Tyler. RTX 4060 laptop (8 GB VRAM, 16 GB RAM), Windows, ComfyUI 0.39 portable, Immersive Anima (Godot 4.7 anime-toon game).
**By:** research_img_writer, Oct 12 2026. Built from the eight research notes in this folder: light models, anime models (+ LoRA safety), consistency tools, training, speed, upscalers and cut-outs, image-to-3D. All seven expected notes were there, so nothing is missing. I did no web lookups of my own. Nothing was installed, downloaded or changed anywhere.
**Tags (kept from the notes):** **[S]** = a source says so. **[I]** = inference (my or a helper's reasoning). **[NV]** = not verified (blog, vendor or snippet only). A number after the tag points to the source list in §10, e.g. [S1]. **[P1]** to **[P4]** = Tyler's own Project records.
**Cost:** every model and tool below is a free download (C$0). Only the optional rented-GPU rows cost money (C$ = US$ x 1.43).

---

## 0. Bottom line

**1. Light models: swap FLUX dev for an SDXL anime model, then test two modern ones.**
- **Free first fix, no download:** stop the "spill". When the card's 8 GB fills up, Windows quietly overflows into normal RAM ("shared GPU memory"). The card reaches that RAM about 16x more slowly [I from S57], and the spill also squeezes the 16 GB the whole PC runs on [I]. One driver setting stops it (§4.1) [S55]. Tyler's records show FLUX dev pushed RAM to about 90% and froze Discord [P1]. That fits this squeeze [I].
- **Daily model: an SDXL anime checkpoint** (the Illustrious family, or Animagine XL 4.0 for the cleanest licence). It's the only one measured on his exact GPU: **15.8 s per 1024 px picture, 5.6 GB peak, no special flags** [S1].
- **Test next:** **FLUX.2 klein 4B** (Apache-2.0, 4 steps, fp8 file about 7 GB, and it can also edit from a reference picture) [S12, S13] and **Z-Image Turbo / Z-Anime** (Apache-2.0, 8 steps, fp8 about 6 GB) [S9, S11, P2]. Both were on the Oct 8 yes-list ("nothing below is adopted") [P2], and the Oct 10 records show FLUX dev in use instead [P1]. Neither has a measured time on an 8 GB card or a tested anime look [NV].
- **Side tool:** **Anima Turbo** for pure anime looks. Its pictures may go into a paid game; the model file itself never can [S15].

**2. Consistent turnarounds: climb the ladder in §2 and stop when it's good enough.**
- **Cheapest that works on 8 GB:** put all three views in **one** SDXL picture (a "charsheet" turnaround LoRA plus a depth guide rendered in Blender), so they share one seed and one look [S26; the recipe is I]. About 16-25 s a sheet [I from S1].
- **Closer to the card:** feed the card in as a reference picture: klein 4B's reference editing (core ComfyUI), or IP-Adapter (needs a custom node, so a security review first) [S12, S27, S28].
- **Best fit for a 3D game:** make the side and back guides from a real 3D shape (the helpers' Blender models, or a Hunyuan3D shape), so the geometry is right by construction [I].
- **Most faithful, but heavy:** Qwen-Image-Edit-2511 plus the Multiple-Angles LoRA (both Apache-2.0). It's a 20B model that only fits 8 GB as a 4-bit custom build, so the PC would crawl the way it does with FLUX dev [S29, S30, S32; I].

**3. Train his own style model: not yet. Yes later, as a small LoRA, never a whole model.**
- Wait until there are 30-50 approved, on-style pictures and the style is frozen. That's the same rule as the Oct 8 research ("do not train one until the style bible is frozen") [P2]. The turnaround work produces those pictures as a by-product.
- Then either one free overnight **SDXL LoRA** run on the laptop (officially possible on 8 GB, 10 GB recommended [S42]), or a rented-GPU run of about C$1 for klein 4B or Z-Image, which don't train on 8 GB [S43, S44, S45]. Renting is Tyler's money call.
- Licence catch: a LoRA inherits its base model's terms [S5, S6, S15]. Apache-2.0 bases (klein 4B, Z-Image) are the cleanest [S9, S12].

**Decisions waiting for Tyler** (nothing has been installed or changed):
1. The driver setting in §4.1 (C$0, switch it back any time).
2. The first downloads, each a `.safetensors` file from the maker's own page: one SDXL anime checkpoint, the charsheet LoRA and the ControlNet Union file. Then klein 4B fp8 and/or Z-Image fp8 for the tryout.
3. IP-Adapter: review its custom node, or skip it if klein's reference editing is good enough.
4. Hunyuan3D-2mv, which was waiting on his yes in the Oct 11 records [P4]. The turbo version of the same model is about 4-5x faster [S83].
5. Any rented GPU (money: his call, with a hard cap).

**Next step:** the one-evening tryout in §7 (C$0, about 1.5 h of laptop time).

---

## 1. Plain words

- **VRAM** = the graphics card's own memory (8 GB on his 4060). **RAM** = the PC's normal memory (16 GB).
- **Spill / shared GPU memory** = Windows overflowing VRAM into RAM instead of stopping. It works, but slowly, and it starves everything else on the PC [S55, S56].
- **Checkpoint / model** = the big file that makes pictures. **SDXL** = a 2023 family of picture models (about 3B "parameters", i.e. the model's size), still the main family for anime. **DiT** = the newer kind (FLUX.2, Z-Image, Anima, Lumina): better at reading full sentences, usually heavier.
- **Fine-tune / merge** = a model trained further on new pictures / a blend of several models.
- **fp16 / fp8 / GGUF Q4-Q8** = the same model stored at full size / half size / squeezed smaller still. Smaller files fit better but lose a little quality, and Q4 loses the most [NV61].
- **Steps** = how many clean-up passes one picture takes. **Turbo / distilled** = trained to finish in 4-12 steps instead of 20-50, so 2.5-5x fewer passes [I].
- **CFG** = how strictly the picture follows the prompt. Distilled models want about 1.
- **LoRA** = a small add-on file (10-300 MB) that teaches a model one style or character. **Trigger word** = the made-up word that switches it on.
- **ControlNet** = a guide picture the new picture must follow: a **depth** map (a grey distance picture), **OpenPose** (a stick figure) or **tile** (the picture itself, for redraws).
- **IP-Adapter** = borrows the look of a reference picture (colours, outfit), not every detail.
- **img2img / denoise / inpaint** = redraw an existing picture / how much it may change (0 to 1) / redraw only a masked part.
- **Custom node** = a ComfyUI add-on written by someone else. It runs as a program on his PC.
- **safetensors vs pickle** = `.safetensors` files hold only numbers. `.ckpt`, `.pt`, `.pth` and `.bin` ("pickle" files) can run code when they load [S92, S93].
- **NC** = non-commercial licence. **Share-alike** = anything you make from it must keep the same licence. **Apache-2.0 / MIT / BSD** = use freely, keep the notice.

---

## 2. The route ladder (cheapest first; climb only as far as you need)

```
Rung 6  Qwen-Image-Edit-2511 + Angles LoRA   most faithful, heaviest    custom build or rented GPU
Rung 5  Train a style / character LoRA         locks the look in          after 30-50 keepers
Rung 4  3D-guided sheets                       true side/back geometry    Blender model or Hunyuan shape
Rung 3  Feed the card itself                   closer to the card         klein 4B edit / IP-Adapter
Rung 2  One-image turnaround sheet             views match each other     SDXL + charsheet + depth
Rung 1  Light daily model                      fast pictures              SDXL anime, 15.8 s measured
Rung 0  Free speed fixes                       PC stays usable            spill off, launch flags
```

| Rung | Do this | Cost and downloads | What it gives | Weak spot |
|---|---|---|---|---|
| 0 | Spill off, `--reserve-vram 1.5`, close Godot/Blender/video, batch count not batch size, standard sizes (§4.1) | C$0, nothing new | The PC stays usable while it generates [I] | Doesn't make FLUX dev light, and FLUX dev's weights stay NC [P1] |
| 1 | Daily model: an SDXL anime checkpoint; try toon tags before any LoRA (§4.2) | C$0; one ~6.5 GB `.safetensors` [I] | 15.8 s per 1024 px, 5.6 GB peak [S1]; the biggest choice of LoRAs and ControlNets [I] | Tag-style prompts, weaker at reading sentences [I] |
| 2 | One-image turnaround: charsheet LoRA + ControlNet Union depth guide rendered in Blender (§4.3) | C$0; the LoRA + one Apache-2.0 ControlNet file [S26, S77] | Front, side and back that match each other, ~16-25 s [I] | Matches the card only "in spirit" [I] |
| 3 | Feed the card: (a) klein 4B reference edit, core nodes (§4.4); or (b) IP-Adapter Plus at ~0.75 on top of rung 2 (§4.3) | C$0; (a) ~7 GB fp8 file [S13]; (b) a custom node, so review first [S28] | Closer to the card's colours and gear [S27, I] | (a) 8 GB fit and anime look untested [NV]; (b) the node is frozen since Apr 2025 [S28] and small details get lost [I] |
| 4 | 3D-guided sheets: get a rough 3D shape (a helper's Blender model; Hunyuan3D-2mv fed the rung-2 sheet's views; or 2mini fed the card alone) [S81], render its true side and back depth in Blender, then run rung 2 or 3 again with that guide [I] | C$0; Hunyuan file 4.93 GB, waiting on Tyler's yes [P4] | Geometry right by construction; it plugs straight into the 3D pipeline [I] | Hunyuan: no EU/UK/South Korea, and never train on its outputs [S82] |
| 5 | Train a LoRA from 30-50 keepers (§5) | C$0 overnight (SDXL), or ~C$1 per rented round [S44, S49] | New pictures stay on-style and on-model [I] | Needs the keepers first; plan on 2-3 rounds [I] |
| 6 | Only if rungs 2-4 can't hold the likeness: Qwen-Image-Edit-2511 + Multiple-Angles LoRA (§4.8) | C$0 locally, but a 4-bit custom build (review first); or a rented 24 GB GPU at C$0.49-1.27/h [S49] | The closest match to the exact card [S29, S30] | 20B: the PC crawls like with FLUX dev [I]; back views are invented; left and right get mixed up [S31] |

For characters that already have a game model (Korvax, Gorran), the cheapest "turnaround" is a toon render of that model. Rungs 2-6 are for the cards without one yet. Rung 4 combines both: the model gives the shape, the card gives the look [I].

---

## 3. Candidates

✅ = good first pick · 🧪 = worth one test · ⚠️ = usable with a catch · ❌ = skip. Each mark is my reading of the sourced cells beside it [I].

### A. Picture models (make new pictures)

| Model | Size | VRAM on 8 GB | Speed (1024 px) | Licence | Risk for Tyler | Last update |
|---|---|---|---|---|---|---|
| ✅ **Illustrious XL v1.0 / v2.0** (OnomaAI, SDXL) | SDXL: 2.6B core, ~6.5 GB file [I] | Fits: 5.6 GB peak, no flags [S1] | **15.8 s**, 20 steps, measured on a 4060 laptop (WAI-Illustrious) [S1] | v0.1: FAIPL-1.0-SD + Onoma clauses [S2, S5]; v1.0 labelled "sdxl-license" [S3]; v2.0 labelled "creativeml-openrail-m" [S4]; full v1/v2 terms not read [NV] | Low for pictures: FAIPL claims no rights in outputs [S5]. Models built from it are share-alike, and a closed one may not be sold [S2, S5] | v0.1 May 2024, v1.0 Jul 2024 [S2, S3]; v2.0 undated |
| ✅ **Animagine XL 4.0 Opt** (Cagliostro Lab) | SDXL, 3B [S7] | Fits [I] | About SDXL speed [I]; its recipe uses 28 steps [S7] | CreativeML Open RAIL++-M: commercial use, changes and sharing allowed [S7] | Cleanest SDXL licence. Illustrious LoRAs (the charsheet one too) may not carry over [I] | 4.0: Jan 24 2025; Opt: Feb 13 2025 [S7] |
| ⚠️ **WAI-illustrious-SDXL v17** (merge) | SDXL | Fits (it's the measured one) [S1] | 15.8 s [S1] | Not shown on its page [S8]; probably Illustrious terms, plus NoobAI's no-commercial clause if NoobAI is in the mix [I] | Licence unknown until someone reads the page | undated |
| ❌ **NoobAI XL 1.1** | SDXL (Illustrious line) | Fits [I] | About SDXL [I] | FAIPL plus "We prohibit any form of commercialization ... model-generated products" [S6] | Avoid it, and merges containing it, for anything that might be sold [I] | undated |
| 🧪 **FLUX.2 klein 4B** (Black Forest Labs) | 4B, 4 steps; a separate Base version for training [S12] | Tight: fp8 ~7 GB, "8 GB minimum"; full size ~13 GB [S13]. The text encoder can run on the CPU (+1-2 s) [S13] | Not measured on 8 GB. 15-30 s with GGUF Q4 on a 4060 [NV66]; ~1 s [S13] or 4 s [NV68] on a 4090 | Apache-2.0 for the 4B only; the 9B is non-commercial [S12] | Anime look untested [NV]. Also does reference editing (rung 3) [S12] | Jan 15 2026 [S12] |
| 🧪 **Z-Image Turbo** (Alibaba Tongyi) | 6B + a Qwen3-4B text encoder [S24] | Not at full size ("fits 16 GB") [S9]; fp8 file ~6 GB [P2]; GGUF Q4_K_M 4.98 / Q6_K 5.7 / Q8_0 7.22 GB [S10] | 15-20 s fp8, 8 steps (an estimate) [NV67] | Apache-2.0 [S9] | Leans photoreal [S9]. The big text encoder adds RAM pressure [I] | ~Nov 27 2025 [S24] |
| 🧪 **Z-Anime** (community fine-tune of Z-Image) | 6B | fp8 ~6 GB; Q4_K_S 4.2 GB; Q8 6.73 GB [S11] | Not measured; 4-step and 8-step versions exist [S11] | Apache-2.0 [S11] | One secondary source; quality unbenchmarked [S11] | May 2026 [S11] |
| 🧪 **Anima Turbo** (CircleStone Labs + Comfy Org) | 2B + a Qwen3-0.6B encoder [S15] | ~7 GB unquantised [S16] | Not measured. The early preview ran ~10x slower than SDXL [S16]; Turbo uses 8-12 steps at CFG 1 [S15] | Weights non-commercial; pictures "for any purpose (including for commercial purposes)" [S15] | The model and its LoRAs must never ship inside a paid game [S15]. Weak hands, no ControlNet (preview) [S16] | May 15 2026 [S17]; a 2.9B preview from Aug 2026 needs a custom node [S25] |
| ⚠️ **Neta Lumina / NetaYume Lumina v2.0** | ~2B DiT + Gemma-2-2B [S18] | "At least 8 GB" [S18] | Not measured; 30 or 40-50 steps, so slower than SDXL [S18, I] | Apache-2.0 [S18]. NetaYume bundles the FLUX.1-dev VAE; whether that matters is unclear [NV] | Slow per picture | 2025 [S18] |
| ❌ **SD 3.5 Medium** | 2.5B | ~6 GB fp16 [NV20] | Not found | Stability Community licence (free under US$1M a year) [NV20] | Thin anime choice [NV20] | — |
| ❌ **Sana 1.6B / 0.6B** (NVIDIA) | 1.6B | "Laptop GPU" [S19] | Not found | The card says Apache-2.0 *and* "research purposes only" [S19] | Licence unclear | 0.6B in ComfyUI since Jan 2025 |

Also skip, too heavy for 8 GB or non-commercial (sources S23; several of these figures are [NV] in the light-models notes): **FLUX.1 dev** (his current model: 12B, NC weights [P1]), Chroma1-HD (8.9B), HiDream-I1 (17B), Krea 2 Turbo (12.9B), Ideogram 4.0 open weights (NC), Qwen-Image 2.1 (NC), Pony V7 (~7B; no apps or services, no companies over US$1M [S21]), NewBie Exp0.1 (NC, share-alike [S22]). "Iris-3B" appears in one blog only [NV23].

### B. Consistency and turnaround tools

| Tool | Size | VRAM on 8 GB | Speed | Licence | Risk for Tyler | Last update |
|---|---|---|---|---|---|---|
| ✅ **charsheet LoRA** ("Character Sheet / Turnaround Generator", trained on an Illustrious model) [S26] | A small LoRA | Adds little [I] | ~16-25 s per sheet with one ControlNet [I from S1] | Its Civitai page terms + the base model's licence [NV] | The sheet matches the card only "in spirit" [I] | undated |
| ✅ **ControlNet Union SDXL ProMax** (xinsir): one file for depth, pose, tile, inpaint, lineart and anime lineart [S77] | 1B [S77] | Adds 1-3 GB [NV61], so it still fits with SDXL [I] | A small add [I] | Apache-2.0 [S77] | Depth and pose quality on Illustrious untested; tile use with WAI-Illustrious is documented [S79] | undated |
| ⚠️ **IP-Adapter Plus SDXL (vit-h)** [S27] | Small | "SDXL + IP-Adapter needs 8 GB+" (a general claim) [S27, weak] | A small add [I] | Weights' licence not checked [NV] | Needs the ComfyUI_IPAdapter_plus custom node, maintenance-only since Apr 14 2025 [S28], so a review first | node frozen Apr 2025 [S28] |
| 🧪 **FLUX.2 klein 4B, edit mode** [S12] | See table A | Tight (see table A) | Not measured | Apache-2.0 [S12] | 8 GB fit untested [NV] | Jan 2026 [S12] |
| ⚠️ **Qwen-Image-Edit-2511 + fal Multiple-Angles LoRA** [S29, S30] | ~20B; the LoRA covers 96 camera angles [S30] | Only as a 4-bit Nunchaku build (stated minimum 8 GB VRAM + 16 GB RAM, for the 2509 build) [S32]; a 2511 build isn't verified [NV]. GGUF on 8 GB means Q2/Q3, soft and slow [S33] | ~30-90 s per view (a guess) [I] | Apache-2.0, both [S29, S30] | Custom node + compiled add-on, so a review first. The PC will crawl [I]. Back views are invented; left/right mix-ups reported [S31] | "2511" suggests Nov 2025 [I] |
| ⚠️ **MV-Adapter** [S36] | SDXL + adapter, 6 views at 768 px [S36] | Not stated; likely over 8 GB without offloading [I] | Not found | Apache-2.0 [S36] | Its ComfyUI node downloads weights on first run [S36], so a review first | Dec 2024 [S36] |

Skip: **PuLID / InstantID** (the InsightFace face models they need are non-commercial, and real-photo face detectors do poorly on anime faces) [S37, I]; **FLUX.1 Kontext dev** (non-commercial, 12-20 GB) [S35]; **Wonder3D** (AGPL-3.0), **Zero123++** (weights reportedly non-commercial [NV]), **SV3D** (Stability licence, likely 10+ GB [I]); **CharacterGen** and **StdGEN** (made for anime, but heavy, with no ComfyUI path) [S38].

### C. Clean-up: upscale, cut-out, repair

| Tool | Size | VRAM | Speed | Licence | Risk for Tyler | Last update |
|---|---|---|---|---|---|---|
| ✅ **RealESRGAN_x4plus_anime_6B** | 17.1 MB [S69] | Under 1 GB [I] | Near-instant [I] | BSD-3-Clause [S69] | Often shipped as `.pth` (a pickle file): use only a `.safetensors` copy [I, from memory; check the download page] | — |
| ✅ **2x-HFA2kSPAN** (anime 2x) | 8.5 MB [S70] | Under 1 GB [I] | Fast [I] | CC-BY-4.0 (credit the author) [S70] | Run it twice for 4x | — |
| ✅ **BiRefNet** (built into ComfyUI) | 0.2B, 1024 px input [S75] | ~1-2 GB [I] | — | MIT [S75] | Weaker on hair wisps, line art and held items [S74] | — |
| 🧪 **ToonOut** (BiRefNet tuned on anime) | 0.2B [I] | ~1-2 GB [I] | — | Weights MIT, data CC-BY-4.0 [S74] | Authors' own test: 99.5% pixel accuracy vs 97.8% (RMBG-2.0) and 95.3% (BiRefNet) [S74]. Not independently tested; loading in the core node and the file type not verified [NV] | Sep 2025 (arXiv 2509) [I] |
| ✅ **ControlNet Union ProMax**, tile and inpaint modes | Same file as table B | — | — | Apache-2.0 [S77] | One file does the re-render and the repair [I] | — |
| ⚠️ **AuraSR v2** | 0.6B [S72] | ~8 GB minimum (one user) [S72, anecdotal] | — | Apache-2.0 [S72] | Needs a pip install or a custom node, so a review first; hurt by JPEG artefacts [S72] | — |
| ⚠️ **Fooocus inpaint patch** | — | Fits with SDXL [S78] | — | openrail [S78] | Needs a custom node whose licence wasn't found [S78]; its files are `.patch`/`.pth` as far as I recall [I, from memory; check], which breaks the never-do rules. Use ProMax inpaint instead [I] | — |

Skip for anything shipped: 4x-UltraSharp and 4x-AnimeSharp (CC-BY-NC-SA) [S71], RMBG-2.0 (CC BY-NC) [S76], SUPIR (a non-commercial declaration; built for photos) [S73], HAT and SwinIR (photo-trained), Real-CUGAN and isnet-anime (licence unknown).

### D. Image-to-3D (a shape from the turnaround)

| Model | Size | VRAM | Speed | Licence | Risk for Tyler | Last update |
|---|---|---|---|---|---|---|
| ✅ **Hunyuan3D-2mv** (waiting on Tyler's yes [P4]) | 1.1B; one 4.93 GB `.safetensors` (skip the `.ckpt` twin) [P4] | ~6 GB for the shape; 12-16 GB with paint [S81, S89] | Baseline | Tencent Hunyuan 3D 2.0 Community [S82] | Not valid in the EU, UK or South Korea; outputs may not be used to improve other AI models; over 1M monthly users means asking Tencent [S82] | — |
| ✅ **Hunyuan3D-2mv-turbo** | 1.1B | About the same [I] | ~4-5x faster [S83, an auto-written wiki] | Same | Same. Native nodes: cfg 1.0 + a Flux guidance node [S81, S83] | — |
| ⚠️ **Hunyuan3D-2mini(-turbo)** | 0.6B | 5 GB shape [S81]; turbo "6+ GB" [S83] | Turbo ~6-7x [S83] | Same | Single picture only. Native node or wrapper is unclear (the notes disagree, §8) | — |
| 🧪 **TRELLIS.2-4B** (community GGUF build) | 4B | Official: 24 GB [S84]. GGUF: ~6-6.8 GB [NV85] | ~120 s at 1024 on a 4060 [NV85, promotional]; 17 s on an H100 [S84] | MIT [S84]; the helper models inside have their own licences [NV] | Community custom nodes, so a review first. Raw GLBs ~100 MB, and shrinking them hurt faces [S85] | May 2026 write-ups [S85] |
| 🧪 **Pixal3D** (Tencent ARC) | ~1.3B [I] | Not stated; has a low-VRAM mode [S86] | — | MIT [S86] | No ComfyUI node found [NV] | May 2026; multi-view since Sept 2026 [S86, S89] |
| ⚠️ **TripoSG** | 1.5B [S87] | "More than 8 GB" [S87] | — | MIT [S87] | Shape only; a small community node | — |
| ⚠️ **SF3D / SPAR3D** (Stability) | 1B / 2B | ~7 GB / ~6 GB in low mode [S88, S89] | Under 1 s [S88] | Stability Community (free under US$1M a year) [S88] | Textured low-poly, likely too crude for characters [I] | — |

Out: Step1X-3D (27-29 GB), Hunyuan3D-2.1 paint (21 GB), Direct3D-S2 at 1024 (~24 GB), PartPacker (non-commercial), Hunyuan 2.5/3.x (closed, hosted only) [S89].
Cloud, if ever: Hugging Face ZeroGPU gives a free account 5 GPU-minutes a day [S90]. A rented RTX 4090 costs about C$0.49/h [S91], so ~100 TRELLIS.2 models would be about C$1-2 [I].
For the toon look, the shape is what matters. Colours are flat and painted from the sheet, so a fast shape model beats a texture model [I].

---

## 4. ComfyUI settings to try

### 4.1 Launch and driver (every model): rung 0
| What | Setting |
|---|---|
| Stop the spill | NVIDIA Control Panel → Manage 3D settings → Program Settings → Add `ComfyUI_windows_portable\python_embeded\python.exe` → **CUDA - Sysmem Fallback Policy = Prefer No Sysmem Fallback** → Apply → restart ComfyUI. Needs driver 546.01 or newer [S55, S56]. Per program, so games keep normal behaviour [I]. To undo, set it back to the driver default |
| The catch | A job that truly doesn't fit now stops with "out of memory" instead of crawling [S55]. ComfyUI's own offloading usually prevents that [I] |
| Check it worked | Task Manager → Performance → GPU → "Shared GPU memory" should stay near 0 during a run [I]. One report says the setting fails on two-GPU machines, and many laptops have two GPUs, so check [S99] |
| Launch flags | Copy `run_nvidia_gpu.bat` to a new name, so the old one still works, and add `--reserve-vram 1.5` to the copy [flag S59; value I]. **Don't** add `--lowvram` (it does nothing while Dynamic VRAM is on, which is the default since about Mar 2026) [S58, S59] or `--novram` (50-70% slower) [NV61]. Add `--preview-method none` for night batches [NV61] |
| Habits | Close Godot, Blender and video tabs first; the laptop GPU also drives the screen [S1]. Use batch count, not batch size (batch size 4 at 1024 peaks at 8-12 GB) [NV61]. Stick to standard sizes 1024x1024, 832x1216 and 1216x832, because odd sizes are reported to slow klein and Z-Image "drastically" [S63, title only]. Draft at 768 px (~1.4x faster on SDXL) [S1]. Use Tiled VAE Decode only for 2048 px or upscales [NV61] |
| Skip | TeaCache (last commit Jul 2025, reported broken on current ComfyUI) [S60]; SageAttention (it can swap the Torch version in the portable build and break nodes) [S62]; torch.compile (needs Triton, which has only unofficial Windows builds) [NV100]. The built-in EasyCache node is the safe cache trick, only on 20+ step runs [I, from S60] |

### 4.2 SDXL anime picture (Illustrious / Animagine): rung 1
| Setting | Value |
|---|---|
| Nodes | Core only: Load Checkpoint → CLIP Text Encode (positive, negative) → KSampler → VAE Decode → Save Image |
| Size | 1024x1024; 832x1216 tall; 1216x832 wide [S7 lists 1024x1024 and 1152x896 among others; I] |
| Sampler / scheduler | euler_ancestral ("Euler a") [S2, S7] / normal [I] |
| Steps | 20 (the measured 15.8 s) up to 28 [S1, S2, S7] |
| CFG | 5. Illustrious range 5-7.5 [S2]; Animagine 4-7 [S7] |
| Toon prompt | Illustrious: try the plain tags `flat color, cel shading, toon style, flat shading` before any LoRA [NV: a LoRA creator's claim, seen via a search summary]. Animagine order: `1boy, <character>, ..., masterpiece, high score, great score, absurdres` [S7] |
| For cut-outs | Add `simple background, white background` [I, clean-up notes] |
| Toon LoRA (optional) | Load LoRA node, strength 0.6-1.0 (Lindeza's toon style: 1.0) [S98]. Only on the base family it was trained for [I] |
| Expect | ~15.8 s and 5.6 GB at 1024 px; a LoRA adds ~0 s; the first load adds ~10 s [S1] |

### 4.3 Turnaround sheet: rungs 2 and 3b
| Step | Setting |
|---|---|
| Guide sheet (once) | In Blender, stand the base body (or the character's own model) at 0°, 90° and 180°, side by side, and render one wide **depth** picture at 1536x768 [I]. Depth ControlNets expect near = bright, far = dark, so invert Blender's mist or Z pass [I]. Reuse the sheet for every character with that body shape [I]. Rendering the depth directly means no extra "preprocessor" node is needed [I] |
| Checkpoint | Illustrious family, which supports ControlNet, LoRA and img2img [S39]. The charsheet LoRA was trained on one (Hassaku XL) and works across Illustrious and NoobAI [S26] |
| LoRA | `charsheet` trigger, strength **0.5-0.6** for a clean turnaround (0.8-1.0 gives a busy sheet with callouts) [S26] |
| ControlNet | Union ProMax, type **depth** (the core SetUnionControlNetType node [I]), strength 0.6, ending at 0.8 of the steps: a starting point, untested [I] |
| Size | 1536x768 on Illustrious v1.0+ (native up to 1536 [S3]), or 1216x832 [I]. The LoRA itself likes 832x1216 or 1024x1024 [S26] |
| Prompt | `charsheet, multiple views, reference sheet, full body, <the card's colours and gear in words>, simple background, white background, flat color, cel shading` [trigger S26; rest I] |
| Card as reference (3b) | IP-Adapter Plus SDXL vit-h, weight 0.7-0.85, start at 0.75, fed the card's front view [S27]. A custom node: review first [S28] |
| Fix one view | Crop the view that drifted, then img2img or inpaint that view only, same seed and prompt [I] |
| Expect | ~16-25 s per sheet, under 8 GB [I from S1; ControlNet +1-3 GB NV61] |

### 4.4 FLUX.2 klein 4B (pictures + reference edit): rung 3a
| Setting | Value |
|---|---|
| Start from | The official ComfyUI klein template (core) [S14]. Whether an official *edit* template exists wasn't checked [NV] |
| File | The fp8 build (~7 GB) [S13]. If shared GPU memory climbs, use GGUF Q4_K_M (~2.6 GB) through the GGUF loader he already approved [NV61, P1] |
| Steps / CFG | 4 steps [S12]; CFG about 1, as distilled models want [I] |
| Size | 1024x1024 [S63] |
| Low VRAM | Text encoder on the CPU (+1-2 s) [S13] |
| Turnaround use | Reference = the card's front view. Prompt: "the same character, full body, seen from the back, standing straight, plain white background, flat cel-shaded colours". One view per run [I] |
| Don't | Use the 9B (non-commercial) [S12] or NVFP4 (its speed-up needs an RTX 50 card) [S12] |

### 4.5 Z-Image Turbo / Z-Anime
| Setting | Value |
|---|---|
| File | fp8 first (~6 GB) [P2, S11]; RTX 40 cards run fp8 natively [S65]. GGUF Q6_K (5.7 GB) only if it spills [S10]. Q4 loses detail [NV61] |
| Text encoder | Qwen3-4B: use an fp8 copy or let it sit on the CPU [I] |
| Steps / CFG | 8 [P2]; Z-Anime has 4-step and 8-step versions [S11]; CFG 1 [I] |
| Size | 1024x1024 [S63] |
| Anime | Base Turbo leans photoreal [S9]: use Z-Anime or a toon LoRA |
| Expect | 15-20 s with fp8 [NV67] |

### 4.6 Anima Turbo (side tool for concept art)
| Setting | Value |
|---|---|
| Files | Native: the diffusion_models, text_encoders and vae folders [S15] |
| Steps / CFG | 8-12 at CFG 1 (the card says to start with Turbo) [S15] |
| Size | 512 to 1536 px square [S15] |
| Prompt | Lowercase tags with spaces and/or two or more sentences. Weights need bigger numbers than SDXL, e.g. `(chibi:2)` [S15] |
| Rule | Pictures may go in the game; the model files and its LoRAs never ship [S15] |

### 4.7 Small crop → clean 1024 px cut-out (for cut-out cards and props)
1. Crop with ~15% margin and save as PNG, never JPEG [I; JPEG hurts upscalers, S72].
2. 4x GAN pass: RealESRGAN_x4plus_anime_6B takes 100 px to 400 px [S69] (only as `.safetensors`), or 2x-HFA2kSPAN twice [S70]. A GAN only sharpens what's there; it can't invent a face [I].
3. Resize to 1024 (Lanczos), then SDXL img2img (Illustrious) + ControlNet Union ProMax **tile**: **CN strength 0.5-0.6, denoise 0.35-0.5** [I, built from S79]. Prompt the character plus `simple background, white background, flat colour, clean lineart` [I].
4. Cut out with the built-in BiRefNet node (MIT) [S75], or ToonOut if it loads and comes as `.safetensors` [S74, NV]. Not RMBG-2.0 (NC) [S76].
5. Repair holes (between limbs and in ponytail gaps: the known failure spots [S74]) with ProMax inpaint at denoise 0.5-0.8, then cut out again [I].
6. Harden the alpha (threshold ~0.5 or a 1 px choke), drop light fringe pixels, and use alpha scissor or alpha hash in Godot [I].
Expect ~30-60 s per character, almost all of it in step 3 [I from S80].

### 4.8 Qwen-Image-Edit-2511 + Multiple-Angles LoRA: rung 6, only if needed
| Setting | Value |
|---|---|
| Parts | qwen_image_edit_2511 model + qwen_2.5_vl_7b_fp8 text encoder + the Lightning 4-step LoRA + the angle LoRA [S31] |
| Angle LoRA | Strength 0.8-1.0, start at 0.9 [S30] |
| Prompts | `<sks> back view eye-level shot medium shot`, `<sks> right side view eye-level shot medium shot` [S30] |
| Watch | Small turns keep the likeness best [S34, vendor]. Check left vs right: one user saw 45°/90° match 315°/270° [S31] |
| On 8 GB | Nunchaku 4-bit (custom node + compiled add-on → review; the 2511 build isn't verified) [S32, NV] or GGUF Q2/Q3 (soft, slow) [S33]. A rented 24 GB GPU is the cleaner way to run it [I] |

---

## 5. Should he train his own style model?

**Question:** will a home-trained style LoRA give more consistent on-style pictures than prompts and reference pictures, at a cost the 8 GB laptop can carry?
**Answer: yes later, not now** (fairly sure). A LoRA is what locks a look across many pictures [I]. It needs 30-50 approved, consistent pictures first, and the style should be frozen first [P2].

**Evidence for**
- kohya's official doc: an SDXL LoRA "can be done with 8GB GPU memory (10GB recommended)" with U-Net-only training, gradient checkpointing, cached latents and text-encoder outputs, an 8-bit or Adafactor optimizer, and dim 4-8 [S42]. *(Official primary source.)*
- An RTX 3050 with 8 GB trained an SDXL character LoRA at 512 px, batch 1, with checkpointing [S27]. *(One report.)*
- Small sets work: 15-40 pictures for a style [S44]; one user got good Z-Image results from 6-10 [S54, a user report].
- Renting is cheap: klein 4B trains in about 1 h on a 4090, about US$0.50 [S44]. RunPod 4090: US$0.34-0.74/h [S49]. About C$2-5 per finished LoRA after 3 rounds [I].
- Training on his own art and CC0 renders gives the clearest rights [S52, I].

**Evidence against**
- Not every guide agrees: a 2026 hardware guide says "SDXL LoRAs: 12 GB minimum" [S41].
- The modern models don't train on 8 GB: klein 4B officially needs 12 GB VRAM + 32 GB RAM [S43]; Z-Image works on 8 GB "only for constrained runs" at ~512 px, where "step time can become awful" [S45, snippet]; Anima reportedly needs ~10 GB at 512 px and ~14 GB at 1024 px [S48, unofficial].
- Time: about 1.5-4 h per local SDXL run with the laptop hot and busy, 2-3 rounds, so about a weekend for a usable v1 [I].
- A style learned from too few pictures copies those exact pictures [I].

**Fine print (licences)**
- An Illustrious-based LoRA counts as a modified model: share-alike if shared, and a closed one may not be sold [S2, S5]. NoobAI requires LoRAs to be open-sourced and bans commercial use [S6]. Anima LoRAs are non-commercial derivatives [S15]. klein 4B and Z-Image are Apache-2.0, the cleanest [S9, S12].
- Pictures from ChatGPT image generation: OpenAI assigns its rights in Output to the user, but bans using Output "to develop models that compete with OpenAI" [S51]. A private game-art LoRA is low risk; publishing or selling it is more risk [I]. Not legal advice.
- Hunyuan3D outputs may not be used to improve any other AI model [S82], so keep Hunyuan-guided pictures out of the training set [I]. Use Blender-guided ones.
- Civitai's on-site trainer uploads his pictures to Civitai [S50].

**How, when the time comes**
| Setting | Value |
|---|---|
| Trainer | ComfyUI's built-in TrainLoraNode (no new software; defaults rank 8, bf16, AdamW, lr 0.0005, checkpointing on, optional CPU offload; no published VRAM figures, and its docs say they were AI-written and may be wrong) [S47]. Do a 100-step smoke test first [I]. Or kohya_ss / OneTrainer: new installs, so a review first [S42, S46] |
| Base model | The same family he generates with, e.g. an Illustrious LoRA on an Illustrious base [S40] |
| 8 GB switches | U-Net only, gradient checkpointing, cache latents and text-encoder outputs, 8-bit or Adafactor optimizer, dim 4-8 [S42] |
| Pictures | 30-50 for a house style, 15-40 for one character [S44, I]. One view per picture, plain background, captioned "white background". Spread the set across characters so it learns the style, not one face [I] |
| Captions | A trigger word (e.g. `anmtoon`) first; describe everything *except* the style [S43]. WD14 tags suit SDXL anime bases, but tags like "simple background" can teach the background [S53] |
| Steps / rate | Style 1,500-2,500 steps, character 1,500-3,000; LoRA rate 8e-5 to 1e-4 (BFL's klein numbers; SDXL is similar [I]) [S43]. Save every 250 steps and pick by the sample pictures, not the last step [S44] |
| Resolution | Start at 768 px; 1024 if it fits [I] |
| Expect | 1.5-4 h overnight, plugged in [I] |

---

## 6. Never do

1. ❌ **Download from anywhere but the maker's own page** (the official Hugging Face page, or the creator's original Civitai page). Mirrors and re-uploads often drop the licence text and can be swapped [I, safety notes]. Screenshot the licence block when downloading, because licences change [I].
2. ❌ **Load anything but `.safetensors`.** `.ckpt`, `.pt`, `.pth` and `.bin` are pickle files that can run code when they load, and Hugging Face says its own scanner is "not 100% foolproof" [S92]. Safetensors holds plain data, and an audit found no code-execution flaw [S93], though it can't stop poisoned weights [S94]. For Hunyuan3D-2mv, skip the `.ckpt` twin [P4]. If an upscaler or patch only comes as `.pth`, skip it [I].
3. ❌ **Install a custom node, pip package or "speed-up" without a security review.** Tyler reads every file and does the install himself. Real cases: the ComfyUI_LLMVISION node stole files and screenshots (Jun 2024) [S95]; a poisoned Ultralytics release ran a crypto miner through popular node packs [S96]; in Mar 2026, 1,000+ internet-exposed ComfyUI installs were hijacked through a Manager flaw (CVE-2025-67303) [S97]. Already approved: ComfyUI-GGUF (city96) [P1]. Would need a review: IPAdapter_plus, Nunchaku, the MV-Adapter node, comfyui-inpaint-nodes, Hunyuan3DWrapper, the TRELLIS.2 GGUF nodes, the TripoSG node, AuraSR, the Anima-2.9B node, SageAttention, TeaCache, Triton/torch.compile.
4. ❌ **Expose ComfyUI to the network** (no `--listen`, no port forwarding). Keep it on localhost [S97, P3]. Keep the Manager off (it's off unless started with `--enable-manager`) [P2], or update it to v3.38+ if he turns it on [S97].
5. ❌ **Pip-install into the portable Python because a guide says so.** SageAttention can swap the Torch version and break nodes [S62]. If ever, use a second copy of the portable folder [S62].
6. ❌ **Use a non-commercial model to make anything that might ship,** unless its licence clearly allows commercial use of the pictures. Anima's does [S15]; for the rest, the notes didn't settle whether NC terms reach the pictures [NV]. The list: NoobAI and merges with it, FLUX.1 dev (his current one [P1]), FLUX.1 Kontext dev, FLUX.2 klein 9B, Ideogram 4 open, Qwen-Image 2.1, NewBie, RMBG-2.0, 4x-UltraSharp / AnimeSharp, SUPIR, the DMD2 and Flash speed LoRAs [S64], PartPacker, and InsightFace-based tools (PuLID, InstantID). Anima's model files never ship [S15].
7. ❌ **Ship Hunyuan3D-made meshes into the EU, UK or South Korea, or train any model on Hunyuan outputs** [S82].
8. ❌ **Add `--lowvram` / `--novram` "to be safe", or leave the spill on** [S59, NV61].
9. ❌ **Use a LoRA that copies a living artist's style or a known character** [I]. The project rule is "inspired by, never copied".
10. ✅ **Do keep a sheet per batch:** model and version, licence (with the screenshot), LoRAs, seed and date [I, safety notes]. Use the 11-point licence checklist from the Oct 7 research [P3]. A saved PNG restores its whole ComfyUI workflow, seed included [P2].

---

## 7. One-evening tryout (written before any results)

**Cost:** C$0. Cap: 2 h of laptop time. No new software, only model files Tyler approves (each a `.safetensors` from the maker's page). Do the §4.1 fixes first.

**Part A: which daily model (regression gate against SDXL)**
- Arms: (a) **SDXL Illustrious, 20 steps = the control**; (b) klein 4B fp8; (c) Z-Image Turbo fp8 or Z-Anime; optional (d) Anima Turbo; optional (e) today's FLUX dev GGUF Q4, if its workflow exists by now (not checked).
- Cases: 5 fixed subjects (a character turnaround, a prop, an environment, a UI icon, a portrait) [from the light-models notes] x 2 seeds = 10 per arm. Same content in each arm: tags for SDXL and Anima, one plain sentence for klein and Z-Image [I]. 1024 px; run each case twice and count the second, warm run [speed notes].
- Guardrails (all must hold): median 30 s or less per picture; Task Manager "Shared GPU memory" peak 0.5 GB or less; the desktop and Discord stay responsive; the licence allows pictures in a paid game.
- Primary metric: blind head-to-head against SDXL, case by case. Tyler picks the more on-style picture of each pair with the names hidden.
- Decision rule: a candidate may replace SDXL as the daily model if it passes every guardrail and loses no more cases than it wins. That means "no worse on these 10 cases", not "better".
- Stop rule: stop an arm at once if shared GPU memory passes 1 GB or the desktop freezes, and mark it failed.

**Part B: which turnaround rung**
- Cases: cards 20 (Korvax), 25 (Gorran) and 23 (Aldric, a near-human shape) x side and back views x 2 seeds = 12 views per arm. Arms: rung 2 vs rung 3a (plus 3b if IP-Adapter got reviewed).
- Checklists (from the character brief):
  - Korvax: crocodile snout; cream throat and belly; orange-red scales with darker spots; violet-blue crest down the back; long tail with violet spikes; dark-teal armour with gold trim; magenta sash; two crescent axes.
  - Gorran: faceted blue-grey slate skin; white mane and long beard; cyan eyes; ivory horns on the pauldrons (none on the head); indigo armour with orange rims; big gold-orange diamond buckle; magenta loincloth; maul with gold bands and cyan crystals.
  - Aldric: pearl-white and gold armour; sun-disc pauldrons with cyan gems; dark-teal under-suit; purple tabard with gold trim; dark skin; grey-white hair and full beard; golden greatsword with a cyan line; heater shield with a cyan sun gem.
- Primary metric: per view, items right ÷ (right + wrong), skipping items not visible from that angle; then the median over the 12 views.
- Guardrails: 60 s or less per view; no spill.
- Grader: Tyler, or a vision model from a different family than the picture models, with 3 views spot-checked by hand.
- Decision rule: use the arm with the higher median only if it also wins on at least 2 of the 3 cards. Otherwise keep rung 2, the cheapest. 12 views per arm is small, so treat the result as a lean and re-check it on the next 5 cards.

**Record:** one table with times, shared-memory peaks and scores, plus the workflow PNGs (they keep the seeds) [P2].
**Later, optional:** 5 crops through 6B vs SPAN x2 with the same tile re-render, then BiRefNet vs ToonOut [clean-up notes]; 3 sheets through Hunyuan3D-2mv vs 2mv-turbo [3D notes].

---

## 8. What's weak, where the notes disagree, what wasn't checked

**Weak**
- Only **one** speed was measured on his exact GPU (SDXL / WAI-Illustrious) [S1]. Every other speed is an estimate or comes from a different card.
- No measured 8 GB times for klein, Z-Image, Anima or Qwen-Image-Edit, and no 4060 training times at all.
- The anime look of klein and Z-Image is untested; Z-Anime is unbenchmarked.
- No independent test of anime back views exists for any turnaround tool.
- GitHub was blocked for most helpers, so READMEs, VRAM figures and issues were seen only through mirrors or titles.
- Licences come partly from secondary pages. Not read: Illustrious v1.0/v2.0 full terms, WAI's page, the Zero123++ weights licence, Real-CUGAN and isnet-anime, the IP-Adapter weights licence, and whether NetaYume's bundled FLUX VAE changes its terms.

**The notes disagree**
- **Anima speed:** the anime notes rank it "lightest, fastest" by reasoning, but the only measurement (of the preview build) was ~10x slower than SDXL [S16]. Test it before trusting it.
- **Hunyuan3D-2mini in ComfyUI:** "native" (consistency notes) vs "wrapper; native not stated" (3D notes). Native support is confirmed for 2mv and 2mv-turbo [S81].
- **SDXL LoRA training on 8 GB:** kohya's official doc says yes (10 GB recommended) [S42]; a 2026 guide says 12 GB minimum [S41].
- **Illustrious licence:** three versions carry three labels (FAIPL + Onoma clauses / "sdxl-license" / creativeml-openrail-m) [S2, S3, S4]. The light and training notes treat it all as FAIPL.
- **klein on a 4090:** ~1 s [S13] vs 4 s at fp8 [NV68]; probably different settings [I].
- **The Fooocus inpaint patch** (suggested in the clean-up notes) needs a custom node, and its files are `.patch`/`.pth` as far as I recall [I, from memory], so it fails §6. ProMax inpaint is the swap [I].
- **RealESRGAN anime 6B** is commonly shipped as `.pth` [I, from memory]: use it only as a `.safetensors` copy.

**Not checked**
- Whether "ComfyUI 0.39" meets Nunchaku's "0.3.60 or newer" (the version naming is unclear) [NV]; whether a Nunchaku build of Qwen-Image-Edit-2511 exists (the 2509 one does) [NV]; whether ToonOut loads in the core BiRefNet node [NV]; disk space for the downloads; whether FLUX dev's GGUF workflow has been built since Oct 10 [P1].
- Everything here is as of the notes (Oct 11 2026). I added no new web facts.

---

## 9. What this unlocks

- **The brick:** a "card → turnaround sheet" step. Each of the ~25 character cards gets a matching front, side and back.
- It feeds **3D shape**: Hunyuan3D-2mv takes several views [S81].
- It gives the helpers' **likeness rounds** a better reference. Hand rounds level off after about 15-20 rounds, and the lesson was to change the route rather than keep polishing [P4].
- The keepers become the **LoRA dataset** (rung 5), and the LoRA then makes the next cards' sheets on-model: the tool that builds the thing.
- The same SDXL + ControlNet Union pair also re-renders **cut-out cards** (§4.7), the only picture textures the game's look uses.

---

## 10. Sources (kept from the notes; dates where the notes gave them)

**Picture models**
1. https://lilting.ch/en/articles/comfyui-local-rtx4060-wai-illustrious (Feb 2026: a real 4060 laptop test, Windows 11, driver 576.02)
2. https://huggingface.co/OnomaAIResearch/Illustrious-xl-early-release-v0
3. https://huggingface.co/OnomaAIResearch/Illustrious-XL-v1.0
4. https://huggingface.co/OnomaAIResearch/Illustrious-XL-v2.0
5. https://freedevproject.org/faipl-1.0-sd/
6. https://huggingface.co/Laxhar/noobai-XL-1.1/blob/main/README.md
7. https://huggingface.co/cagliostrolab/animagine-xl-4.0
8. https://civitai.com/models/827184
9. https://huggingface.co/Tongyi-MAI/Z-Image-Turbo
10. https://huggingface.co/leejet/Z-Image-Turbo-GGUF
11. https://hackernoon.com/the-z-anime-model-a-full-fine-tune-of-alibabas-z-image-base-architecture (May 2026)
12. https://bfl.ai/blog/flux2-klein-towards-interactive-visual-intelligence (Jan 15 2026)
13. https://runaihome.com/blog/flux-2-self-hosting-vram-gguf-guide-2026/ (Aug 2026)
14. https://comfy.org/templates/image_flux2_klein_text_to_image
15. https://huggingface.co/circlestone-labs/Anima · https://huggingface.co/circlestone-labs/Anima/blob/main/LICENSE.md
16. https://lilting.ch/en/articles/anima-2b-anime-image-generation (Feb 2026, preview build)
17. https://www.kombitz.com/2026/05/20/anima-ai-the-new-anime-image-generator-explained/ (secondary)
18. https://huggingface.co/neta-art/Neta-Lumina · https://huggingface.co/duongve/NetaYume-Lumina-Image-2.0
19. https://huggingface.co/Efficient-Large-Model/Sana_1600M_1024px
20. https://eastondev.com/blog/it/posts/ai/20260603-stable-diffusion-model-selection-guide/
21. https://huggingface.co/purplesmartai/pony-v7-base
22. https://huggingface.co/NewBie-AI/NewBie-image-Exp0.1
23. https://comfyui-wiki.com/en/models/chroma · https://comfyui.org/en/hidream-i1-native-capabilities · https://comfyui-wiki.com/en/models/krea/krea-2 · https://blog.comfy.org/p/ideogram-4-day-0-support-in-comfyui · https://local-ai-zone.github.io/blog/local-image-generation-2026.html
24. https://comfyui-wiki.com/en/news/2025-11-27-alibaba-z-image-turbo-release
25. https://comfyui-wiki.com/en/news/2026-08-12-anima-2-9b

**Consistency and turnarounds**
26. https://civitai.com/models/2925755
27. https://lilting.ch/en/articles/novelai-precise-reference-local-ipadapter · https://dev.to/rashid_inmarketing_19a21d/maintaining-character-consistency-in-comfyui-lora-controlnet-ipadapter-5883
28. https://comfy.icu/extension/cubiq__ComfyUI_IPAdapter_plus
29. https://huggingface.co/Qwen/Qwen-Image-Edit-2511
30. https://huggingface.co/fal/Qwen-Image-Edit-2511-Multiple-Angles-LoRA
31. https://stable-diffusion-art.com/qwen-image-edit-multiple-angle-lora/
32. https://comfyui-wiki.com/en/news/2025-09-26-nunchaku-4bit-lightning-qwen-image-edit-2509-models-released
33. https://dev.to/gary_yan_86eb77d35e0070f5/qwen-image-2512-gguf-complete-guide-to-running-ai-image-generation-on-consumer-hardware-1l6c
34. https://floyo.ai/workflows/camera-angle-control-for-consistent--7slkzmmnyj18 (vendor)
35. https://runaihome.com/blog/flux-kontext-dev-local-comfyui-2026/
36. https://huggingface.co/huanngzh/mv-adapter · https://arxiv.org/abs/2412.03632 · https://www.runcomfy.com/comfyui-nodes/ComfyUI-MVAdapter
37. https://huggingface.co/guozinan/PuLID · https://replicate.com/zsxkib/instant-id/readme
38. https://huggingface.co/flamehaze1115/wonder3d-v1.0 · https://huggingface.co/sudo-ai/zero123plus-v1.2 · https://huggingface.co/stabilityai/sv3d · https://huggingface.co/spaces/VAST-AI/CharacterGen · https://arxiv.org/abs/2411.05738
39. https://techtactician.com/?p=44869
40. https://www.digitalcreativeai.net/en/post/original-character-lora-sdxl-character-training
41. https://vrlatech.com/stable-diffusion-lora-training-hardware-requirements/

**Training**
42. https://raw.githubusercontent.com/kohya-ss/sd-scripts/main/docs/train_SDXL-en.md
43. https://docs.bfl.ai/flux_2/flux2_klein_training
44. https://huggingface.co/blog/black-forest-labs/flux-2-klein-lora
45. https://www.runcomfy.com/trainer/ai-toolkit/z-image-8gb-vram-lora-training (search snippet only)
46. https://raw.githubusercontent.com/Nerogar/OneTrainer/master/README.md
47. https://docs.comfy.org/built-in-nodes/TrainLoraNode.md
48. https://huggingface.co/circlestone-labs/Anima/discussions/28 (unofficial)
49. https://www.runpod.io/pricing (its two price tables disagree; check before renting)
50. https://education.civitai.com/using-civitai-the-on-site-lora-trainer
51. https://openai.com/policies/terms-of-use/
52. https://creativecommons.org/publicdomain/zero/1.0/ · https://kenney.nl/support
53. https://eastondev.com/blog/en/posts/ai/20260828-comfyui-train-your-own-lora/
54. https://github.com/Tongyi-MAI/Z-Image/issues/36 (user report)

**Speed**
55. https://forums.guru3d.com/goto/post?id=6180414 · https://nvidia.custhelp.com/app/answers/detail/a_id/5490 (not opened directly)
56. https://discuss.pytorch.org/t/documented-fix-slow-execution-pytorch-using-gpu-shared-memory/218909
57. https://www.notebookcheck.net/NVIDIA-GeForce-RTX-4060-vs-NVIDIA-GeForce-RTX-4050-Laptop-GPU-vs-NVIDIA-GeForce-RTX-4060-Laptop-GPU_11593_11457_11455.247598.0.html
58. https://blog.comfy.org/p/dynamic-vram-in-comfyui-saving-local (Mar 25 2026, official)
59. https://docs.comfy.org/development/comfyui-server/startup-flags (official)
60. https://www.instasd.com/post/comfyui-easycache-teacache-spectrum-speedup · https://docs.comfy.org/built-in-nodes/EasyCache.md
61. https://eastondev.com/blog/en/posts/ai/20260721-comfyui-low-vram-acceleration/ (Jul 21 2026; blog estimates)
62. https://lilys.ai/it/notes/d5-render-20260219/windows-sageattention-speed-up-comfyui-guide
63. https://github.com/Comfy-Org/ComfyUI/issues/11916 (title only)
64. https://huggingface.co/Zuntan/NoobHyperDmd · https://huggingface.co/jasperai/flash-sdxl/blob/ebec059af191bae6e3d7f904d277b816235822c9/README.md
65. https://mintlify.wiki/Comfy-Org/ComfyUI/guides/performance-optimization (unofficial mirror of the ComfyUI docs)
66. https://localaimaster.com/gpu/best-ai-models-rtx-4060 (Aug 2026; timings unlabelled)
67. https://zimage.run/blog/z-image-turbo-quantized-low-vram-guide (snippet)
68. https://willitrunai.com/blog/how-to-run-flux-2-locally (snippet)

**Clean-up**
69. https://openmodeldb.info/models/4x-realesrgan-x4plus-anime-6b
70. https://openmodeldb.info/models/2x-HFA2kSPAN
71. https://openmodeldb.info/models/4x-UltraSharp · https://openmodeldb.info/models/4x-AnimeSharp
72. https://huggingface.co/fal/AuraSR-v2
73. https://huggingface.co/spaces/Upscaler/SUPIR/blob/fae2f4559b8dc6e2ae95973704b7124745162cd7/LICENSE
74. https://huggingface.co/joelseytre/toonout · https://arxiv.org/html/2509.06839v1
75. https://docs.comfy.org/tutorials/utility/remove-background-birefnet · https://huggingface.co/ZhengPeng7/BiRefNet
76. https://huggingface.co/briaai/RMBG-2.0
77. https://huggingface.co/xinsir/controlnet-union-sdxl-1.0
78. https://huggingface.co/lllyasviel/fooocus_inpaint · https://github.com/Acly/comfyui-inpaint-nodes
79. https://lr.in.psf.lt/r/StableDiffusion/s/OjR7qqwbFu (Reddit, Jul 2024, SD1.5 era) · https://www.ipentec.com/document/ai-image/stable-diffusion-upscale-using-ultimate-upscale-extension
80. https://techtactician.com/illustrious-xl-comfyui-sdxl-anime-guide-for-beginners/

**Image-to-3D**
81. https://docs.comfy.org/tutorials/3d/hunyuan3D-2
82. https://huggingface.co/tencent/Hunyuan3D-2mini/blob/main/LICENSE
83. https://deepwiki.com/Tencent/Hunyuan3D-2/7.1-performance-optimization (an auto-written wiki)
84. https://huggingface.co/microsoft/TRELLIS.2-4B
85. http://krrrl.blogspot.com/2026/05/2d-to-3d-trellis-2-on-6-gb-of-vram.html · https://trellis2.app/blog/trellis-2-low-vram (promotional)
86. https://huggingface.co/TencentARC/Pixal3D
87. https://huggingface.co/VAST-AI/TripoSG
88. https://huggingface.co/stabilityai/stable-fast-3d · https://stability.ai/membership
89. https://app.cinevva.com/guides/ai-3d-model-generation-timeline-2026 (secondary; the source of several VRAM figures)
90. https://huggingface.co/docs/hub/spaces-zerogpu
91. https://www.spheron.network/blog/runpod-vs-vastai-2026/

**Safety and LoRAs**
92. https://huggingface.co/docs/hub/security-pickle
93. https://huggingface.co/blog/safetensors-security-audit
94. https://www.swfte.com/blog/model-supply-chain-security-safetensors-hashes-licences-2026 (secondary)
95. https://gigazine.net/gsc_news/en/20240611-comfyui-llmvision-malware
96. https://blog.comfy.org/p/comfyui-statement-on-the-ultralytics-crypto-miner-situation
97. https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-workload-exposure-cryptomining-20260408/
98. https://civitai.com/models/1132089 · https://civarchive.com/models/2304661/lindezas-toon-style-lindeza (a mirror)

**Added in the check pass (speed notes)**
99. https://www.sidefx.com/forum/topic/95347 (the driver setting failing on two-GPU machines)
100. https://docs.comfy.org/built-in-nodes/TorchCompileModel.md (torch.compile on Windows)

**Tyler's Project records** (read Oct 12; a record is a lead, not proof)
- P1. `claude/status-ledger.md`, Oct 10 lines: FLUX loaded pushed RAM to ~90% and froze Discord; Tyler's yes to the ComfyUI-GGUF loader (city96, Apache 2.0) and FLUX dev Q4_K_S; FLUX dev's model licence is non-commercial; the GGUF workflow wasn't built yet.
- P2. `research/2026-10-08-garage-deep-research.md` §4.3 and the yes-list: Z-Image Turbo FP8 (~6 GB file) and FLUX.2 klein-4B listed, "nothing adopted"; "do not train one until the style bible is frozen"; ComfyUI local only, Manager off unless `--enable-manager`; a dropped PNG restores the workflow and seed.
- P3. `research/2026-10-07-creative-studio-research.md`: the 11-point safe-by-default licence checklist; keep ComfyUI on localhost.
- P4. `claude/2026-10-08-records-to-merge.md`, Oct 11 late-evening addendum: the Hunyuan3D-2mv download is one 4.93 GB `.safetensors` (skip the `.ckpt` twin), waiting on Tyler's yes; lesson: hand-built likeness levels off after ~15-20 rounds, so change the route.

*Finish check: neutral 1 hit (fixed: one finance word reworded), leaks 0, visuals OK (the ✅/🧪/⚠️/❌ marks are labelled as judgements), delivered yes (this file reads back), ask met yes. Also checked: all 126 URLs trace to the notes, and every source number is both listed and cited.*

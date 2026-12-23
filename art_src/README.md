# Blender Kaynak Dosyaları (`art_src/`)

Bu klasör özgün Blender (`.blend`) kaynak dosyaları içindir. Oyuna aktarılan `.glb` dosyaları `game/art/` altına konur.

## Ortak Kurallar
- **Ölçek:** 1 Blender birimi = 1 metre (`1 m`)
- **Eksen:** Yukarı `+Y`, karakterin mantıksal ilerisi `−Z`
- **Kökler:** Karakter kökü ayak ortasında `(0, 0, 0)`, sopa/silah kökü avuç kavrama noktasında (`Grip`), sopa ucu `Tip`
- **İlk modeller (v0.5):**
  - `hero/hero_blockout.blend` → `game/art/hero/hero_blockout.glb` (T03)
  - `staff_base.blend` → `game/art/hero/staff_base.glb` (T06)
  - `hero/hero.blend` → `game/art/hero/hero.glb` (T13 / T16)
- `.blend1` / `.blend2` yedek dosyaları `.gitignore` ile dışlanmıştır.
- Aynı `.blend` veya `.glb` dosyasını eşzamanlı olarak tek kişi düzenlemelidir.

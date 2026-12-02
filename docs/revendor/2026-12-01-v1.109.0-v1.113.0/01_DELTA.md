Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.111.0 v1.112.0 v1.113.0)

# 01 Delta (consolidated span)

Written 2026-12-01 by item RV124-ST of the Ka0sAddonsCommonTasks run `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`,
beside this run's own bundle `docs/revendor/2026-12-01-v1.124.0/`.

The AUDIT.md re-vendor listing, run before the copy:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)   # 2026-10-31
# vendored: the provenance tag at every payload commit and every provenance roll since the horizon
# recorded: the tags named by docs/revendor/*/ folders and span lines
grep -vxF -f recorded.txt vendored.txt
```

- vendored: v1.83.0 v1.84.0 v1.85.0 v1.89.0 v1.90.0 v1.91.0 v1.92.0 v1.93.0 v1.94.0 v1.105.0 v1.106.0 v1.107.0
  v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0
- recorded: every tag above up to v1.108.0 (plus v1.78.0 to v1.82.0 from the first span)
- unrecorded: **v1.109.0** (`dabb47b`, re-cut files re-copied in `71f185f`), **v1.111.0** (`e45fb0f`),
  **v1.112.0** (`1ff1311`) and **v1.113.0** (`2507c78`, re-cut re-copied in `530ce49`), each vendored by a sweep
  with no bundle.

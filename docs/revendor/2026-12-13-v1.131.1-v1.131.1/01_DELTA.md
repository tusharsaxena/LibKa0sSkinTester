Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

# 01 Delta (consolidated span)

Written 2026-12-13 by item RV-ST of the Ka0sAddonsCommonTasks run `docs/2026-12-13-ISSUE_BATCH/`, beside this
run's own bundle `docs/revendor/2026-12-13-v1.132.0/`.

The AUDIT.md re-vendor listing, run before the copy:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)   # 2026-10-31
# vendored: the provenance tag at every payload commit and every provenance roll since the horizon
# recorded: the tags named by docs/revendor/*/ folders and span lines
grep -vxF -f recorded.txt vendored.txt
```

- unrecorded: **v1.131.1**, vendored by `5b117e5` (`RV-1311: re-vendor LibKa0s v1.131.1`: SimPanelRender
  minor 7, the session unpin gives the close mark its slot back), with no bundle.

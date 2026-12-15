# 03 Decisions

Pre-decided by the cross-repo run (`00_PLAN.md`, calls C1-C8), not interviewed:

- **B1 adopt** (FF-2): the General page's Window tab, `general.fade`, `general.fadeIn`, `general.fadeOut`,
  registered with `W.RegisterFade` in `OnInitialize`.
- **B2 adopt** (FF-2): the showroom window shows and hides through the fader, its toggle reads the logical
  state, and its Master opacity is the fader's resting alpha.
- **B3 not applicable** (FF-3): the showroom has no test or sim mode and draws no folded mode word, so there
  is nothing to replace. No issue filed: nothing is declined.

#!/bin/bash
# Installs the Claude skills (video, sound, design, writing, agent) + ECC with its hooks into ~/.claude. Never fails.
S="$HOME/.claude/skills"; T=$(mktemp -d); mkdir -p "$S"
cl() { git clone -q --depth 1 --filter=blob:none --sparse "https://github.com/$1.git" "$T/$2" && git -C "$T/$2" sparse-checkout set $3; }
put() { [ -f "$T/$1/SKILL.md" ] && mkdir -p "$S/$2" && cp -r "$T/$1/." "$S/$2/" && rm -rf "$S/$2/.git"; }
cl lemomo-ai/lemo-opuscar lemo plugin/skills/lemo-opuscar && put lemo/plugin/skills/lemo-opuscar lemo-opuscar
cl Kianzzz/xilo-opus-video xilo skills/xilo-opus-video && put xilo/skills/xilo-opus-video xilo-opus-video
W="wtt-video-director wtt-video-editor wtt-video-producer wtt-video-screenwriter wtt-code-video-studio"
cl WaterDJiang/Wattter_openSkills wtt "$(for n in $W; do printf 'wattter_skills/%s ' $n; done)"
for n in $W; do put wtt/wattter_skills/$n $n; done
for r in chuspeeism/dashi-animationstyle alchaincyf/huashu-art-motion Vincentwei1021/video-shotcraft solplum/anything2video; do
  n=${r#*/}; git clone -q --depth 1 "https://github.com/$r.git" "$T/$n" && put "$n" "$n"; done
R="painted-animation anime-cel crayon-storybook paper-cutout pixel-art video-clone motion-doctrine cut-the-curve"
cl edenfunf/reelmimic rm "$(for n in $R; do printf '.claude/skills/%s ' $n; done)"
for n in $R; do put rm/.claude/skills/$n $n; done
cl buildwithhanif/claude-animation-skill ca plugins/claude-animation/skills/claude-animation && put ca/plugins/claude-animation/skills/claude-animation claude-animation
cl liyue-aigc/xianxia-cinematic-video-director xx xianxia-cinematic-video-director && put xx/xianxia-cinematic-video-director xianxia-cinematic-video-director
git clone -q --depth 1 https://github.com/thanhthuduc99/claude-to-capcut.git "$T/c2c" && put c2c history-capcut
git clone -q --depth 1 https://github.com/mromidev/claude-animated-shorts.git "$T/cas" && put cas cartoon-3d-short
cl Vincentwei1021/mg-styles-15 mg "prompts demos harness lib assets" && mkdir -p "$S/mg-styles-15" && cp -r "$T/mg/." "$S/mg-styles-15/" && rm -rf "$S/mg-styles-15/.git" "$S/mg-styles-15/videos"
[ -d "$S/mg-styles-15" ] && cat > "$S/mg-styles-15/SKILL.md" <<'MGEOF'
---
name: mg-styles-15
description: >
  Make a short motion-design film in one of 15 proven styles, all in code (SVG/Canvas/WebGL/Three.js, Blender for 3D),
  rendered frame by frame in headless Chrome via window.renderAt(t), with a code-synthesised soundtrack, then reviewed
  with rubric.md and revised. Styles: line boil, isometric, flat vector, line art, 3D render, shape morph, sticker
  explainer, cyberpunk HUD, collage, aurora glass, Bauhaus, synthwave/VHS, pixel art, liquid, variety captions (9:16).
  Use for a motion-graphics / MG / 动态设计 film in one of these styles, a style reference with prompt and source,
  or a new style prompt from template.md. Source: github.com/Vincentwei1021/mg-styles-15 (MIT).
---
# MG Styles 15
Wraps the MIT repo Vincentwei1021/mg-styles-15 (it has no SKILL.md). The finished films (videos/, 421 MB) are left out: watch them at https://vincentwei1021.github.io/mg-styles-15/.
## Files (relative to this folder)
- prompts/NN-style.md: full production prompt per style, with its jury score.
- demos/NN-style/: full source: index.html (window.renderAt(t)), audio.py, cues.json.
- harness/render.mjs: headless-Chrome frame renderer + ffmpeg mux. harness/preview.html?demo=<film>: scrub in a browser.
- lib/audio/: shared synth + 103 instrument samples used by every audio.py.
- rubric.md: jury prompt, 7 scored dimensions + ordered fix list, then a revise prompt.
- template.md: write a NEW style: Output, Technical route, Creative seed, Signature features.
Styles: 01 flat-vector, 02 line-art, 03 isometric, 04 3d-render, 05 cel-boil, 06 collage, 07 liquid, 08 morph,
09 bauhaus, 10 synthwave, 12 aurora-glass, 18 hanazi (9:16 variety captions), 19 paperclip (sticker explainer), 20 pixel, 22 hud.
## Make a film
1. Use the whole prompt block of prompts/<style>.md as the brief.
2. Change only Creative seed (story, brand, copy, colours) and, if needed, Output (e.g. 1080x1920). Keep Signature features.
3. Build a page whose window.renderAt(t) draws any moment; synthesise sound in audio.py on the same cues.json times.
4. Render: python3 demos/<film>/audio.py; node harness/render.mjs demos/<film>. Serve from this folder's root.
   Needs Node >= 22.12 (npm install), Chrome (MG_CHROME=<path>; cloud: /opt/pw-browsers/chromium), ffmpeg, Python >= 3.11.
5. Spec: exact length, size/fps as asked, -14 LUFS, true peak <= -1 dBTP, no unintended black/static spans, hits on onsets.
6. Review with a fresh agent using rubric.md (contact sheet every 0.5 s, full-res key frames, scores 1-10), then revise.
   The originals went make -> review -> revise twice and ended at 7.57-8.21 / 10.
MGEOF
# --- batch 3: video/sound/design/writing/agent skills (skills only: no hooks, no MCP config, no API keys)
mk() { r=$1; shift; k=$(echo "$r" | tr '/' '_'); d=""; for e in "$@"; do d="$d ${e%%:*}"; done; cl "$r" "$k" "$d" || return 0
  for e in "$@"; do put "$k/${e%%:*}" "${e##*:}"; done; }
mk heygen-com/hyperframes $(for n in hyperframes hyperframes-cli hyperframes-registry media-use remotion-to-hyperframes \
  reverse-any-video slideshow style-sampling figma; do printf 'skills/%s:%s ' $n $n; done) .claude/skills/seam-craft:seam-craft .claude/skills/oversized-cursor:oversized-cursor \
  .claude/skills/captions-overlay:captions-overlay .claude/skills/changelog-video:changelog-video
mk Clipwing/skills skills/real-sfx:real-sfx skills/hyperframes-to-after-effects:hyperframes-to-after-effects
mk Leonxlnx/earshot skills/earshot:earshot skills/real-sound:real-sound
mk remotion-dev/remotion $(for n in best-practices create render studio captions multimedia elements markup maps \
  interactivity saas docs upgrade license; do printf 'packages/skills/skills/remotion-%s:remotion-%s ' $n $n; done)
mk lucasmarkes/hairline skills/hairline-create:hairline-create skills/hairline-adopt:hairline-adopt
mk pbakaus/impeccable .claude/skills/impeccable:impeccable
mk mindangg/human-skill human:human
mk NVIDIA/SkillSpector skills/skill-inspector:skill-inspector
mk microsoft/playwright-cli skills/playwright-cli:playwright-cli
mk ChromeDevTools/chrome-devtools-mcp $(for n in chrome-devtools chrome-devtools-cli a11y-debugging debug-optimize-lcp \
  memory-leak-debugging cookie-debugging inspect-in-devtools troubleshooting; do printf 'skills/%s:%s ' $n $n; done)
mk anthropics/claude-plugins-official plugins/claude-code-setup/skills/claude-automation-recommender:claude-automation-recommender
mk obra/superpowers $(for n in using-superpowers brainstorming writing-plans executing-plans subagent-driven-development \
  dispatching-parallel-agents systematic-debugging test-driven-development verification-before-completion \
  requesting-code-review receiving-code-review using-git-worktrees finishing-a-development-branch writing-skills diagnosing-superpowers; do printf 'skills/%s:%s ' $n $n; done)
mk addyosmani/agent-skills $(for n in using-agent-skills interview-me idea-refine spec-driven-development \
  planning-and-task-breakdown incremental-implementation source-driven-development constraint-driven-development \
  doubt-driven-development context-engineering frontend-ui-engineering api-and-interface-design code-review-and-quality \
  code-simplification debugging-and-error-recovery performance-optimization security-and-hardening accessibility-engineering \
  observability-and-instrumentation browser-testing-with-devtools git-workflow-and-versioning ci-cd-and-automation \
  documentation-and-adrs deprecation-and-migration shipping-and-launch; do printf 'skills/%s:%s ' $n $n; done)
mk DietrichGebert/ponytail $(for n in ponytail ponytail-review ponytail-audit ponytail-help ponytail-debt ponytail-gain; do printf 'skills/%s:%s ' $n $n; done)
mk Graphify-Labs/graphify skills/graphify:graphify
mk mvanhorn/last30days-skill skills/last30days:last30days
mk ayghri/i-have-adhd skills/i-have-adhd:i-have-adhd
mk headroomlabs-ai/headroom skills/headroom:headroom
for r in feitangyuan/onetake pyang5166/gbro-collage-broll wheresryan22/anatomy blader/humanizer; do n=${r#*/}; git clone -q --depth 1 "https://github.com/$r.git" "$T/$n" && put "$n" "$n"; done
# ECC (affaan-m/ECC): skills, agents, commands, rules + its hooks (profile standard) run from ~/.claude/plugins/ecc
C="$HOME/.claude"; P="$C/plugins/ecc"; git clone -q --depth 1 https://github.com/affaan-m/ECC.git "$T/ecc" && mkdir -p "$C/agents" "$C/commands" "$C/rules/ecc" "$P" \
  && { cp -rn "$T/ecc/skills/." "$S/"; cp -n "$T/ecc/agents/"*.md "$C/agents/"; cp -n "$T/ecc/commands/"*.md "$C/commands/"; } 2>/dev/null \
  && cp -rn "$T/ecc/rules/." "$C/rules/ecc/" 2>/dev/null; rm -f "$C/rules/ecc/README.md"
[ -d "$T/ecc/scripts" ] && (cd "$T/ecc" && tar --exclude=.git --exclude=docs --exclude=tests --exclude=assets --exclude=examples -cf - .) | (cd "$P" && tar -xf -) \
  && (cd "$P" && npm install --ignore-scripts --omit=dev --no-audit --no-fund --loglevel=error >/dev/null 2>&1) && python3 - "$P" <<'PYEOF'
import json, os, sys
sp = os.path.expanduser('~/.claude/settings.json'); s = json.load(open(sp)) if os.path.exists(sp) else {}
cur = s.setdefault('hooks', {})
for ev, arr in json.load(open(os.path.join(sys.argv[1], 'hooks/hooks.json')))['hooks'].items():
    cur.setdefault(ev, []).extend(m for m in arr if m not in cur.get(ev, []))
s.setdefault('env', {}).setdefault('ECC_HOOK_PROFILE', 'standard'); json.dump(s, open(sp, 'w'), indent=2)
PYEOF
echo "skills: $(ls "$S" | tr '\n' ' ')"
true

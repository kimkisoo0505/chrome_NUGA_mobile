#!/usr/bin/env python3
"""Route Animator end/cancel/isRunning/isStarted through NugaCompat re-entrancy guards.

Android 7.x AnimatorSet.end()/cancel() keep mStarted=true while dispatching
onAnimationEnd, so a listener that calls end() again on the same set recurses
forever (StackOverflowError in StripLayoutHelper tab-close animations).
"""
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "smali")
DIRS = ["classes", "classes2", "classes3", "classes4", "classes5"]
CLS = r"Landroid/animation/(?:Animator|AnimatorSet|ValueAnimator|ObjectAnimator|TimeAnimator);"
NC = "Lorg/chromium/nuga/NugaCompat;"

MAP = {
    "end()V": "animEnd(Landroid/animation/Animator;)V",
    "cancel()V": "animCancel(Landroid/animation/Animator;)V",
    "isRunning()Z": "animIsRunning(Landroid/animation/Animator;)Z",
    "isStarted()Z": "animIsStarted(Landroid/animation/Animator;)Z",
}

pat = re.compile(
    r"invoke-virtual(/range)? \{([^}]*)\}, " + CLS + r"->(end\(\)V|cancel\(\)V|isRunning\(\)Z|isStarted\(\)Z)"
)


def repl(m):
    rng = m.group(1) or ""
    return "invoke-static%s {%s}, %s->%s" % (rng, m.group(2), NC, MAP[m.group(3)])


total = 0
files = 0
for d in DIRS:
    base = os.path.join(ROOT, d)
    if not os.path.isdir(base):
        continue
    for dp, _, fns in os.walk(base):
        for fn in fns:
            if not fn.endswith(".smali"):
                continue
            p = os.path.join(dp, fn)
            with open(p, encoding="utf-8") as f:
                s = f.read()
            ns, n = pat.subn(repl, s)
            if n:
                with open(p, "w", encoding="utf-8") as f:
                    f.write(ns)
                total += n
                files += 1
print("patched %d call sites in %d files" % (total, files))
sys.exit(0)

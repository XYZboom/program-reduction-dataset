#!/usr/bin/env python3
"""Generate a minimal R.java from an Android res/ tree (generic; no source/text hardcoding)."""
import glob, os, re, sys
res, out = sys.argv[1], sys.argv[2]
classes = {}
tagmap = {'string':'string','color':'color','dimen':'dimen','style':'style','bool':'bool','integer':'integer',
          'fraction':'fraction','plurals':'plurals','string-array':'array','integer-array':'array','array':'array',
          'attr':'attr','declare-styleable':'styleable','item':'id'}
for f in glob.glob(res + '/**/*.xml', recursive=True):
    txt = open(f, encoding='utf-8', errors='replace').read()
    for m in re.finditer(r'@\+id/([A-Za-z0-9_]+)', txt):
        classes.setdefault('id', set()).add(m.group(1))
    rel = os.path.relpath(f, res).split('/')[0]
    if rel.startswith('values'):
        for m in re.finditer(r'<(\w[\w-]*)[^>]*\bname="([A-Za-z0-9_.]+)"', txt):
            tag, name = m.group(1), m.group(2).replace('.', '_')
            classes.setdefault(tagmap.get(tag, tag.replace('-', '_')), set()).add(name)
    else:
        cls = {'layout':'layout','menu':'menu','drawable':'drawable','mipmap':'mipmap','xml':'xml',
               'raw':'raw','anim':'anim','font':'font'}.get(rel, rel.replace('-', '_'))
        classes.setdefault(cls, set()).add(os.path.splitext(os.path.basename(f))[0].replace('.', '_'))
pkg = 'com/github/hborders/heathcast'
os.makedirs(os.path.join(out, pkg), exist_ok=True)
lines = ['package com.github.hborders.heathcast;', 'public final class R {']
n = 1
for cls in sorted(classes):
    lines.append('  public static final class %s {' % cls)
    for name in sorted(classes[cls]):
        lines.append('    public static final int %s = %d;' % (name, n)); n += 1
    lines.append('  }')
lines.append('}')
open(os.path.join(out, pkg, 'R.java'), 'w').write('\n'.join(lines) + '\n')

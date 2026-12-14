#!/usr/bin/env python3
"""osd_alloc.py - MiSTer OSD CONF_STR status-bit allocation decoder.

Decodes every option's status-bit allocation straight from a core's CONF_STR,
so adding or moving an OSD option stops being guesswork. Run before and after
a change and diff.

THE PARSER MIRRORED HERE IS THE AUTHORITY
  Main_MiSTer/user_io.cpp
    user_io_status_bits()   - bit spec decoding
    the option-registration loop - flag stripping, which headers carry bits,
    the hotkey "||" rule, and the "Invalid OSD option" console message.
  Keep this file in step with it. v2 (2026-12-11) is a faithful port; v1 was a
  guess that silently under-reported, which is how an option's bits could look
  FREE while the OSD was driving them.

Bit spec (user_io_status_bits):
  Bracket form "[a:b]" -> ABSOLUTE range start=b, end=a (FIRST number is end).
    Valid while start<=127, end<=127 and end>start. "[n]" is one bit.
    The bank letter is IGNORED: "P2o[54:52]" is status[54:52], not +32.
  Char form: one char = one bit; two chars "xy" = [y:x] and REQUIRES y>x, else
    the option is rejected. Only "0"-"9" -> 0-9 and "A"-"V" -> 10-31 parse -
    nothing else (no W-Z, no lowercase). Bank letter "o"/"O" adds 32 to the
    CHAR form only, and only if at least two characters follow the bank letter.
  Any option wider than 9 bits (end-start>8) is rejected.
  Register is 128 bits (cur_status[16]).

Headers (registration loop):
  CONF_STR items 0 and 1 are the core-name line and the SS/UART line; the OSD
    only allocates bits from item 2 on. An option placed in item 0/1 silently
    owns nothing (this tool skips those items, like the OSD does).
  Leading "H?" / "D?" pairs are stripped (hide/disable masks) while >=2 chars
  remain; then a leading "P?" page prefix is skipped.
  "O"/"o" = option ("OX" is the x86 special case), "T"/"R" lower bank action,
  "t"/"r" upper bank action (actions are 1 bit only).
  EVERY other header owns no bits, because the registration loop has no branch
  for it: "F"/"S" (file/mount), "J"/"j" (joystick), "C", "V"/"v", "I", "X", and
  any unrecognised first character. A headerless line such as "QR,..." also
  owns nothing - only a leading O/o creates an option.
  The upper-bank offset is applied when AT LEAST TWO CHARACTERS remain in the
    line after the bank letter - that is strlen() of the rest of the line, not
    of the bit spec. So "P4oB,Joystick to keys" -> 43, and a bare "O0" (line
    ends after the spec) -> 0, not 32. Carriage returns count: a CRLF source
    always satisfies it (matches user_io, which treats '\r' as whitespace).
  There is NO "||" hotkey-OR rule in the parser. "Btn1|A" on a J line is label
  text, not a bit spec. (An earlier revision of this file modelled a "||" rule;
  it was removed after grepping user_io.cpp found no such code.)
  A spec that fails validation prints "Invalid OSD option: <line>" on the
  console and owns NOTHING - this tool marks the same line "invalid".

Usage:
  osd_alloc.py FILE.sv                 decode the CONF_STR in a .sv file
  osd_alloc.py --str 'P0O3,Brightness,0,1;P2O[54:52],X,a,b;'  raw string
  osd_alloc.py FILE.sv --json          machine-readable output
  osd_alloc.py --diff A.sv B.sv        diff two allocations (added/removed/moved)
  osd_alloc.py FILE.sv --free          print free status bits (0-127)
  osd_alloc.py FILE.sv --find 63:62    check which option owns a bit range
  osd_alloc.py FILE.sv --rtl           cross-check against status[..] in RTL
  osd_alloc.py FILE.sv --all           everything (default report + --free + --rtl)

--rtl (or --all) additionally greps the project for status[N] references.
That is the cross-check v1 could not do: a bit can be owned by RTL code with
no CONF_STR option visible to this tool, and vice versa.
"""

import sys
import re
import json
import os

STATUS_BITS = 128


# --------------------------------------------------------------------------
# user_io_status_bits() port
# --------------------------------------------------------------------------
def status_bits(opt, ex=0):
    """Decode a bit spec exactly as user_io_status_bits(opt, s, e, ex).

    opt must start at the spec (the leading P/H/D flags and the bank letter are
    stripped by the caller). ex=1 means the upper bank. Returns
    (start, end, size) or None when the real parser would return 0 (option
    rejected, owns no bits).

    CRITICAL, and easy to get wrong: the C source adds 32 to start/end ONLY in
    the character-spec branch. A bracket spec "[a:b]" is an ABSOLUTE range --
    the bank letter is ignored, so "P2o[54:52]" is status[54:52], not 86:84.
    """
    if not opt:
        return None

    single = 0
    if opt[0] == '[':
        m = re.match(r'\[(\d+):(\d+)\]', opt)
        if m:
            # sscanf("[%u:%u]", &end, &start): FIRST number is end.
            end, start = int(m.group(1)), int(m.group(2))
            if start > 127 or end > 127 or end <= start:
                return None
        else:
            m = re.match(r'\[(\d+)\]', opt)
            if not m:
                return None
            start = int(m.group(1))
            if start > 127:
                return None
            end = start
    else:
        c = opt[0]
        if '0' <= c <= '9':
            start = ord(c) - 48
        elif 'A' <= c <= 'V':
            start = ord(c) - 55          # 'A' -> 10 ... 'V' -> 31
        else:
            return None

        if len(opt) > 1:
            c = opt[1]
            if '0' <= c <= '9':
                end = ord(c) - 48
            elif 'A' <= c <= 'V':
                end = ord(c) - 55
            else:
                single = 1
                end = start
        else:
            single = 1
            end = start

        # The bank offset is applied here, after the chars decode and before
        # the width/validity checks -- matching the C order exactly.
        if ex:
            start += 32
            end += 32

        if start > 127 or end > 127 or (not single and end <= start):
            return None

    if end - start > 8:                  # max 8 bits per option
        return None
    return start, end, 1 + end - start


# --------------------------------------------------------------------------
# CONF_STR extraction
# --------------------------------------------------------------------------
def strip_comments(text):
    """Remove Verilog // and /* */ comments WITHOUT touching string literals.

    This matters: Apple-II.sv keeps retired options commented out as complete
    quoted lines (e.g. '// "P2O[125:124],NTSC Hue,...;'), and a naive
    findall('"..."') harvests them, reporting bits for options the OSD never
    receives. Also, labels legitimately contain '//' ('NTSC //e TV'), so the
    scan must be quote-aware rather than a line regex.
    """
    out = []
    i, n = 0, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            if c == '\\' and i + 1 < n:
                out.append(text[i:i + 2])
                i += 2
                continue
            if c == '"':
                in_str = False
            out.append(c)
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if text.startswith('//', i):
            j = text.find('\n', i)
            i = n if j < 0 else j
            continue
        if text.startswith('/*', i):
            j = text.find('*/', i + 2)
            i = n if j < 0 else j + 2
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def extract_confstr(text, count_skipped=False):
    """Return (items, note) where items are the ';'-terminated option lines."""
    m = re.search(r'CONF_STR\s*=\s*\{(.*?)\n\s*\};', text, re.DOTALL)
    if not m:
        m = re.search(r'CONF_STR\s*=\s*\{(.*)\}', text, re.DOTALL)
    block = strip_comments(m.group(1) if m else text)

    # Concatenate the quoted fragments (a ';' can legally straddle two quoted
    # strings), then split the way the OSD does.
    frags = re.findall(r'"((?:[^"\\]|\\.)*)"', block)
    joined = ''.join(frags) if frags else block
    items = [s for s in joined.split(';') if s.strip()]
    return items, bool(frags)


# --------------------------------------------------------------------------
# registration-loop port
# --------------------------------------------------------------------------
def decode_item(item):
    """Decode one ';'-separated OSD line."""
    p = item.strip()
    raw = p

    # "P<page>,<title>" / "P<page>-;" / "P<page>-" carry no bits.
    m = re.match(r'^P(\d)(?:[-,]|$)', p)
    if m:
        rest = p[m.end():]
        if p[m.end() - 1:] == ',' or rest.startswith(','):
            label = rest.lstrip(',')
            return {'kind': 'title', 'page': int(m.group(1)),
                    'label': label.split(',')[0], 'raw': raw}
        return {'kind': 'sep', 'page': int(m.group(1)), 'raw': raw}

    # user_io_split strips leading whitespace including '\r'/'\n'/'\t'.
    p = p.lstrip('\r\n\t ')

    flags = []
    while p[:1] in ('H', 'D', 'h', 'd') and len(p) >= 2:
        flags.append(p[:2])
        p = p[2:]
    if p[:1] == 'P':
        flags.append(p[:2])
        p = p[2:]

    head, _, tail = p.partition(',')
    label = tail.split(',')[0] if _ else ''

    # Only 'O'/'o' (option) and 'T'/'R'/'t'/'r' (action) allocate status bits.
    # Every other header owns nothing - the registration loop has no branch for
    # it. A headerless line ('QR,...') also owns nothing, because only a leading
    # O/o creates an option.
    if head[:1] not in ('O', 'o', 'T', 'R', 't', 'r'):
        kind = 'file' if head[:1] in ('F', 'S') else 'none'
        return {'kind': kind, 'header': head, 'raw': raw, 'label': label or head}

    # Action bits: one bit only. ex comes straight from the bank letter here -
    # the strlen() condition applies to the O/o branch only.
    if head[:1] in ('T', 'R', 't', 'r'):
        ex = head[0] in ('r', 't')
        r = status_bits(head[1:], ex)
        if r and r[2] == 1:
            return {'kind': 'action', 'header': head, 'lo': r[0], 'hi': r[1],
                    'bits': {r[0]}, 'bank': 'upper' if ex else 'lower',
                    'raw': raw, 'label': label or head}
        return {'kind': 'invalid', 'header': head, 'raw': raw,
                'label': label or head, 'why': 'action must be 1 bit'}

    # Option (head[0] is guaranteed 'O' or 'o' by the guard above).
    bank = head[0]
    # opt = p+1 (or p+2 for 'OX'): the WHOLE remainder of the line, so the real
    # parser's strlen(opt) >= 2 counts the label too.
    rest = p[2:] if head[1:2] == 'X' else p[1:]
    spec = head[2:] if head[1:2] == 'X' else head[1:]

    if not spec:
        return {'kind': 'invalid', 'header': head, 'raw': raw,
                'label': label or head, 'why': 'empty bit spec'}

    ex = 1 if (bank == 'o' and len(rest) >= 2) else 0
    r = status_bits(spec, ex)
    if not r:
        return {'kind': 'invalid', 'header': head, 'raw': raw,
                'label': label or head, 'why': 'spec rejected by user_io_status_bits'}

    start, end, size = r
    bracket = spec[:1] == '['
    return {'kind': 'option', 'header': head, 'lo': start, 'hi': end,
            'bits': set(range(start, end + 1)),
            # A bracket spec ignores the bank letter, so report it as absolute.
            'bank': 'absolute' if bracket else ('upper' if ex else 'lower'),
            'raw': raw, 'label': label or head,
            'values': [v for v in (tail.split(',')[1:] if _ else [])],
            'flags': flags, 'spec': spec, 'size': size}


def decode_all(items):
    out = []
    for it in items:
        rec = decode_item(it)
        if rec is not None:
            out.append(rec)
    return out


def fmt_range(lo, hi):
    return str(lo) if lo == hi else '%d:%d' % (hi, lo)


def owner_map(records):
    owner = {}
    for r in records:
        if r.get('kind') in ('option', 'action'):
            for b in r['bits']:
                owner.setdefault(b, []).append(r['label'] or r['header'])
    return owner


def find_conflicts(records):
    owner = owner_map(records)
    return {b: labels for b, labels in sorted(owner.items()) if len(labels) > 1}


def free_bits(records, width=STATUS_BITS):
    used = set()
    for r in records:
        if r.get('kind') in ('option', 'action'):
            used |= r['bits']
    return [b for b in range(width) if b not in used]


def used_bits(records):
    used = set()
    for r in records:
        if r.get('kind') in ('option', 'action'):
            used |= r['bits']
    return used


# --------------------------------------------------------------------------
# RTL cross-check
# --------------------------------------------------------------------------
def rtl_status_refs(root):
    """grep the project for status[N] / status[hi:lo] reads in RTL sources."""
    refs = {}
    exts = ('.sv', '.v', '.vh', '.svh', '.vhd')
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames
                       if d not in ('.git', 'output_files', 'obj_dir',
                                    '.validation-tmp', 'build', 'db', 'simulation')]
        for fn in filenames:
            if not fn.endswith(exts):
                continue
            path = os.path.join(dirpath, fn)
            try:
                with open(path, 'r', newline='', encoding='utf-8',
                          errors='replace') as f:
                    text = f.read()
            except OSError:
                continue
            for m in re.finditer(r'status\[(\d+)(?::(\d+))?\]', text):
                hi = int(m.group(1))
                lo = int(m.group(2)) if m.group(2) else hi
                for b in range(lo, hi + 1):
                    refs.setdefault(b, set()).add(os.path.relpath(path, root))
    return refs


# --------------------------------------------------------------------------
# rendering
# --------------------------------------------------------------------------
def render(records, show_all=False):
    lines = []
    for r in records:
        k = r['kind']
        if k == 'title':
            lines.append('  == page %s: %s' % (r['page'], r['label']))
        elif k == 'sep':
            lines.append('     ---')
        elif k in ('option', 'action'):
            rng = 'status[%s]' % fmt_range(r['lo'], r['hi'])
            hot = '  +hotkey ' + ','.join(r.get('hotkeys', [])) if r.get('hotkeys') else ''
            note = '' if r['kind'] == 'option' else '  [action]'
            lines.append('     %-12s %-16s %-8s %s%s%s'
                         % (r['header'], rng, r['bank'], r['label'], hot, note))
        elif k == 'invalid':
            lines.append('     %-12s %-16s INVALID: %s'
                         % (r['header'], 'no bits', r['why']))
        elif k == 'hotkey_applied':
            lines.append('     %-12s -> ORs into previous option: %s'
                         % (r.get('label', r['header']), ', '.join(r['targets'])))
        elif k in ('file', 'none'):
            if show_all:
                lines.append('     %-12s %-16s (%s)'
                             % (r['header'], '-', r['label']))
    return '\n'.join(lines)


def load_records(path_or_str, as_str=False):
    if as_str:
        # Raw option text: nothing to strip, and no core-name/SS item to skip.
        items = [s for s in strip_comments(path_or_str).split(';') if s.strip()]
        return decode_all(items)
    with open(path_or_str, 'r', newline='', encoding='utf-8', errors='replace') as f:
        items, _ = extract_confstr(f.read())
    # The OSD allocates bits only from item 2 (item 0 = core name, item 1 =
    # SS/UART parameters).
    return decode_all(items[2:])


def parse_rng(text):
    m = re.fullmatch(r'(\d+)(?::(\d+))?', text.strip())
    if not m:
        return None
    hi = int(m.group(1))
    lo = int(m.group(2)) if m.group(2) else hi
    return set(range(min(lo, hi), max(lo, hi) + 1))


def main(argv):
    args = argv[1:]
    as_str = as_json = show_rtl = show_all = show_free = verbose = False
    find_range = None
    diff = False
    positional = []
    i = 0
    while i < len(args):
        a = args[i]
        if a == '--str':
            as_str = True
        elif a == '--json':
            as_json = True
        elif a == '--free':
            show_free = True
        elif a == '--rtl':
            show_rtl = True
        elif a == '--all':
            show_free = show_rtl = verbose = True
        elif a == '--find':
            i += 1
            find_range = args[i]
        elif a == '--diff':
            diff = True
        else:
            positional.append(a)
        i += 1

    if diff:
        if len(positional) < 2:
            print('usage: osd_alloc.py --diff A.sv B.sv', file=sys.stderr)
            return 2
        ra = load_records(positional[0])
        rb = load_records(positional[1])
        ma = {r['raw']: r for r in ra if r.get('kind') in ('option', 'action')}
        mb = {r['raw']: r for r in rb if r.get('kind') in ('option', 'action')}
        for h in sorted(set(ma) | set(mb)):
            if h not in ma:
                print('  + %-12s status[%s]  (added)' % (mb[h]['header'], fmt_range(mb[h]['lo'], mb[h]['hi'])))
            elif h not in mb:
                print('  - %-12s status[%s]  (removed)' % (ma[h]['header'], fmt_range(ma[h]['lo'], ma[h]['hi'])))
            elif ma[h]['bits'] != mb[h]['bits']:
                print('  ~ %-12s status[%s] -> status[%s]  (moved)'
                      % (mb[h]['header'], fmt_range(ma[h]['lo'], ma[h]['hi']),
                         fmt_range(mb[h]['lo'], mb[h]['hi'])))
        inv_b = [r for r in rb if r['kind'] == 'invalid']
        for r in inv_b:
            print('  ! %-12s INVALID in B: %s' % (r['header'], r['why']))
        for b, labels in find_conflicts(rb).items():
            print('  CONFLICT bit %d: %s' % (b, ' vs '.join(labels)))
        return 0

    if not positional:
        print(__doc__)
        return 2
    records = load_records(positional[0], as_str=as_str)

    if as_json:
        out = []
        for r in records:
            rr = dict(r)
            if 'bits' in rr:
                rr['bits'] = sorted(rr['bits'])
            out.append(rr)
        print(json.dumps(out, indent=2, sort_keys=True))
        return 0

    print(render(records, show_all=verbose))

    conflicts = find_conflicts(records)
    invalid = [r for r in records if r['kind'] == 'invalid']
    print()
    if conflicts:
        print('CONFLICTS (OSD will drive >1 option on the same bit):')
        for b, labels in conflicts.items():
            print('  bit %d: %s' % (b, ' vs '.join(labels)))
    else:
        print('no bit conflicts')
    if invalid:
        # The OSD prints "Invalid OSD option: <line>" for these; the option
        # then drives NOTHING, so its bits show up as free while the RTL still
        # reads them.
        print('INVALID OPTIONS (the OSD prints "Invalid OSD option" for these;'
              ' they own NO bits):')
        for r in invalid:
            print('  %s  (%s)' % (r['raw'], r['why']))

    used = used_bits(records)
    if show_free or find_range is None or show_rtl:
        fb = free_bits(records)
        print('\nused: %d bits  (%s)' % (len(used), _ranges(used)))
        print('free (%d): %s' % (len(fb), _ranges(fb)))

    if show_rtl:
        root = os.path.dirname(os.path.abspath(positional[0]))
        refs = rtl_status_refs(root)
        rtl_used = set(refs)
        print('\nRTL cross-check (status[..] refs under %s):' % os.path.basename(root))
        hidden = sorted(used & rtl_used - used)      # never non-empty, defensive
        orphans = sorted(rtl_used - used)
        if orphans:
            print('  bits READ BY RTL but OWNED BY NO OPTION (%d): %s'
                  % (len(orphans), _ranges(orphans)))
            for b in orphans[:12]:
                print('    %3d  %s' % (b, ', '.join(sorted(refs[b])[:3])))
            if len(orphans) > 12:
                print('    ... %d more' % (len(orphans) - 12))
        else:
            print('  no RTL-read bit lacks a CONF_STR owner')
        unused_opts = sorted(used - rtl_used)
        if unused_opts:
            print('  bits OWNED BY AN OPTION with no status[..] read found (%d): %s'
                  % (len(unused_opts), _ranges(unused_opts)))

    if find_range is not None:
        want = parse_rng(find_range)
        if want is None:
            print('bad --find range: %s' % find_range, file=sys.stderr)
            return 2
        owners = []
        for r in records:
            if r.get('kind') in ('option', 'action') and (r['bits'] & want):
                owners.append('%s status[%s]' % (r['header'], fmt_range(r['lo'], r['hi'])))
        print('bits %s owned by: %s' % (find_range, ', '.join(owners) if owners else 'FREE'))
    return 0


def _ranges(bits):
    if not bits:
        return '(none)'
    bits = sorted(bits)
    out, start, prev = [], bits[0], bits[0]
    for b in bits[1:]:
        if b == prev + 1:
            prev = b
            continue
        out.append(str(start) if start == prev else '%d-%d' % (start, prev))
        start = prev = b
    out.append(str(start) if start == prev else '%d-%d' % (start, prev))
    return ' '.join(out)


if __name__ == '__main__':
    sys.exit(main(sys.argv))

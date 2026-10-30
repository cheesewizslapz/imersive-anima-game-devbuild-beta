"""ASF/AMC (CMU Graphics Lab mocap) -> BVH, for retargeting a CMU clip onto the v5 mannequin (2026-10-29, jump).

Usage:  python -I source/asfamc_to_bvh.py <subject.asf> <trial.amc> <out.bvh> [first_frame last_frame] [--fps FPS]

Conventions (CMU / Acclaim ASF/AMC):
- ASF lengths are in "length" units: metres = value / units.length * 0.0254 (CMU: length 0.45 -> inches).
- Each bone has an `axis` (degrees, order XYZ) giving its local frame C at rest, a `direction` and a `length`.
- AMC gives each bone's dof angles in degrees; M = Rz(rz) * Ry(ry) * Rx(rx) (missing dofs are 0).
- Rest frames in BVH are world-aligned, so the BVH joint rotation for bone b is L = C * M * C^-1, and the joint for
  bone b sits at the END of its parent bone (offset = parent.direction * parent.length).
- Default rate is 120 fps; use --fps for trials with another documented rate. Frames can be cut with first/last.
Reads text only; writes one BVH file. No network, no execution of the input files.
"""
import argparse
import math
import sys


def rot(axis, deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    if axis == 'x':
        return [[1, 0, 0], [0, c, -s], [0, s, c]]
    if axis == 'y':
        return [[c, 0, s], [0, 1, 0], [-s, 0, c]]
    return [[c, -s, 0], [s, c, 0], [0, 0, 1]]


def mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def tr(a):
    return [[a[j][i] for j in range(3)] for i in range(3)]


def zyx(rx, ry, rz):
    return mul(rot('z', rz), mul(rot('y', ry), rot('x', rx)))


def to_euler_zyx(m):
    # m = Rz * Ry * Rx  ->  (rz, ry, rx) in degrees
    sy = -m[2][0]
    sy = max(-1.0, min(1.0, sy))
    ry = math.asin(sy)
    if abs(math.cos(ry)) > 1e-6:
        rx = math.atan2(m[2][1], m[2][2])
        rz = math.atan2(m[1][0], m[0][0])
    else:
        rx = math.atan2(-m[1][2], m[1][1])
        rz = 0.0
    return math.degrees(rz), math.degrees(ry), math.degrees(rx)


def parse_asf(path):
    bones, children, scale = {}, {}, 1.0
    lines = [l.strip() for l in open(path, encoding='latin-1')]
    i, section = 0, None
    cur = None
    while i < len(lines):
        l = lines[i]
        if l.startswith(':'):
            section = l.split()[0]
            if section == ':units':
                pass
        elif section == ':units' and l.startswith('length'):
            scale = 0.0254 / float(l.split()[1])
        elif section == ':bonedata':
            if l == 'begin':
                cur = {'dof': []}
            elif l == 'end' and cur is not None:
                bones[cur['name']] = cur
                cur = None
            elif cur is not None:
                p = l.split()
                if not p:
                    pass
                elif p[0] == 'name':
                    cur['name'] = p[1]
                elif p[0] == 'direction':
                    cur['dir'] = [float(v) for v in p[1:4]]
                elif p[0] == 'length':
                    cur['len'] = float(p[1])
                elif p[0] == 'axis':
                    cur['axis'] = [float(v) for v in p[1:4]]
                elif p[0] == 'dof':
                    cur['dof'] = p[1:]
        elif section == ':hierarchy':
            p = l.split()
            if p and p[0] not in ('begin', 'end'):
                children[p[0]] = p[1:]
        i += 1
    for b in bones.values():
        ax = b['axis']
        b['C'] = zyx(ax[0], ax[1], ax[2])
        b['Ci'] = tr(b['C'])
    return bones, children, scale


def parse_amc(path):
    frames, cur = [], None
    for l in open(path, encoding='latin-1'):
        l = l.strip()
        if not l or l.startswith('#') or l.startswith(':'):
            continue
        p = l.split()
        if len(p) == 1 and p[0].isdigit():
            cur = {}
            frames.append(cur)
        elif cur is not None:
            cur[p[0]] = [float(v) for v in p[1:]]
    return frames


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('asf')
    parser.add_argument('amc')
    parser.add_argument('out')
    parser.add_argument('first', nargs='?', type=int, default=0)
    parser.add_argument('last', nargs='?', type=int, default=-1)
    parser.add_argument('--fps', type=float, default=120.0)
    args = parser.parse_args()
    if not math.isfinite(args.fps) or args.fps <= 0:
        parser.error('--fps must be finite and positive')
    asf, amc, out, first, last = args.asf, args.amc, args.out, args.first, args.last
    bones, children, scale = parse_asf(asf)
    frames = parse_amc(amc)
    frames = frames[first:(last if last > 0 else len(frames))]
    order = []   # joint names in BVH order (root first)
    lines = ['HIERARCHY', 'ROOT root', '{', '\tOFFSET 0.0 0.0 0.0',
             '\tCHANNELS 6 Xposition Yposition Zposition Zrotation Yrotation Xrotation']
    order.append('root')

    def write(name, offset, depth):
        t = '\t' * depth
        lines.append('%sJOINT %s' % (t, name))
        lines.append('%s{' % t)
        lines.append('%s\tOFFSET %.6f %.6f %.6f' % (t, *offset))
        lines.append('%s\tCHANNELS 3 Zrotation Yrotation Xrotation' % t)
        order.append(name)
        b = bones[name]
        end = [d * b['len'] * scale for d in b['dir']]
        kids = children.get(name, [])
        if kids:
            for k in kids:
                write(k, end, depth + 1)
        else:
            lines.append('%s\tEnd Site' % t)
            lines.append('%s\t{' % t)
            lines.append('%s\t\tOFFSET %.6f %.6f %.6f' % (t, *end))
            lines.append('%s\t}' % t)
        lines.append('%s}' % t)

    for k in children.get('root', []):
        write(k, [0.0, 0.0, 0.0], 1)
    lines.append('}')
    lines.append('MOTION')
    lines.append('Frames: %d' % len(frames))
    lines.append('Frame Time: %.6f' % (1.0 / args.fps))
    for f in frames:
        vals = []
        r = f.get('root', [0, 0, 0, 0, 0, 0])
        vals += [r[0] * scale, r[1] * scale, r[2] * scale]
        rz, ry, rx = to_euler_zyx(zyx(r[3], r[4], r[5]))
        vals += [rz, ry, rx]
        for name in order[1:]:
            b = bones[name]
            got = f.get(name, [])
            d = {'rx': 0.0, 'ry': 0.0, 'rz': 0.0}
            for i, dof in enumerate(b['dof']):
                if i < len(got):
                    d[dof] = got[i]
            m = zyx(d['rx'], d['ry'], d['rz'])
            local = mul(b['C'], mul(m, b['Ci']))
            vals += list(to_euler_zyx(local))
        lines.append(' '.join('%.5f' % v for v in vals))
    open(out, 'w', encoding='ascii', newline='\n').write('\n'.join(lines) + '\n')
    print('BVH joints=%d frames=%d scale=%.5f m/unit -> %s' % (len(order), len(frames), scale, out))


if __name__ == '__main__':
    main()

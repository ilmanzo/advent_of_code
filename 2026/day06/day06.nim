import std/[strutils, tables, sets, sugar, math, monotimes, times]

const refs = [(id: 1, x: 47, y: 30), (id: 2, x: 29, y: 59), (id: 3, x: 56, y: 35)]

proc buildGrid(filename: string): tuple[grid: seq[int], n: int] =
  var adj: Table[int, seq[int]]
  proc link(a, b: int) =
    if b notin adj.getOrDefault(a): adj.mgetOrPut(a, @[]).add b
  for line in filename.lines:
    if line.isEmptyOrWhitespace: continue
    let parts = line.strip.split('-')
    let u = parts[0].parseInt
    for v in parts[1].split(','):
      let v = v.parseInt
      link(u, v); link(v, u)

  let n = adj.len.float.sqrt.round.int
  doAssert n * n == adj.len, "nodes are not a perfect square"

  # row 0: walk the border (degree <= 3) from a corner; below: the only unplaced neighbour of the cell above
  var placed: HashSet[int]
  for i in 0 ..< adj.len:
    var id = -1
    if i == 0:
      for k, s in adj:
        if s.len == 2: id = k; break
    else:
      let (src, border) = if i < n: (result.grid[i - 1], true) else: (result.grid[i - n], false)
      for m in adj[src]:
        if m notin placed and (not border or adj[m].len <= 3): id = m; break
    doAssert id >= 0, "cannot place cell " & $i
    result.grid.add id
    placed.incl id
  result.n = n

proc part2(grid: seq[int], n: int): tuple[x, y: int] =
  let pos = collect(initTable):
    for i, id in grid: {id: (r: i div n, c: i mod n)}
  let (p1, p2, p3, t) = (pos[refs[0].id], pos[refs[1].id], pos[refs[2].id], pos[2026])
  let (dr1, dc1, dr2, dc2) = (p1.r - p3.r, p1.c - p3.c, p2.r - p3.r, p2.c - p3.c)
  let det = dr1 * dc2 - dr2 * dc1
  doAssert det != 0, "collinear points"

  # cramer
  proc solve(v1, v2, v3: int): int =
    let (d1, d2) = (v1 - v3, v2 - v3)
    let a = (d1 * dc2 - d2 * dc1) div det
    let b = (dr1 * d2 - dr2 * d1) div det
    a * (t.r - p1.r) + b * (t.c - p1.c) + v1

  (solve(refs[0].x, refs[1].x, refs[2].x), solve(refs[0].y, refs[1].y, refs[2].y))

when isMainModule:
  let t0 = getMonoTime()
  let (grid, n) = buildGrid("input.txt")
  echo "Part1=", grid[(n div 2) * n + n div 2]
  echo "Part2=", part2(grid, n)
  echo "Time: ", (getMonoTime() - t0).inMicroseconds, " μs"

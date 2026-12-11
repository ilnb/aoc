import deques, heapqueue, strutils, tables

type
  CellKind = enum
    path, crystal, shelter, robot

  Point = tuple[x, y: int]
  QNode = object
    estFin, sum, soFar: int
    bots: seq[Point]

proc `<`(a, b: QNode): bool =
  if a.estFin != b.estFin: return a.estFin < b.estFin
  if a.sum != b.sum: return a.sum < b.sum
  a.soFar < b.soFar

var grids: seq[seq[seq[CellKind]]]
block:
  var
    grid: seq[seq[CellKind]]
    row = 0

  let lines = "input".readFile.strip.splitLines
  for line in lines:
    if line.len == 0:
      grids.add grid
      grid = @[]
      row = -1
    if row == -1:
      inc row
      continue

    var buf = newSeq[CellKind](line.len)
    for col, c in line:
      buf[col] = case c
      of '.': path
      of '#': crystal
      of 'S': shelter
      of '@': robot
      else: raise newException(ValueError, "Unexpected char: '" & $c & "'")
    grid.add buf
    inc row
  grids.add grid

let Dirs = [(1, 0), (0, 1), (-1, 0), (0, -1)]
proc pathToShelter(grid: seq[seq[CellKind]]): int =
  let
    rows = grid.len
    cols = grid[0].len
  proc bfs(sx, sy: int): int =
    var
      dq: Deque[tuple[x, y, d: int]]
      vis = newSeq[seq[bool]](rows)
    for v in vis.mitems: v = newSeq[bool](cols)

    for x in 0 ..< rows:
      for y in 0 ..< cols:
        if grid[x][y] == shelter:
          dq.addLast (x, y, 0)
          vis[x][y] = true

    while true:
      let (x, y, d) = dq.popFirst()
      if x == sx and y == sy: return d
      for (dx, dy) in Dirs:
        let (nx, ny) = (x + dx, y + dy)
        if nx in 0 ..< rows and ny in 0 ..< cols and
          not vis[nx][ny] and grid[nx][ny] != crystal:
          vis[nx][ny] = true
          dq.addLast (nx, ny, d + 1)

  for rx in 0 ..< rows:
    for ry in 0 ..< cols:
      if grid[rx][ry] == robot:
        result += bfs(rx, ry)

proc communalPathToShelter(grid: seq[seq[CellKind]]): int =
  let
    rows = grid.len
    cols = grid[0].len

  var startBots: seq[Point]
  for x in 0 ..< rows:
    for y in 0 ..< cols:
      if grid[x][y] == robot:
        startBots.add (x, y)

  var dist = newSeq[seq[int]](rows)
  for v in dist.mitems:
    v = newSeq[int](cols)
    for d in v.mitems:
      d = int.high
  var dq: Deque[Point]
  for x in 0 ..< rows:
    for y in 0 ..< cols:
      if grid[x][y] == shelter:
        dist[x][y] = 0
        dq.addLast (x, y)
  while dq.len > 0:
    let (x, y) = dq.popFirst()
    for (dx, dy) in Dirs:
      let (nx, ny) = (x + dx, y + dy)
      if nx in 0 ..< rows and ny in 0 ..< cols and
          grid[nx][ny] != crystal and dist[nx][ny] == int.high:
        dist[nx][ny] = dist[x][y] + 1
        dq.addLast (nx, ny)

  proc heuristic(bots: seq[Point]): tuple[hmax, hsum: int] =
    for (x, y) in bots:
      let d = dist[x][y]
      result.hmax = max(result.hmax, d)
      result.hsum += d

  var
    pq: HeapQueue[QNode]
    best: Table[seq[Point], int]

  let h0 = heuristic(startBots)
  best[startBots] = 0
  pq.push QNode(estFin: h0.hmax, sum: h0.hsum, soFar: 0, bots: startBots)

  while pq.len > 0:
    let
      node = pq.pop()
      bots = node.bots
      g = node.soFar
    if best.getOrDefault(bots, int.high) != g:
      continue

    var allSafe = true
    for (x, y) in bots:
      if grid[x][y] != shelter:
        allSafe = false
        break
    if allSafe:
      return g

    for (dx, dy) in Dirs:
      var
        next = newSeq[Point](bots.len)
        hmax = 0
        hsum = 0
      for i, (x, y) in bots:
        let (nx, ny) = (x + dx, y + dy)
        if nx in 0 ..< rows and ny in 0 ..< cols and grid[nx][ny] != crystal:
          next[i] = (nx, ny)
        else:
          next[i] = (x, y)
        let d = dist[next[i].x][next[i].y]
        hmax = max(hmax, d)
        hsum += d

      if next == bots:
        continue

      var collision = false
      for i in 0 ..< next.len:
        for j in i + 1 ..< next.len:
          if next[i] == next[j]:
            collision = true
      if collision:
        continue

      let ng = g + 1
      if ng < best.getOrDefault(next, int.high):
        best[next] = ng
        pq.push QNode(estFin: ng + hmax, sum: hsum, soFar: ng, bots: next)

var p1 = 1
for grid in grids:
  p1 *= pathToShelter(grid)

var p2 = 1
for grid in grids:
  p2 *= communalPathToShelter(grid)

echo "p1: ", p1
echo "p2: ", p2

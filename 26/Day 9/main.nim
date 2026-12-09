import deques, strutils

type
  u64 = uint64
  Point = tuple[x, y: int]
  TraceIdx = enum
    left, right, up, down
  Trace = array[TraceIdx, int8]

const
  undefined:   Trace = [-1, -1, -1, -1]
  obstruction: Trace = [0, 0, 0, 0]
  vertical:    Trace = [0, 0, 1, 1]
  horizontal:  Trace = [1, 1, 0, 0]
  downRight:   Trace = [0, 1, 0, 1]
  downLeft:    Trace = [1, 0, 0, 1]
  upRight:     Trace = [0, 1, 1, 0]
  upLeft:      Trace = [1, 0, 1, 0]

let
  lines = "input".readFile.strip.splitLines
  N = lines.len

var grid = newSeq[seq[Trace]](N)

for i, line in lines:
  grid[i] = newSeq[Trace](N)
  for j, c in line:
    let trace = case c
      of '#': obstruction
      of '.': undefined
      of '|': vertical
      of '-': horizontal
      of 'F': downRight
      of '7': downLeft
      of 'L': upRight
      of 'J': upLeft
      else: raise newException(ValueError, "Unexpected char: '" & $c & "'")
    grid[i][j] = trace

var q: Deque[Point]
for i, v in grid.mpairs:
  for j, t in v.mpairs:
    if t == undefined:
      q.addLast (i, j)

const
  Deltas: array[TraceIdx, Point] = [
    left:  (0, -1),
    right: (0, 1),
    up:    (-1, 0),
    down:  (1, 0)
  ]

  Opposite: array[TraceIdx, TraceIdx] = [
    left:  right,
    right: left,
    up:    down,
    down:  up
  ]

proc validIdx(x, y: int): bool = x >= 0 and x < N and y >= 0 and y < N

while q.len > 0:
  let (x, y) = q.popFirst
  if grid[x][y] != undefined: continue

  var
    edges: Trace
    ones = 0
    zeros = 0

  for dir in TraceIdx:
    let
      (dx, dy) = Deltas[dir]
      nx = x + dx
      ny = y + dy
      oppDir = Opposite[dir]

    if not validIdx(nx, ny) or grid[nx][ny][oppDir] == 0:
      edges[dir] = 0
      inc zeros
    elif grid[nx][ny][oppDir] == 1:
      edges[dir] = 1
      inc ones
    else:
      edges[dir] = -1

  if zeros == 2 or ones == 2:
    for dir in TraceIdx:
      if edges[dir] == -1:
        edges[dir] = if zeros == 2: 1 else: 0
    grid[x][y] = edges

    for dir in TraceIdx:
      let
        (dx, dy) = Deltas[dir]
        nx = x + dx
        ny = y + dy
      if validIdx(nx, ny) and grid[nx][ny] == undefined:
        q.addLast (nx, ny)

proc baseTime(t: Trace): u64 =
  if   t == vertical:   2
  elif t == horizontal: 3
  elif t == downRight:  5
  elif t == downLeft:   7
  elif t == upRight:    11
  elif t == upLeft:     13
  else:                 0

proc calcProd(): u64 =
  result = 0
  for i, v in grid.mpairs:
    for j, t in v.mpairs:
      result += t.baseTime * (1 + i.u64 + 1000 * j.u64)

echo "p1: ", calcProd()

var
  segId = newSeq[seq[int]](N)
  segEnds: seq[array[2, Point]]
  segLens: seq[int]
  totalNonWall = 0

for i in 0 ..< N:
  segId[i] = newSeq[int](N)
  for j in 0 ..< N:
    segId[i][j] = -1
    if grid[i][j] != obstruction:
      inc totalNonWall

proc mergeTile(x, y: int, resolved: Trace) =
  var
    ends: array[2, Point]
    lens: array[2, int]
    sids: array[2, int]
    idx = 0

  for dir in TraceIdx:
    if resolved[dir] == 1:
      let
        (dx, dy) = Deltas[dir]
        nx = x + dx
        ny = y + dy
        sid = if grid[nx][ny] == undefined: -1 else: segId[nx][ny]
      sids[idx] = sid
      if sid >= 0:
        lens[idx] = segLens[sid]
        let
          e0 = segEnds[sid][0]
          e1 = segEnds[sid][1]
        ends[idx] = if e0 == (x, y): e1
                    elif e1 == (x, y): e0
                    else: (-1, -1)
      else:
        ends[idx] = (nx, ny)
        lens[idx] = 0
      inc idx

  var
    newEnds = ends
    newLen = lens[0] + lens[1] + 1
  if sids[0] >= 0 and sids[0] == sids[1]:
    newLen = lens[0] + 1
    newEnds = [(-1, -1), (-1, -1)]

  let nid = segEnds.len
  segEnds.add newEnds
  segLens.add newLen

  var stack = @[(x: x, y: y)]
  segId[x][y] = nid
  while stack.len > 0:
    let u = stack.pop()
    for dir in TraceIdx:
      if grid[u.x][u.y][dir] != 1:
        continue
      let
        (dx, dy) = Deltas[dir]
        nx = u.x + dx
        ny = u.y + dy
      if validIdx(nx, ny) and grid[nx][ny][Opposite[dir]] == 1 and segId[nx][ny] != nid:
        segId[nx][ny] = nid
        stack.add (nx, ny)

# build segments
for i in 0 ..< N:
    for j in 0 ..< N:
      if grid[i][j] == obstruction or grid[i][j] == undefined or segId[i][j] != -1:
        continue
      var
        tiles: seq[Point]
        stubs: seq[Point]
        stack = @[(x: i, y: j)]
      segId[i][j] = -2
      while stack.len > 0:
        let u = stack.pop()
        tiles.add u
        for dir in TraceIdx:
          if grid[u.x][u.y][dir] != 1:
            continue
          let
            (dx, dy) = Deltas[dir]
            nx = u.x + dx
            ny = u.y + dy
          if not validIdx(nx, ny):
            continue
          if grid[nx][ny] == undefined:
            stubs.add (nx, ny)
          elif grid[nx][ny][Opposite[dir]] == 1 and segId[nx][ny] == -1:
            segId[nx][ny] = -2
            stack.add (nx, ny)
      var ends: array[2, Point] = [(-1, -1), (-1, -1)]
      if stubs.len > 0:
        ends[0] = stubs[0]
      if stubs.len > 1:
        ends[1] = stubs[1]
      let sid = segEnds.len
      segEnds.add ends
      segLens.add tiles.len
      for (x, y) in tiles:
        segId[x][y] = sid

for i in 0 ..< N:
  for j in 0 ..< N:
    if grid[i][j] == undefined:
      q.addLast (i, j)

while q.len > 0:
  let (x, y) = q.popFirst
  if grid[x][y] != undefined: continue

  var
    edges: Trace
    ones = 0
    zeros = 0
    connDir: TraceIdx

  for dir in TraceIdx:
    let
      (dx, dy) = Deltas[dir]
      nx = x + dx
      ny = y + dy
      oppDir = Opposite[dir]

    if not validIdx(nx, ny) or grid[nx][ny][oppDir] == 0:
      edges[dir] = 0
      inc zeros
    elif grid[nx][ny][oppDir] == 1:
      edges[dir] = 1
      connDir = dir
      inc ones
    else:
      edges[dir] = -1

  if ones == 1 and zeros == 1:
    let
      (cdx, cdy) = Deltas[connDir]
      cnx = x + cdx
      cny = y + cdy
      sid = segId[cnx][cny]

    if sid >= 0:
      let
        e0 = segEnds[sid][0]
        e1 = segEnds[sid][1]
        farEnd = if e0 == (x, y): e1
                 elif e1 == (x, y): e0
                 else: (-1, -1)

      if validIdx(farEnd.x, farEnd.y) and segLens[sid] + 2 < totalNonWall:
        for dir in TraceIdx:
          if edges[dir] == -1:
            let
              (dx, dy) = Deltas[dir]
              nx = x + dx
              ny = y + dy
            if (nx, ny) == farEnd:
              edges[dir] = 0
              inc zeros
              break

  if zeros == 2 or ones == 2:
    for dir in TraceIdx:
      if edges[dir] == -1:
        edges[dir] = if zeros == 2: 1 else: 0

    grid[x][y] = edges
    mergeTile(x, y, edges)

    for dir in TraceIdx:
      let
        (dx, dy) = Deltas[dir]
        nx = x + dx
        ny = y + dy
      if validIdx(nx, ny) and grid[nx][ny] == undefined:
        q.addLast (nx, ny)

    let sid = segId[x][y]
    if sid >= 0:
      for (x, y) in segEnds[sid]:
        if validIdx(x, y) and grid[x][y] == undefined:
          q.addLast (x, y)

echo "p2: ", calcProd()

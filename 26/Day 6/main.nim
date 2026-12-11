import deques, parseutils, sets, sequtils, strutils, tables

var graph: Table[int, HashSet[int]]

let lines = "input".readFile.strip.splitLines
for line in lines:
  var u, pos: int
  pos += line.parseInt(u, start = pos)
  inc pos
  while pos < line.len:
    var v: int
    pos += line.parseInt(v, start = pos)
    inc pos
    graph.mgetOrPut(u).incl(v)
    graph.mgetOrPut(v).incl(u)

var
  gCopy = graph
  dq: Deque[int]
  qset: HashSet[int]

proc isBeach(u: int): bool = gCopy[u].card in 2..3

for u in gCopy.keys:
  if u.isBeach:
    qset.incl u
    dq.addLast u

while gCopy.len > 1 and dq.len > 0:
  let u = dq.popFirst()
  for v in gCopy[u]:
    gCopy[v].excl u
    if v notin qset and v.isBeach:
      qset.incl v
      dq.addLast v
  gCopy.del u

for k in gCopy.keys: echo "p1: ", k

type Point = tuple[x, y: int]

const
  A: Point = (47, 30)
  B: Point = (29, 59)
  C: Point = (56, 35)

proc bfs(src: int): Table[int, int] =
  result[src] = 0
  var
    q = @[src]
    i = 0
  while i < q.len:
    let u = q[i]
    inc i
    for v in graph[u]:
      if v notin result:
        result[v] = result[u] + 1
        q.add v

let
  corners = graph.keys.toSeq.filterIt(graph[it].len == 2)
  dA = bfs(corners[0])

var far = corners[0]
for n, d in dA:
  if d > dA[far]:
    far = n

let
  cB = corners.filterIt(it != corners[0] and dA[it] < dA[far])[0]
  dB = bfs(cB)
  w1 = dA[cB]

var coord: Table[int, Point]
for n, d in dA:
  let r = (d + dB[n] - w1) div 2
  coord[n] = (r, d - r)

func transforms(d: Point): array[8, Point] =
  [(d.x, d.y), (-d.x, d.y), (d.x, -d.y), (-d.x, -d.y),
  (d.y, d.x), (-d.y, d.x), (d.y, -d.x), (-d.y, -d.x)]

proc offset(n: int): Point = (coord[n].x - coord[1].x, coord[n].y - coord[1].y)

proc place(n, k: int): Point =
  let t = transforms(offset(n))[k]
  (A.x + t.x, A.y + t.y)

for k in 0 ..< 8:
  if place(2, k) == B and place(3, k) == C:
    echo "p2: ", place(2026, k)

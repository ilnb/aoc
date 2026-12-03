import strutils

type Point = tuple[x, y: int]

proc mat[T](row, col: int): seq[seq[T]] =
  result = newSeq[seq[T]](row)
  for v in result.mitems: v = newSeq[T](col)

proc `div`(p: Point, x: int): Point =
  return (p.x div x, p.y div x)

let lines = "input".readFile.strip.splitLines
let N = lines.len

var points: seq[Point] = @[]
var hasPoint = mat[bool](N, N)

for i, line in lines:
  for j, c in line:
    if c == '#':
      points.add((x: i, y: j))
      hasPoint[i][j] = true

proc countSquares(): Point =
  for i, p1 in points:
    let (x1, y1) = p1
    for j, p2 in points:
      if i == j: continue
#      p3.......p4
#      .        .
#      .        .
#      .        .
#      p1.......p2
      let (x2, y2) = p2
      let dx = x2 - x1
      let dy = y2 - y1
      let x3 = x1 - dy
      let y3 = y1 + dx
      let x4 = x2 - dy
      let y4 = y2 + dx

      if x3 in 0 ..< N and y3 in 0 ..< N and
         x4 in 0 ..< N and y4 in 0 ..< N and
         hasPoint[x3][y3] and hasPoint[x4][y4]:
        inc result.y
        if dx == 0 or dy == 0:
          inc result.x

  result = result div 4

let (p1, p2) = countSquares()
echo "p1: ", p1
echo "p2: ", p2

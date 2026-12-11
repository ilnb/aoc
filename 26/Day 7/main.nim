import strutils, tables

let lines = "input".readFile.strip.splitLines

var nameIdx: Table[string, int]
proc getIdx(node: string): int {.discardable.} = nameIdx.mgetOrPut(node, nameIdx.len)

# preprocess for len
for line in lines:
  let parts = line.split(' ')
  parts[0].getIdx
  if parts[2][0] == 'b':
    parts[3].getIdx
    parts[5].getIdx
  elif parts[2][0] in ['+', '-']:
    parts[4].getIdx

let n = nameIdx.len
var
  rowsX: seq[seq[float]]
  rowsY: seq[seq[float]]

proc addEq(coeffs: seq[tuple[v: int, c: float]], rhsX: float, rhsY: float) =
  var
    rx = newSeq[float](n + 1)
    ry = newSeq[float](n + 1)
  for (v, c) in coeffs:
    rx[v] += c
    ry[v] += c
  rx[n] = rhsX
  ry[n] = rhsY
  rowsX.add rx
  rowsY.add ry

for line in lines:
  let parts = line.split(' ')
  let a = parts[0].getIdx
  case parts[2][0]
  of 'a':
    let p = parts[3].split(',')
    addEq(@[(a, 1.0)], p[0].parseInt.float, p[1].parseInt.float)
  of '+', '-':
    let p = parts[2].split(',')
    let src = parts[4].getIdx
    addEq(@[(a, 1.0), (src, -1.0)], p[0].parseInt.float, p[1].parseInt.float)
  of 'b':
    let p = parts[3].getIdx
    let q = parts[5].getIdx
    addEq(@[(a, 2.0), (p, -1.0), (q, -1.0)], 0.0, 0.0)
  else:
    raise newException(ValueError, "Unexpected line format: " & line)

proc gauss(rows: seq[seq[float]], n: int): seq[float] =
  let m = a.len
  var
    a = rows
    pivots: seq[int]
    row = 0
  for col in 0 ..< n:
    if row == m: break
    var piv = row
    while piv < m and abs(a[piv][col]) < 1e-12:
      inc piv
    if piv == m: continue
    swap a[row], a[piv]
    let d = a[row][col]
    for j in col .. n:
      a[row][j] /= d
    for i in 0 ..< m:
      if i != row and abs(a[i][col]) > 1e-12:
        let f = a[i][col]
        for j in col .. n:
          a[i][j] -= f * a[row][j]
    pivots.add col
    inc row
  result = newSeq[float](n)
  for i in countdown(row - 1, 0):
    let col = pivots[i]
    var s = a[i][n]
    for j in col + 1 ..< n:
      s -= a[i][j] * result[j]
    result[col] = s

let
  sx = gauss(rowsX, n)
  sy = gauss(rowsY, n)
proc toPoint(name: string): tuple[x, y: int] = (sx[name.getIdx].int, sy[name.getIdx].int)

echo "SHOVEL: ", "SHOVEL".toPoint
echo "X: ", "X".toPoint

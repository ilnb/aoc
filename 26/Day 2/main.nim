import strutils, tables

const chars = "roygbv"

type
  SparseArray[T] = object
    data: array[chars.len, T]

func toIdx(c: char): int {.inline.} =
  case c
  of 'r': 0
  of 'o': 1
  of 'y': 2
  of 'g': 3
  of 'b': 4
  of 'v': 5
  else: raise newException(IndexDefect, "Unexpected char " & c)

proc `[]`[T](a: SparseArray[T], c: char): T {.inline.} =
  a.data[toIdx(c)]

proc `[]`[T](a: var SparseArray[T], c: char): var T {.inline.} =
  a.data[toIdx(c)]

proc `[]=`[T](a: var SparseArray[T], c: char, val: T) {.inline.} =
  a.data[toIdx(c)] = val

var dist: SparseArray[SparseArray[int]]
for i, c1 in chars:
  for j, c2 in chars:
    if i == j: dist[c1][c2] = chars.len
    else: dist[c1][c2] = (j - i + chars.len) mod chars.len

let line = "input".readFile.strip

var p1, p2 = 0
var curr = 'r'
for next in line:
  p1 = p1 + dist[curr][next]
  curr = next

var counts = line.toCountTable()

const greedyOrder = "rvbgyo"
curr = 'r'
for c in greedyOrder:
  if counts[c] == 0: continue
  p2 += dist[curr][c]
  p2 = p2 + 6 * (counts[c] - 1)
  curr = c

echo "p1: ", p1
echo "p2: ", p2

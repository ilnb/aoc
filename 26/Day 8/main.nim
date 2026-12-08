import math, strutils

let lines = "input".readFile.splitLines

let
  seed = lines[0].split(' ')[^1]
  start = lines[1].split(' ')[^1].parseInt - 1 # 0-indexed
  length = lines[2].split(' ')[^1].parseInt

# for origLen = L, after step s, len = L + s(s+1)/2
# so min steps needed for idx to procure:
# s(s-1)/2 <= idx - L < s(s+1)/2
# and by setting diff = s(s+1)/2, we get
# s = floor((sqrt(8diff + 1) - 1)/2) + 1
#
# unwinding step s (prevLen = L + (s-1)s/2):
# step s appends [s-1 .. 2s-2] reversed at prevLen..prevLen+s-1
# so for offset = idx - prevLen, idx mirrors around pivot (s-1):
# idx -> (s-1) + (s-1 - offset) = 2s - 2 - offset
# since new idx <= 2s - 2 < prevLen, walk s down until idx < L
proc charAt(idx: int): char =
  var idx = idx
  let origLen = seed.len

  var s = 0
  if idx >= origLen:
    let diff = idx - origLen
    s = ((sqrt((8 * diff + 1).float) - 1.0) / 2.0).int + 1
    while origLen + (s - 1) * s div 2 > idx: dec s
    while origLen + s * (s + 1) div 2 <= idx: inc s

  while idx >= origLen:
    let prevLen = origLen + (s - 1) * s div 2
    if idx >= prevLen:
      let offset = idx - prevLen
      idx = (s - 1) + (s - 1 - offset)
    dec s

  return seed[idx]

proc slice(idx, len: int): string =
  result = newString(len)
  for i in 0 ..< len:
    result[i] = charAt(idx + i)

echo "p1: ", slice(start, length)
echo "p2: ", slice(start + 100000000000000, length)

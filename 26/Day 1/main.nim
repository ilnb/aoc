import tables, strutils, sequtils

var count = initCountTable[int](initialSize = 10)

for line in "input".lines:
  let val = line.strip.parseInt
  count.inc(val)
count.sort()

let items = toSeq(count.pairs)

var p1, p2 = 1'u64
for i in countup(items.low, 2):
  p1 = p1 * uint64(items[i][0])
for i in countdown(items.high, items.high - 2):
  p2 = p2 * uint64(items[i][0])

echo "p1: ", p1
echo "p2: ", p2

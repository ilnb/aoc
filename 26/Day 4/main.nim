import strutils

let lines = "input".readFile.strip.splitLines

var buf: array[20000, char]
var entire: string

proc minPeriod(s: string): int =
  var curr = 1
  while true:
    for k in 0 ..< curr: buf[k] = '?'
    var ok = true
    for i, c in s:
      if c == '?': continue
      let j = i mod curr
      if buf[j] == '?':
        buf[j] = c
      elif buf[j] != c:
        ok = false
        break
    if ok: return curr
    inc curr

var p1 = 0
for line in lines:
  p1 = p1 + minPeriod(line)
  entire.add(line.strip)

echo "p1: ", p1
echo "p2: ", minPeriod(entire)

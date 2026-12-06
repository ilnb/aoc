import strutils, strformat, sets

let line = "input".readFile.strip
let splitted = line.split(' ')

type
  OpKind = enum
    addDig, mulDig, divDig, repDig, oct, popDig

  Op = object
    case kind: OpKind
    of addDig, mulDig, divDig:
      dig: int
    of repDig:
      orig, to: int
    of oct, popDig:
      discard

var ops = newSeq[Op](splitted.len)
for i, op in splitted:
  if op.len == 6:
    if op[1] == 'b':
      ops[i] = Op(kind: popDig)
    elif op[2] == '-':
      ops[i] = Op(kind: repDig, orig: op[1].ord - '0'.ord, to: op[^2].ord - '0'.ord)
  elif op.len == 5:
    ops[i] = Op(kind: oct)
  elif op.len == 4:
    if op[1] == '*':
      ops[i] = Op(kind: mulDig, dig: op[2].ord - '0'.ord)
    elif op[1] == '/':
      ops[i] = Op(kind: divDig, dig: op[2].ord - '0'.ord)
  elif op.len == 3:
    ops[i] = Op(kind: addDig, dig: op[1].ord - '0'.ord)

var
  nums: HashSet[int]
  max = 3
  tries, num: int

template runner(procName: untyped, logic: untyped) =
  proc procName() =
    for op in ops:
      let save = num
      case op.kind:
      of addDig: num = num * 10 + op.dig
      of mulDig: num = num * op.dig
      of divDig: num = num div op.dig
      of oct:    num = fmt"{num:o}".parseInt
      of popDig: num = num div 10
      of repDig:
        if num == 0:
          if op.orig == 0:
            num = op.to
        else:
          var (tmp, mult) = (num, 1)
          num = 0
          while tmp > 0:
            var d = tmp mod 10
            if d == op.orig:
              d = op.to
            num += d * mult
            mult *= 10
            tmp = tmp div 10

      logic
      num = save
  procName()

var p1, p2 = 0

runner(runP1):
  if tries < max:
    nums.incl(num)
    inc tries
    runP1()
    dec tries

for x in nums: p1 += x

nums.clear()
nums.incl(0)
num = 0
runner(runP2):
  if num < 10000 and not nums.containsOrIncl(num):
    runP2()

for x in nums: p2 += x

echo "p1: ", p1
echo "p2: ", p2

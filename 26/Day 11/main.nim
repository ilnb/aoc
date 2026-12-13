import algorithm, parseutils, strutils

type
  OpKind = enum
    okLiteral, okAcc

  Op = object
    case kind: OpKind
    of okLiteral: val: int
    of okAcc: discard

  Cmd = object
    op1, op2: Op
    op: char
    hasCmp: bool
    cmpOp1, cmpOp2: Op
    cmpOp: char

proc parseOp(line: string, idx: var int): Op =
  case line[idx]
  of '-', '0'..'9':
    var val: int
    idx += line.parseInt(val, start = idx)
    inc idx
    result = Op(kind: okLiteral, val: val)
  of 'a':
    idx += 4
    result = Op(kind: okAcc)
  else:
    raise newException(ValueError, "Unexpected char: '" & $line[idx] & "'")

proc parseCmd(line: string): Cmd =
  var idx = 6
  result.op1 = parseOp(line, idx)
  result.op = line[idx]
  idx += 2
  result.op2 = parseOp(line, idx)

  if idx < line.len:
    result.hasCmp = true
    idx += 3
    result.cmpOp1 = parseOp(line, idx)
    result.cmpOp = line[idx]
    idx += 2
    result.cmpOp2 = parseOp(line, idx)

let lines = "input".readFile.strip.splitLines
var cmds: seq[Cmd]
for line in lines:
  cmds.add line.parseCmd

proc eval(op: Op, acc: int): int =
  case op.kind
  of okLiteral: op.val
  of okAcc: acc

proc run(init: int): int =
  result = init
  for cmd in cmds:
    var doOp = true
    if cmd.hasCmp:
      let lhs = eval(cmd.cmpOp1, result)
      let rhs = eval(cmd.cmpOp2, result)
      case cmd.cmpOp
      of '<': doOp = lhs < rhs
      of '>': doOp = lhs > rhs
      else: raise newException(ValueError, "Unexpected op: '" & $cmd.cmpOp & "'")

    if doOp:
      let lhs = eval(cmd.op1, result)
      let rhs = eval(cmd.op2, result)
      case cmd.op
      of '+': result = lhs + rhs
      of '-': result = lhs - rhs
      else: raise newException(ValueError, "Unexpected op: '" & $cmd.op & "'")

type Range = object
  low, hi: int

proc mergeRanges(ranges: var seq[Range]): seq[Range] =
  if ranges.len == 0: return @[]
  ranges.sort(proc(a, b: Range): int = cmp(a.low, b.low))
  result.add(ranges[0])
  for i in 1 ..< ranges.len:
    if ranges[i].low <= result[^1].hi + 1:
      result[^1].hi = max(result[^1].hi, ranges[i].hi)
    else:
      result.add(ranges[i])

proc invertAssign(cmd: Cmd, r: Range): Range =
  if cmd.op == '+':
    let k = if cmd.op1.kind == okLiteral: cmd.op1.val else: cmd.op2.val
    Range(low: r.low - k, hi: r.hi - k)
  elif cmd.op1.kind == okAcc:
    let k = cmd.op2.val
    Range(low: r.low + k, hi: r.hi + k)
  else:
    let k = cmd.op1.val
    Range(low: k - r.hi, hi: k - r.low)

proc applyCond(cmd: Cmd, r: Range, needed: bool): Range =
  if not cmd.hasCmp:
    return if needed: r else: Range(low: 1, hi: 0)

  var less = cmd.cmpOp == '<'
  var lim: int
  if cmd.cmpOp1.kind == okAcc:
    lim = cmd.cmpOp2.val
  else:
    lim = cmd.cmpOp1.val
    less = not less

  if needed:
    if less: Range(low: r.low, hi: min(r.hi, lim - 1))
    else:      Range(low: max(r.low, lim + 1), hi: r.hi)
  else:
    if less: Range(low: max(r.low, lim), hi: r.hi)
    else:      Range(low: r.low, hi: min(r.hi, lim))

proc revRun(acc: int): int =
  var ranges = @[Range(low: acc, hi: acc)]
  for i in countdown(cmds.high, 0):
    let cmd = cmds[i]
    var next: seq[Range]
    for r in ranges:
      let ret = applyCond(cmd, invertAssign(cmd, r), true)
      if ret.low <= ret.hi: next.add(ret)

      if cmd.hasCmp:
        let ret = applyCond(cmd, r, false)
        if ret.low <= ret.hi: next.add(ret)
    ranges = mergeRanges(next)

  for r in ranges:
    result += (r.hi - r.low + 1)

echo "p1: ", run(2026)
echo "p2: ", revRun(2026)

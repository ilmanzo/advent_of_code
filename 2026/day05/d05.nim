import std/[strutils, monotimes, times, os]

type
  Kind = enum kMul, kDiv, kOct, kBksp, kAppend, kSwap
  Button = object
    kind: Kind
    a, b: int

func octalAsDecimal(v: int): int =
  var v = v
  var place = 1
  while v > 0:
    result += place * (v mod 8)
    v = v div 8
    place *= 10

func swapDigit(v, frm, to: int): int =
  var v = v
  var place = 1
  while true:
    let d = v mod 10
    result += place * (if d == frm: to else: d)
    v = v div 10
    place *= 10
    if v == 0: break

func parseButton(tok: string): Button =
  let l = tok.strip[1 .. ^1]
  case l[0]
  of '*': Button(kind: kMul, a: ord(l[1]) - ord('0'))
  of '/': Button(kind: kDiv, a: ord(l[1]) - ord('0'))
  of 'o': Button(kind: kOct)
  of 'b': Button(kind: kBksp)
  else:
    if l[1] == ']': Button(kind: kAppend, a: ord(l[0]) - ord('0'))
    else: Button(kind: kSwap, a: ord(l[0]) - ord('0'), b: ord(l[3]) - ord('0'))

func press(b: Button, v: int): int {.inline.} =
  case b.kind
  of kMul: v * b.a
  of kDiv: v div b.a
  of kOct: octalAsDecimal(v)
  of kBksp: v div 10
  of kAppend: 10 * v + b.a
  of kSwap: swapDigit(v, b.a, b.b)

const N = 10_000

proc sumReachable(buttons: seq[Button], part2: static bool): int =
  var reached: array[N, bool]
  var qv, qp: array[N, int]
  reached[0] = true
  var head = 0
  var tail = 1
  while head < tail:
    let v = qv[head]
    let p = qp[head]
    inc head
    for b in buttons:
      let nx = b.press(v)
      let ok = when part2: nx < N else: p < 3 and nx < N  # D version lacks nx<N in part1: OOB if input allows
      if ok and not reached[nx]:
        reached[nx] = true
        qv[tail] = nx
        qp[tail] = p + 1
        inc tail
  for v, hit in reached:
    if hit: result += v

when isMainModule:
  var buttons: seq[Button]
  for tok in readFile(paramStr(1)).splitWhitespace: buttons.add parseButton(tok)
  let t = getMonoTime()
  echo buttons.sumReachable(false), " ", buttons.sumReachable(true)
  echo "time: ", (getMonoTime() - t).inMicroseconds, " us"

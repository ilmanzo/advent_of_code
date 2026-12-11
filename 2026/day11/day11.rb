
# intervals=array of sorted, disjoint Integer Ranges
def clip(rs, lo, hi) = rs.filter_map { ([it.begin, lo].max..[it.end, hi].min).then { it unless it.none? } }

def merge(rs)
  rs.sort_by(&:begin).each_with_object([]) do |r, acc|
    if acc.any? && r.begin <= acc.last.end + 1
      acc[-1] = acc.last.begin..[acc.last.end, r.end].max
    else
      acc << r
    end
  end
end

INF = 10**20
OP = /^acc = (?:acc \+ (?<c>-?\d+)|(?<c>-?\d+) - (?<r>acc))(?: if acc (?<op>[<>]) (?<x>-?\d+))?$/

# reverse-evaluate: preimage = (inverse op ∩ cond domain) ∪ (untouched ∩ ¬cond)
def part2(input)
  input.lines.reverse.reduce([2026..2026]) do |s, line|
    m = line.match(OP) or next s
    c, x = m[:c].to_i, m[:x].to_i
    keep, stay = case m[:op]
                 in ">" then [[x + 1, INF], [-INF, x]]
                 in "<" then [[-INF, x - 1], [x, INF]]
                 in nil then [[-INF, INF], [1, 0]]
                 end
    inv = s.map { m[:r] ? (c - it.end)..(c - it.begin) : (it.begin - c)..(it.end - c) }
    merge(clip(inv, *keep) + clip(s, *stay))
  end.sum(&:size)
end

input = File.read("input.txt")
acc = 2026
puts eval(input), part2(input)

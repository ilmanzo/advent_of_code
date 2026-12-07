def add(dst, src, k) = src.each { |s, v| (dst[s] = dst.fetch(s, 0r) + k * v).zero? && dst.delete(s) }

def xy(s) = %w[#x #y].zip(s.split(",").map { -it.to_r }).to_h

def parse(line)
  case line.split
  in [a, _, "at", c] then { a => 1r, **xy(c) }
  in [b, _, c, "from", a] then { b => 1r, a => -1r, **xy(c) }
  in [c, _, "between", a, _, b] then { c => 2r, a => -1r, b => -1r }
  else {}
  end
end

env = File.foreach("input.txt").with_object({}) do |line, sol|
  e = {}
  parse(line).each { |k, v| add(e, sol.fetch(k, { k => 1r }), v) }
  pivot = e.keys.max
  next if !pivot || pivot[0] == "#"
  add(solved = {}, e, -1 / e.delete(pivot))
  sol.each_value { |prev| (v = prev.delete(pivot)) && add(prev, solved, v) }
  sol[pivot] = solved
end

{ "part1" => "SHOVEL", "part2" => "X" }.each do |part, name|
  next unless env[name]
  x, y = env[name].values_at("#x", "#y").map { it || 0r }
  raise "#{name} not integral" unless [x, y].all? { it.denominator == 1 }
  puts "#{part}: #{x.to_i},#{y.to_i}"
end

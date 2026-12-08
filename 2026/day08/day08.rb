def ch_at(k, s)
  while (d = k - seed.size) >= 0 {
    n = (Integer.sqrt(8 * d + 1) - 1) / 2
    k = 2 * n - d + n * (n + 1) / 2 }
  s[k]
end

seed, start, len = File.read("input.txt").scan(/: (\w+)/).flatten
pw = ->(ofs) { len.to_i.times.map { ch_at(start.to_i - 1 + ofs + it, seed) }.join }
puts pw[0], pw[100_000_000_000_000]

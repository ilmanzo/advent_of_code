input = File.readlines(ARGV[0]).map(&:to_i).tally.sort_by { -it[1] }.map(&:first)
p input.take(3).reduce(:*), input.last(3).reduce(:*)

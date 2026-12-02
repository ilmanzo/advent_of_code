import std;

immutable char[] COLORS = "roygbv";

long dist(dchar a, dchar b) => (COLORS.indexOf(b) - COLORS.indexOf(a) + 6 - 1) % 6 + 1;
long cost(R)(R seq) => zip(only('r').chain(seq), seq).map!(p => dist(p[0], p[1])).sum;

void main()
{
    auto input = readText("input.txt").strip;
    writeln("Part1=", cost(input));
    auto order = "rvbgyo".filter!(c => input.canFind(c)).array;
    writeln("Part2=", cost(order) + 6 * long(input.length - order.length));
}
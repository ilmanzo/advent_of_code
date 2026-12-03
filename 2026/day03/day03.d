import std;
import std.datetime.stopwatch : StopWatch, AutoStart;

void main()
{
    auto g = readText("input.txt").splitLines;
    bool at(int x, int y) => x >= 0 && y >= 0 && x < g.length && y < g[x].length && g[x][y] == '#';
    int[2][] pts;
    foreach (x, r; g) foreach (y, c; r) if (c == '#') pts ~= [cast(int) x, cast(int) y];
    auto ab = new long[2][](pts.length); // per-point counters: no shared writes between threads
    auto sw = StopWatch(AutoStart.yes);
    foreach (k, i; parallel(pts,1))
        foreach (j; pts[k + 1 .. $])
        {
            immutable dx = j[0] - i[0], dy = j[1] - i[1];
            if (at(i[0] - dy, i[1] + dx) && at(j[0] - dy, j[1] + dx))
            {
                ab[k][1]++;
                if (dy == 0) ab[k][0]++;
            }
        }
    writeln(ab.map!(p => p[0]).sum, " ", ab.map!(p => p[1]).sum / 2);
    writeln("time: ", sw.peek);
}

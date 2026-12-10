module d10;

import std;

struct Point
{
    int r, c;
    Point opBinary(string op : "+")(Point o) const => Point(r + o.r, c + o.c);
}

immutable Point[4] dirs = [Point(-1, 0), Point(1, 0), Point(0, 1), Point(0, -1)];

enum maxBots = 16;
alias Bots = Point[maxBots];
struct Grid
{
    string[] rows;
    Point[] bots, shelters;
    int[][] dist; // BFS

    this(string block)
    {
        rows = block.splitLines;
        foreach (r, row; rows)
            foreach (c, ch; row)
                if (ch == '@')
                    bots ~= Point(cast(int) r, cast(int) c);
                else if (ch == 'S')
                    shelters ~= Point(cast(int) r, cast(int) c);
        enforce(bots.length <= maxBots, "too many bots");

        dist = new int[][](rows.length, rows[0].length);
        foreach (ref d; dist)
            d[] = -1;
        foreach (s; shelters)
            dist[s.r][s.c] = 0;
        // BFS
        for (auto q = shelters.dup, i = 0UL; i < q.length; ++i)
            foreach (d; dirs)
            {
                auto n = q[i] + d;
                if (open(n) && distAt(n) < 0)
                {
                    dist[n.r][n.c] = distAt(q[i]) + 1;
                    q ~= n;
                }
            }
        enforce(bots.all!(b => distAt(b) >= 0), "bot cannot reach a shelter");
    }

    char opIndex(Point p) const
        => p.r >= 0 && p.r < rows.length && p.c >= 0 && p.c < rows[p.r].length ? rows[p.r][p.c] : '#';
    bool open(Point p) const => this[p] != '#';
    int distAt(Point p) const => dist[p.r][p.c];
}

long part1(const ref Grid g)
{
    return g.bots.map!(b => g.distAt(b)).sum(0L);
}

long part2(const ref Grid g)
{
    static struct State { int prio, cost; Bots bots; }

    immutable n = g.bots.length;
    int h(const ref Bots b) => b[0 .. n].map!(p => g.distAt(p)).maxElement;

    Bots start;
    start[0 .. n] = g.bots;
    int[Bots] best = [start: 0];
    auto heap = heapify!"a.prio > b.prio || a.prio == b.prio && a.cost > b.cost"([State(h(start), 0, start)]);

    while (!heap.empty)
    {
        auto s = heap.removeAny;
        if (s.cost > best[s.bots])
            continue;
        if (s.bots[0 .. n].all!(p => g[p] == 'S'))
        {
            return s.cost;
        }
        foreach (d; dirs)
        {
            Bots next = s.bots;
            foreach (ref p; next[0 .. n])
                if (g.open(p + d))
                    p = p + d;
            immutable cost = s.cost + 1;
            if (cost < best.get(next, int.max))
            {
                best[next] = cost;
                heap.insert(State(cost + h(next), cost, next));
            }
        }
    }
    assert(0, "no solution");
}

void main()
{
    long p1 = 1, p2 = 1;
    foreach (block; readText("input.txt").strip.splitter("\n\n"))
    {
        auto g = Grid(block);
        p1 *= part1(g);
        p2 *= part2(g);
    }
    writeln(p1,p2);
}

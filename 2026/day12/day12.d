import std.stdio;
import std.file : readText;
import std.string : split;
import std.algorithm : minElement, filter, map;
import std.array : array;
import std.container.array : Array;
import std.container.binaryheap : heapify;
import std.range : iota, repeat;
import std.typecons : Tuple, tuple;

enum int ROW = 1024;                           // row stride, much wider than any room
enum : int { L, R, U, D }                      // headings, also used as indices
immutable int[4] DIRS = [L, R, U, D];
immutable int[4] STEP = [-1, 1, -ROW, ROW];    // position offset per heading
int opposite(int heading) => heading ^ 1;

alias Cost = long;                            // costs exceed int range on far-away nodes
alias State = Tuple!(int, "pos", int, "heading");
alias Item = Tuple!(Cost, "cost", State, "node");
alias Grid = char[];                           // tile per position, '\0' = wall / outside
alias AdjMatrix = Cost[int][int][char];

char tileAt(const Grid layout, int pos) => pos >= 0 && pos < layout.length ? layout[pos] : '\0';

Grid readLayout(const string[] rows)
{
    auto layout = new char[rows.length * ROW];
    foreach (y, row; rows)
        foreach (x, tile; row)
            if (tile != '#')
                layout[x + y * ROW] = tile;
    return layout;
}

Cost[] shortestPaths(const Grid layout, const AdjMatrix shortcuts, const State[] sources)
{
    auto best = new Cost[layout.length * 4];    // indexed by pos * 4 + heading
    best[] = -1;
    auto frontier = heapify!"a.cost > b.cost"(Array!Item(sources.map!(s => Item(0, s))));

    while (!frontier.empty)
    {
        auto cost = frontier.front.cost, node = frontier.front.node;
        frontier.popFront;
        if (best[node.pos * 4 + node.heading] >= 0)
            continue;
        best[node.pos * 4 + node.heading] = cost;

        // intra-cell: move through the inner room
        foreach (exitDir, weight; shortcuts.get(layout[node.pos], null).get(node.heading, null))
            frontier.insert(Item(cost + weight, State(node.pos, exitDir)));

        // inter-cell: step to the neighbor
        auto next = node.pos + STEP[node.heading];
        if (layout.tileAt(next))
            frontier.insert(Item(cost + 1, State(next, node.heading.opposite)));
    }
    return best;
}

Cost[int][int] summarizeDoors(const Grid layout, const AdjMatrix shortcuts, int extent)
{
    State[int] gates;
    foreach (side; DIRS)
        gates[side] = State(extent / 2 * (STEP[side] + ROW + 1), side);

    Cost[int][int] hops;
    foreach (side, entry; gates)
    {
        auto reach = shortestPaths(layout, shortcuts, [entry]);
        foreach (otherSide, gate; gates)
            if (otherSide != side && reach[gate.pos * 4 + gate.heading] >= 0)
                hops[side][otherSide] = reach[gate.pos * 4 + gate.heading];
    }
    return hops;
}

void main()
{
    Grid[char] recursiveRooms, plainRooms;
    int recSize, plainSize;

    foreach (section; readText("input.txt").split("Room \"")[1 .. $])
    {
        auto words = section.split;
        if (!words.length)
            continue;
        recSize = cast(int)words[1].length;
        plainSize = cast(int)words[$ - 1].length;
        recursiveRooms[words[0][0]] = readLayout(words[1 .. 1 + recSize]);
        plainRooms[words[0][0]] = readLayout(words[1 + recSize .. $]);
    }

    // base layer: '.' allows free transition between all doors
    AdjMatrix shortcuts;
    foreach (side; DIRS)
        foreach (otherSide; DIRS)
            shortcuts['.'][side][otherSide] = 0;

    // bottom-up: 1 mundane layer + 8 recursive layers
    auto layers = [tuple(plainRooms, plainSize)] ~ tuple(recursiveRooms, recSize).repeat(8).array;
    foreach (layer; layers)
    {
        AdjMatrix upgraded;
        foreach (name, layout; layer[0])
            upgraded[name] = summarizeDoors(layout, shortcuts, layer[1]);
        shortcuts = upgraded;
    }

    auto sources = iota(recSize).map!(row => State(row * ROW, L)).array;
    auto best = shortestPaths(recursiveRooms['T'], shortcuts, sources);
    writeln(iota(recSize).map!(row => best[(row * ROW + recSize - 1) * 4 + R]).filter!(c => c >= 0).minElement);
}

import std.algorithm : countUntil, filter, find, map, maxElement;
import std.array : array;
import std.container.array : Array;
import std.file : readText;
import std.range : iota;
import std.stdio : writefln;
import std.string : lineSplitter;

// Costanti per le direzioni (maschere di bit)
enum UP = 1, RIGHT = 2, DOWN = 4, LEFT = 8;

immutable glyphs = "|-F7LJ";
immutable int[] masks = [UP | DOWN, LEFT | RIGHT, DOWN | RIGHT, DOWN | LEFT, UP | RIGHT, UP | LEFT];
immutable int[] costs = [2, 3, 5, 7, 11, 13];

// Converte un carattere della mappa nella sua maschera direzionale
int shapeOf(char ch) { immutable i = glyphs.countUntil(ch); return i < 0 ? 0 : masks[i]; }
// Restituisce il costo associato a una determinata maschera direzionale
int costOf(int mask) { immutable i = masks.countUntil(mask); return i < 0 ? 0 : costs[i]; }

// Connessione locale per un nodo: nodo destinazione, indice dell'arco, direzione
struct Link { int node, edge, dir; }
// Arco non orientato globale che collega due nodi
struct Edge { int a, b; }

struct Node {
    int r, c, shape;
    Link[4] slots;
    int degree;

    inout(Link)[] links() inout return { return slots[0 .. degree]; }
    void connect(Link l) { slots[degree++] = l; }
}

/// Rappresentazione immutabile a griglia: le celle sono nodi, i vicini ortogonali formano gli archi.
final class Board {
    Node[] nodes;
    Edge[] edges;

    this(string text) {
        auto lines = text.lineSplitter.filter!(l => l.length).array;
        immutable w = lines.map!(l => l.length).maxElement;
        auto id = new int[lines.length * w];
        id[] = -1;

        // Inizializza i nodi ignorando i blocchi '#'
        foreach (r, line; lines)
            foreach (c, ch; line)
                if (ch != '#') {
                    id[r * w + c] = cast(int) nodes.length;
                    nodes ~= Node(cast(int) r, cast(int) c, shapeOf(ch));
                }

        static struct Step { int dr, dc, here, there; }
        static immutable steps = [Step(0, 1, RIGHT, LEFT), Step(1, 0, DOWN, UP)];

        // Costruisce gli archi tra i nodi adiacenti (orizzontali e verticali)
        foreach (a, ref n; nodes)
            foreach (s; steps) {
                immutable r = n.r + s.dr, c = n.c + s.dc;
                if (r >= lines.length || c >= w || id[r * w + c] < 0) continue;
                immutable o = id[r * w + c], e = cast(int) edges.length;
                edges ~= Edge(cast(int) a, o);
                n.connect(Link(o, e, s.here));
                nodes[o].connect(Link(cast(int) a, e, s.there));
            }
    }
}

/// Propagazione dei vincoli sugli archi (stato: 1 attivo, -1 disattivo, 0 indefinito) tramite trail per l'undo.
class PathSolver {
    protected const Board board;
    protected int[] state, on, open;
    protected int count;

    private static struct Undo { int* slot; int old; }
    private static struct Assign { int edge, value; }
    protected Array!Undo trail;
    private Array!Assign queue;

    this(const Board b) {
        board = b;
        state = new int[b.edges.length];
        on = new int[b.nodes.length];
        open = b.nodes.map!(n => int(n.degree)).array;
    }

    long solve() { return seed() ? printTime() : -1; }

    // Salva il vecchio valore per consentire l'undo e aggiorna la variabile
    protected void set(ref int slot, int value) {
        trail.insertBack(Undo(&slot, slot));
        slot = value;
    }

    // Ripristina lo stato ripercorrendo le modifiche a ritroso
    protected void undo(size_t mark) {
        foreach_reverse (u; trail[mark .. $]) *u.slot = u.old;
        trail.length = mark;
    }

    protected void push(int edge, int value) { queue.insertBack(Assign(edge, value)); }

    private bool fail() {
        queue.clear();
        return false;
    }

    /// Hook richiamato quando viene attivato l'arco x–y; se ritorna false indica una contraddizione.
    protected bool linked(int, int) { return true; }

    // Controlla che i vincoli di grado del percorso siano rispettati (0 o 2 connessioni per nodo)
    private bool rules(int x) {
        immutable used = on[x], free = open[x];
        if (used + free < 2) return false;
        if (free && (used == 2 || used + free == 2))
            foreach (l; board.nodes[x].links)
                if (!state[l.edge]) push(l.edge, used == 2 ? -1 : 1);
        return true;
    }

    // Processa la coda delle assegnazioni deducendo automaticamente gli archi forzati
    protected bool propagate() {
        while (!queue.empty) {
            immutable a = queue.back;
            queue.removeBack();
            if (state[a.edge] == a.value) continue;
            if (state[a.edge]) return fail();

            immutable x = board.edges[a.edge].a, y = board.edges[a.edge].b;
            set(state[a.edge], a.value);
            set(open[x], open[x] - 1);
            set(open[y], open[y] - 1);

            if (a.value == 1) {
                if (on[x] == 2 || on[y] == 2) return fail();
                set(on[x], on[x] + 1);
                set(on[y], on[y] + 1);
                set(count, count + 1);
                if (!linked(x, y)) return fail();
            }
            if (!rules(x) || !rules(y)) return fail();
        }
        return true;
    }

    // Assegna gli stati iniziali in base ai caratteri prefissati sulla griglia
    protected bool seed() {
        foreach (x, const ref n; board.nodes) {
            if (n.shape) {
                int sides;
                foreach (l; n.links) {
                    sides |= l.dir;
                    push(l.edge, n.shape & l.dir ? 1 : -1);
                }
                if (n.shape & ~sides) return fail();
            }
            if (!rules(cast(int) x)) return fail();
        }
        return propagate();
    }

    // Calcola il punteggio finale (tempo) in base alla configurazione valida
    protected long printTime() const {
        long total;
        foreach (x, const ref n; board.nodes) {
            if (open[x]) continue;
            int mask;
            foreach (l; n.links)
                if (state[l.edge] == 1) mask |= l.dir;
            total += costOf(mask) * (1 + n.r + 1000L * n.c);
        }
        return total;
    }
}

/// Estende PathSolver aggiungendo il backtracking per i nodi irrisolti e garantendo l'unicità del ciclo.
final class LoopSolver : PathSolver {
    private int[] end;
    private bool[] seen;
    private Array!int todo;

    private static struct Frame { int edge, node; size_t mark; }

    this(const Board b) {
        super(b);
        end = iota(cast(int) b.nodes.length).array;
        seen = new bool[b.nodes.length];
    }

    override long solve() { return seed() && search() ? printTime() : -1; }

    // Previene che il ciclo si chiuda prematuramente unendo le estremità prima di coprire tutti i nodi
    protected override bool linked(int x, int y) {
        immutable ex = end[x], ey = end[y];
        if (ex == y) return count == board.nodes.length; // la chiusura del ciclo deve coprire tutto
        set(end[ex], ey);
        set(end[ey], ex);
        if (count + 1 < board.nodes.length)
            foreach (l; board.nodes[ex].links)
                if (l.node == ey && !state[l.edge]) push(l.edge, -1);
        return true;
    }

    // Verifica la connettività globale della rete per tagliare i percorsi morti
    private bool connected() {
        seen[] = false;
        seen[0] = true;
        todo.clear();
        todo.insertBack(0);
        size_t reached = 1;
        while (!todo.empty) {
            immutable x = todo.back;
            todo.removeBack();
            foreach (l; board.nodes[x].links)
                if (!seen[l.node] && state[l.edge] != -1) {
                    seen[l.node] = true;
                    reached++;
                    todo.insertBack(l.node);
                }
        }
        return reached == seen.length;
    }

    // Esegue una ricerca DFS assegnando per prova gli archi non definiti
    private bool search() {
        if (!connected()) return false;
        Array!Frame stack;
        for (int lo = 0;;) {
            while (lo < open.length && !open[lo]) lo++;
            if (lo == open.length) return true;

            // open[lo] > 0 garantisce la presenza di almeno un arco indefinito
            immutable e = board.nodes[lo].links.find!(l => !state[l.edge])[0].edge;
            stack.insertBack(Frame(e, lo, trail.length));
            push(e, 1);

            while (!(propagate() && connected())) {
                if (stack.empty) return false;
                immutable f = stack.back;
                stack.removeBack();
                undo(f.mark);
                lo = f.node;
                push(f.edge, -1);
            }
        }
    }
}

// Esecuzione automatica dei test sui file d'esempio
unittest {
    void check(string file, long path, long loop) {
        auto b = new Board(readText(file));
        assert(new PathSolver(b).solve() == path);
        assert(new LoopSolver(b).solve() == loop);
    }
    check("sample1.txt", 290_521, 662_985);
    check("sample2.txt", 1_853_455, 2_663_193);
}

// Punto di ingresso del programma
void main() {
    auto board = new Board(readText("input.txt"));
    writefln("Part1=%d\nPart2=%d", new LoopSolver(board).solve(), new PathSolver(board).solve());
}
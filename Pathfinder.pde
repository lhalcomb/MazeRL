import java.util.*; 

public class Pathfinder{
  
  private Maze maze;
  private PriorityQueue<Cell> openSet = new PriorityQueue<>();
  private Queue<Cell> bfsQueue = new LinkedList<>();
  private Set<Cell> closedSet = new HashSet<>();
  private List<Cell> path = new ArrayList<>();
  
  private Cell startCell, endCell;
  private boolean running = false;
  private String mode = ""; // initially empty, if you call a pathfinding algorithm it will convert to "ASTAR", "BFS"

  public Pathfinder(Maze maze, Cell startCell, Cell endCell) {
    this.maze = maze;
    this.maze.initializeCosts();
    
    this.startCell = startCell;
    this.endCell = endCell;
    
  }
  public void reset() {
    openSet.clear();
    bfsQueue.clear();
    closedSet.clear();
    path.clear();
    running = false;
    finished = false;
    maze.initializeCosts();
  }

  public void startAStar() {
    reset();
    this.mode = "ASTAR";
    
    startCell.cost = 0;
    startCell.heuristic = startCell.heuristicManhattan(endCell);
    openSet.add(startCell);
    running = true;
  }

  public void startBFS() {
    reset();
    this.mode = "BFS";

    bfsQueue.add(startCell);
    closedSet.add(startCell);
    running = true;
  }

  public void step() {
    if (!running) return;
    if (mode.equals("ASTAR")) stepAStar();
    else if (mode.equals("BFS")) stepBFS();
  }

  private void stepAStar() {
    if (openSet.isEmpty()) {
      running = false;
      finished = true;
      return;
    }

    Cell current = openSet.remove();
    closedSet.add(current);

    if (current == endCell) {
      running = false;
      finished = true;
      path = maze.reconstruct_path(current);
      return;
    }

    for (Cell neighbor : maze.getNeighborsWithoutWalls(current, maze.grid)) {
      if (closedSet.contains(neighbor)) continue;

      float moveCost = current.cost + 1;
      if (moveCost < neighbor.cost) {
        openSet.remove(neighbor);
        neighbor.cost = moveCost;
        neighbor.heuristic = neighbor.heuristicManhattan(endCell);
        neighbor.parent = current;
        openSet.add(neighbor);
      }
    }
    path = maze.reconstruct_path(current);
  }

  private void stepBFS() {
    if (bfsQueue.isEmpty()) {
      running = false;
      finished = true;
      return;
    }

    Cell current = bfsQueue.remove();
    if (current == endCell) {
      running = false;
      finished = true;
      path = maze.reconstruct_path(current);
      return;
    }

    for (Cell neighbor : maze.getNeighborsWithoutWalls(current, maze.grid)) {
      if (!closedSet.contains(neighbor)) {
        closedSet.add(neighbor);
        neighbor.parent = current;
        bfsQueue.add(neighbor);
      }
    }
    path = maze.reconstruct_path(current);
  }

  public boolean isRunning() { return running; }
  public List<Cell> getPath() { return path; }
}
  

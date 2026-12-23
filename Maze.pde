import java.util.*;
import java.util.Collections;

class Maze {
    public static final float Infinity = Float.POSITIVE_INFINITY;
    public List<Cell> grid = new ArrayList<>();
    
    public Maze(List<Cell> grid) {
    this.grid = grid;
  }

  public void initializeCosts() {
    for (int i = 0; i < grid.size(); i++) {
      this.grid.get(i).cost = Infinity;
      this.grid.get(i).parent = null;
    }
  }

  public List<Cell> reconstruct_path(Cell end) {
    List<Cell> path = new ArrayList<>();
    Cell current = end;

    while (current != null) {
      path.add(current);
      current = current.parent;
    }
    
    Collections.reverse(path);

    return path;
  }

  public Stack<Cell> getNeighborsWithoutWalls(Cell cell, List<Cell> grid) {
    Stack<Cell> neighbors = new Stack<>();
    int topIdx = cell.index(cell.x, cell.y - 1);
    int rightIdx = cell.index(cell.x + 1, cell.y);
    int bottomIdx = cell.index(cell.x, cell.y + 1);
    int leftIdx = cell.index(cell.x - 1, cell.y);
    
    Cell top = (topIdx != -1) ? grid.get(topIdx) : null;
    Cell right = (rightIdx != -1) ? grid.get(rightIdx) : null;
    Cell bottom = (bottomIdx != -1) ? grid.get(bottomIdx) : null;
    Cell left = (leftIdx != -1) ? grid.get(leftIdx) : null;
    
    // Check if cell exist then see if a wall is there, if no wall and a cell exist? we got a neighbor. Push it to the stack
    if ((top != null) && !cell.walls[Cell.TOP]) neighbors.push(top);
    if ((right != null) && !cell.walls[Cell.RIGHT]) neighbors.push(right);
    if ((bottom != null) && !cell.walls[Cell.BOTTOM]) neighbors.push(bottom);
    if ((left != null) && !cell.walls[Cell.LEFT]) neighbors.push(left);

    return neighbors;
  }
  
  public void resetGrid(Stack<Cell> stack){
     // reset grid of cells on new call and clear stack
    stack.clear();
    for (Cell c : this.grid) {
      c.visited = false;
      Arrays.fill(c.walls, true);
    }
  }
  
  public void stepDFS(Stack<Cell> stack) {
    if (stack.size() == 0) return;
  
    Cell current = stack.peek();
    highlightCurrent(current);
  
    Cell next = current.checkNeighbors(grid);
    if (next != null) {
      next.visited = true;
      removeWalls(current, next);
      stack.push(next);
      highlightCurrent(next);
    }else{
      stack.pop();
    }
  }
  
  // Static methods
  
  // add to Maze class
  void removeWalls(Cell a, Cell b) {
    float x = a.x - b.x;
    if (x == 1) {
      a.walls[Cell.LEFT] = false;
      b.walls[Cell.RIGHT] = false;
    } else if (x == -1) {
      a.walls[Cell.RIGHT] = false;
      b.walls[Cell.LEFT] = false;
    }
  
    float y = a.y - b.y;
    if (y == 1) {
      a.walls[Cell.TOP] = false;
      b.walls[Cell.BOTTOM] = false;
    } else if (y == -1) {
      a.walls[Cell.BOTTOM] = false;
      b.walls[Cell.TOP] = false;
    }
  }
}

import java.util.*;
import java.util.Stack;

class Cell implements Comparable<Cell> {
  public static final float Infinity = Float.POSITIVE_INFINITY;
  public static final int TOP = 0, RIGHT = 1, BOTTOM = 2, LEFT = 3;
  public boolean[] walls = { true, true, true, true };
  
  public int x, y, cols, rows, w;
  public boolean visited; 
  
  float cost, heuristic, reward;
  public Cell parent = null; 
  
  public Cell(int x, int y, int cols, int rows, int w) {
    this.x = x;
    this.y = y;
    this.cols = cols;
    this.rows = rows;
    this.w = w;

    this.visited = false;
    

    this.cost = Infinity;
    this.heuristic = 0.0;
    
    this.reward = 0.0;
    this.parent = null;
  }

  public void show() {
    int x = this.x * this.w;
    int y = this.y * this.w;

    stroke(0, 71, 171);
    if (this.walls[TOP]) line(x, y, x + this.w, y);
    if (this.walls[RIGHT]) line(x + this.w, y, x + this.w, y + this.w);
    if (this.walls[BOTTOM]) line(x + this.w, y + this.w, x, y + this.w);
    if (this.walls[LEFT]) line(x, y + this.w, x, y);

    if (this.visited) {
      noStroke();
      fill(255, 6, 0, 255);
      rect(x, y, this.w, this.w);
    }
  }

  // Get index of neighbor
  public int index(int x, int y) {
    if (x < 0 || y < 0 || x >= this.cols || y >= this.rows) {
      return -1;
    }
    return x + y * this.cols;
  }

  // Check unvisited neighbors
  public Cell checkNeighbors(List<Cell> grid) {
    Stack<Cell> neighbors = new Stack<>();
    
    int topIdx = this.index(this.x, this.y - 1);
    int rightIdx = this.index(this.x + 1, this.y);
    int bottomIdx = this.index(this.x, this.y + 1);
    int leftIdx = this.index(this.x - 1, this.y);
    
    Cell top = (topIdx != -1) ? grid.get(topIdx) : null;
    Cell right = (rightIdx != -1) ? grid.get(rightIdx) : null;
    Cell bottom = (bottomIdx != -1) ? grid.get(bottomIdx) : null;
    Cell left = (leftIdx != -1) ? grid.get(leftIdx) : null;
    
    if ((top != null) && !top.visited) neighbors.push(top);
    if ((right != null) && !right.visited) neighbors.push(right);
    if ((bottom != null) && !bottom.visited) neighbors.push(bottom);
    if ((left != null) && !left.visited) neighbors.push(left);

    if (neighbors.size() > 0) {
      int r = floor(random(neighbors.size()));
      return neighbors.get(r);
    } else {
      return null;
    }
  }

  public int heuristicManhattan(Cell end) {
    return Math.abs(this.x - end.x) + Math.abs(this.y - end.y);
  }
  
  public float fullCost(){
    return cost + heuristic;
  }
  
  @Override
  public int compareTo(Cell other) {
      int fullCompare = Double.compare(this.fullCost(), other.fullCost());
      if (fullCompare != 0) {
          return fullCompare;
      }
      // Tie-breaker: prefer the cell closer to the goal
      return Double.compare(this.heuristic, other.heuristic);
  }
  @Override
    public boolean equals(Object o) {
        if (this == o) return true; // if this cell object is equal to the other one, just return true. We're just looking at identical obj
        if (o == null || getClass() != o.getClass()) return false; // checker to make sure we have the same classes
        Cell cell = (Cell) o; // coerce to Cell obj
        return x == cell.x && y == cell.y; // are they at the same coordinate in the grid?
    }
  
    @Override
    public int hashCode() {
        return Objects.hash(y, x); // hash the row and col pos for quick look up in contains
    }
}

import java.util.*;

// file for definining holding the RLAgent classes

public class SarsaSolver extends RLAgent{
  int currentAction;
  public SarsaSolver(Maze maze, Cell startCell, Cell endCell, double alpha, double gamma, double epsilon){
    super(maze, startCell, endCell, alpha, gamma, epsilon);
    this.currentAction = 0;
  }
  
  @Override
  void step(){
    // 1. Take currentAction, observe nextCell and reward
    // 2. Choose nextAction A' from nextCell
    // 3. Update QTable using Q(nextCell, nextAction)
    // 4. currentCell = nextCell; currentAction = nextAction;
  }
  
  @Override
  public void reset() {
    super.reset(); // Runs RLAgent's reset logic first
    this.currentAction = chooseAction(startCell); // Picks fresh initial action
  }
}

public class eSarsaSolver extends RLAgent{
  
  public eSarsaSolver(Maze maze, Cell startCell, Cell endCell, double alpha, double gamma, double epsilon){
    super(maze, startCell, endCell, alpha, gamma, epsilon);
  }
  
  @Override
  void step(){
    
  }
} 

public class QSolver extends RLAgent { 
  
  public QSolver(Maze maze, Cell startCell, Cell endCell, double alpha, double gamma, double epsilon){
    super(maze, startCell, endCell, alpha, gamma, epsilon);
    
  }
  
  @Override
  void step(){
    if ((currentCell == endCell) || (stepCount >= maxSteps)){
      reset();
      return;
    }
    
    // 1. Choose action A from currentCell
    int stateIdx = currentCell.index(currentCell.x, currentCell.y);
    int action = chooseAction(currentCell);
    
    // 2. Take action A, observe nextCell and reward
    List<Cell> neighbors = getActions(currentCell);
    Cell nextCell = neighbors.get(action);
    
    // Safety check in case a wall was somehow selected
    if (nextCell == null) {
      nextCell = currentCell;
    }
    
    int nextStateIdx = nextCell.index(nextCell.x, nextCell.y);
    
    // 3. Update QTable using max Q(nextCell, a')
    double reward = reward(currentCell, nextCell);
    double maxQVal = getMaxValidQ(nextCell, nextStateIdx);
    
    double target = (nextCell == endCell) ? reward : reward + discountFactor * maxQVal;
    QTable[stateIdx][action] += learningRate * (target - QTable[stateIdx][action]);

    // 4. Move currentCell = nextCell
    currentCell = nextCell;
    stepCount++; // up the step count
  
  }
  
}

public abstract class RLAgent extends MazeMDP {
  protected Cell startCell, currentCell, endCell;
  protected double learningRate, discountFactor, explorationRate;
  protected double[][] QTable;
  
  public int episode = 0;
  public int stepCount = 0;
  public int maxSteps = 1000;
  public boolean isTraining = true;
  
  public boolean hasConverged = false;
  private int[] lastGreedyPolicy;
  private int stableEpisodes = 0;
  private final int REQUIRED_STABLE_EPISODES = 5;
  public List<Cell> optimalPath;

  public RLAgent(Maze maze, Cell startCell, Cell endCell, double alpha, double gamma, double epsilon) {
    super(maze, startCell, endCell, gamma);
    this.startCell = startCell;
    this.endCell = endCell;
    this.currentCell = startCell;
    this.learningRate = alpha;
    this.discountFactor = this.dcFactor;
    this.explorationRate = epsilon;
    this.QTable = new double[maze.grid.size()][4]; // 0:UP, 1:RIGHT, 2:DOWN, 3:LEFT
  }

  // actract function so each subclass implements its own transition and update logic
  public abstract void step();

  // Shared epsilon-greedy selection returning an action index (0-3)
  public int chooseAction(Cell state) {
    
    int bestAction = 0;
    
    List<Integer> validIndices = getValidActions(state);
    if (validIndices.size() > 0 && isTraining && random(0, 1) < explorationRate) {
      return validIndices.get((int) random(validIndices.size()));
    } else {
      int sIdx = state.index(state.x, state.y);
      bestAction = max(validIndices, sIdx, this.QTable);
    }
    return bestAction;
  }

  public void reset() {
    currentCell = startCell;
    stepCount = 0;
    episode++;
    checkConvergence();
    if (isTraining) {
      explorationRate = max(0.05, (float) explorationRate * 0.995); // lower exploration per episode
    }
    
  }
  
  protected void checkConvergence() {
    if (hasConverged) return;
  
    // 1. Extract the current greedy action (0-3) for every state
    int numStates = maze.grid.size();
    int[] currentPolicy = new int[numStates];
    for (int s = 0; s < numStates; s++) {
      Cell c = maze.grid.get(s);
      currentPolicy[s] = getGreedyAction(c, s); // argmax over valid actions 
    }
  
    // 2. Verify the greedy path actually reaches endCell without looping
    List<Cell> candidatePath = extractBestPath();
    boolean reachesGoal = !candidatePath.isEmpty() && candidatePath.get(candidatePath.size() - 1) == endCell;
  
    // 3. Check if the policy along that path (or across all states) stayed identical
    if (reachesGoal && lastGreedyPolicy != null && isPathPolicyIdentical(candidatePath, currentPolicy, lastGreedyPolicy)) {
      stableEpisodes++;
      if (stableEpisodes >= REQUIRED_STABLE_EPISODES && explorationRate <= 0.1) {
        hasConverged = true;
        optimalPath = candidatePath;
      }
    } else {
      stableEpisodes = 0;
    }
  
    lastGreedyPolicy = currentPolicy;
  }

  public double[][] getQTable() {
    return QTable;
  }

  public Cell getCurrentCell() {
    return currentCell;
  }
  
  public double getMaxValidQ(Cell state, int stateIdx) { // if there is a wall between a cell and a neighbor cell, we want the state-action value to be set to zero for only valid directions
  List<Cell> neighbors = getActions(state);
  double maxQ = Double.NEGATIVE_INFINITY;

  for (int a = 0; a < 4; a++) {
    if (neighbors.get(a) != null) {
      if (QTable[stateIdx][a] > maxQ) {
        maxQ = QTable[stateIdx][a];
      }
    }
  }
  return (maxQ == Double.NEGATIVE_INFINITY) ? 0.0 : maxQ;
}

 public List<Integer> getValidActions(Cell state){
  List<Cell> neighbors = getActions(state);
  List<Integer> validIndices = new ArrayList<>();
  
  for (int i = 0; i < 4; i++) {
    if (neighbors.get(i) != null) validIndices.add(i);
  }
  return validIndices;
}
  public int getGreedyAction(Cell c, int sIdx){
    List<Cell> neighbors = getActions(c);
    int bestAction = -1;
    double maxQ = Double.NEGATIVE_INFINITY;
    
    for (int a = 0; a < 4; a++) {
      if (neighbors.get(a) != null) {
        if (QTable[sIdx][a] > maxQ) {
          maxQ = QTable[sIdx][a];
          bestAction = a;
        }
      }
    }
    
    return bestAction;
}

  public List<Cell> extractBestPath(){
    List<Cell> bestPath = new ArrayList<>();
    HashSet<Cell> visited = new HashSet<>();
    
    Cell curr = startCell;
    bestPath.add(curr);
    visited.add(curr);
    
    while (curr.x != endCell.x || curr.y != endCell.y) {
      int sIdx = curr.index(curr.x, curr.y);
      int bestAction = getGreedyAction(curr, sIdx);
      if (bestAction == -1) return new ArrayList<>();
  
      Cell next = getActions(curr).get(bestAction);
      if (next == null || visited.contains(next)) {
        return new ArrayList<>(); // Must return empty list, NOT path!
      }
  
      bestPath.add(next);
      visited.add(next);
      curr = next;
    }

    return bestPath;
    
  }
  
  private boolean isPathPolicyIdentical(List<Cell> path, int[] currPolicy, int[] prevPolicy) {
  for (Cell c : path) {
    int idx = c.index(c.x, c.y);
    if (currPolicy[idx] != prevPolicy[idx]) {
      return false;
    }
  }
  return true;
}


}

/*
!--------------------------------------------!
*/

// functions for this file only

int max(List<Integer> validActions, int stateIdx, double[][] QTable){ // collects the action that has the max value at a given state index
  if (validActions.size() == 0){ return 0; }
  int bestAction = validActions.get(0);
  for (int a: validActions) {
    if (QTable[stateIdx][a] > QTable[stateIdx][bestAction]) {
        bestAction = a;
    }
    
  }
  return bestAction;
}



<T> T sample(List<T> list) { // sample an index from a list of objects and return that object
  if (list == null || list.isEmpty()) return null;
  return list.get(int(random(list.size())));
}

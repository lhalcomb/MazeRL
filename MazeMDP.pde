class MazeMDP {
  private Cell startCell, endCell;
  
  // Define MDP - (States, Actions, Transition, Reward, Discount factor, Horizon)
  Maze maze;
  double dcFactor; double initialReward = 0.0;
  
  public static final int UP = 0, RIGHT = 1, DOWN = 2, LEFT = 3;
  public MazeMDP(Maze maze, Cell startCell, Cell endCell, double dcFactor) {
    this.maze = maze; 
    this.dcFactor = dcFactor;
    
    this.startCell = startCell;
    this.endCell = endCell;
  }
  
  public List<Cell> getStates(){
    return this.maze.grid; 
  }
  
  public List<Cell> getActions(Cell currentState){
    List<Cell> actions = Arrays.asList(null, null, null, null); // initially {null, null, null, null} if we can take an action then replace idx with open cell
    
    int upIdx = currentState.index(currentState.x, currentState.y - 1);
    int rightIdx = currentState.index(currentState.x + 1, currentState.y);
    int downIdx = currentState.index(currentState.x, currentState.y + 1);
    int leftIdx = currentState.index(currentState.x - 1, currentState.y);
    
    Cell top = (upIdx != -1) ? grid.get(upIdx) : null;
    Cell right = (rightIdx != -1) ? grid.get(rightIdx) : null;
    Cell bottom = (downIdx != -1) ? grid.get(downIdx) : null;
    Cell left = (leftIdx != -1) ? grid.get(leftIdx) : null;
    
    if (!currentState.walls[Cell.TOP]){
      actions.set(UP, top);
    }
    if (!currentState.walls[Cell.RIGHT]){
      actions.set(RIGHT, right);
    }
    if (!currentState.walls[Cell.BOTTOM]){
      actions.set(DOWN, bottom);
    }
    if (!currentState.walls[Cell.LEFT]){
      actions.set(LEFT, left);
    }
    return actions;
  }
  
  public HashMap<Cell, Double> getTransition(Cell state){ // use in model based algorithms such as value iteration and policy iteration
    List<Cell> possibleActions = getActions(state);
    HashMap<Cell, Double> nextStates = new HashMap<>();
    double possibleActionsCount = 0.0; double prob = 0.0;
    
    for (Cell action: possibleActions){
      if (action != null){
        possibleActionsCount++;
      }
    }
    for (Cell action: possibleActions){
      if (action != null){
        prob = 1 / possibleActionsCount;
        nextStates.put(action, prob);
      }
    }
    
    return nextStates;
  }
  
  public float getReward(Cell state){
    return state.reward;
  }
  
  public void setReward(Cell state, Cell nextState){
      state.reward += reward(state, nextState);
  }
  
  public double reward(Cell currentState, Cell nextState){ // F(s', s) = gamma * phi(s') - phi(s) // shaped reward 
    if (currentState != endCell){
      return (this.dcFactor * ((-1) * (nextState.heuristicManhattan(endCell)) - currentState.heuristicManhattan(endCell)));
    }
    return 1.0;
  }
  
 public int getHorizon(){ // i dont even know if this is necessary
   return this.maze.grid.size();
 }
  
}

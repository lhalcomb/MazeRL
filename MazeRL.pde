import java.util.*;
import java.util.PriorityQueue;
import java.util.Set;
import java.util.Stack;

/* 

TODO LIST:
- Construct own maxheap (priority queue) for comparing cell cost and computing heuristic - implemented comparator in Cell and using pq.contains (done)
- Figure out what the hell I am doing with the "closedSet" variable - just needed .contains. closedSet adds a cell to the path already charted during a*  (done)


- refactoring into pathfinder class (done)
- adding new RLAgent class for RL algorithms and defining MDP (mdp defined, needs testing) 

BUGS: 
- why isn't size() working? its b/c it hates the variable w. I don't know why but hardcoding 400 works fine.  (done)
- oops, I need a button to generate the maze lol - done

STRETCH GOALS: 
- implement sarsa, expected sarsa, q-learning
- play with a large maze space
- maybe implement a policy gradient algorithm (DQN, Actor/Critic, PPO) - these don't work here. 


*/ 

int cols, rows;
int w = 20; // cell width/height. 20 if 10x10 400 by 400 canvas
Cell current;
Stack<Cell> stack = new Stack<>();

List<Cell> grid = new ArrayList<>(); // grid of cells

Maze maze;
Cell startCell, endCell;
Pathfinder solver;

MazeMDP md;
RLAgent activeAgent; boolean agentActive = false;
boolean metricsExported = false;

int stepsPerFrame = 1;

PImage spidey;
void setup() {
  size(400, 400);
  cols = floor(width / w);
  rows = floor(height / w);
  frameRate(30);

  for (int y = 0; y < rows; y++) {
    for (int x = 0; x < cols; x++) {
      grid.add(new Cell(x, y, cols, rows, w)); // full grid of cells
    }
  }
  
  maze = new Maze(grid);
  
  startCell = maze.grid.get(0); endCell = maze.grid.get(maze.grid.size() - 1);
  solver = new Pathfinder(maze, startCell, endCell);
  
  spidey = loadImage("spidey.png"); 
  
}

void highlightCurrent(Cell current) {
  int x = current.x * w;
  int y = current.y * w;
  //noStroke();
  //fill(28, 28, 28, 255);
  //rect(x, y, w, w);
  
  float w = (float) width / cols;
  float h = (float) height / rows;
  
  fill(0, 128, 0);
  noStroke();
  ellipse(x * w + w / 2, y * h + h / 2, w * 0.6, h * 0.6);
  imageMode(CENTER);
  image(spidey, x * w + w / 2, y * h + h / 2, w * 0.6, h * 0.6);
}

void draw() {
  background(220);
  for (Cell cell: grid) {
    cell.show();
  }
  
  if (stack.size() > 0) {
    maze.stepDFS(stack);
  } else if (solver.isRunning()) {
    solver.step();
  }
  drawPath(solver.getPath());
  
  // logic for drawing agents and converged path
  if (activeAgent != null && agentActive) {
    if (!activeAgent.hasConverged) {
      for (int i = 0; i < stepsPerFrame; i++) {
        activeAgent.step();
        if (activeAgent.hasConverged) break;
      }
      drawAgent(activeAgent.getCurrentCell()); // draw agent at current cell
    } else {
      drawPath(activeAgent.optimalPath); // draw optimal path once we hit convergence
      if (!metricsExported) {
        exportMetrics(activeAgent, activeAgent.getName() + ".csv");
        metricsExported = true;
      }
    }
    // display status
    fill(0);
    textSize(14);
    text("Episode: " + activeAgent.episode + " | Epsilon: " + nf((float)activeAgent.explorationRate, 1, 2), 10, height - 10);
  }
}

void keyPressed(){
  if (key == 'd'){
    // reset path and solver
    solver.reset();
    
    // keypress logic for generating new maze with dfs
    maze.resetGrid(stack);
    Cell current = startCell;
    current.visited = true;
    stack.push(current); //for dfs stepping
  }
  
  if (key == 'g'){
    // reset path and solvers
    solver.reset();
    activeAgent = null;
    
    maze.resetGrid(stack);
    Cell current = this.grid.get(0);
    current.visited = true;
    stack.push(current); //for dfs stepping
    randomSeed(42);
    
    while(!stack.isEmpty()){
      maze.stepDFS(stack);
    }
    
  }
  
  // pathfinding keypresses
  if (stack.isEmpty()){
    // keypress logic for solving maze with a* (a)
    if ((key == 'a')){ // add  
      // solve with a*
      solver.startAStar();
    }
    
    // keypress logic for solving maze with bfs (b)
    if ((key == 'b')){
      solver.startBFS();
    }
    
    // keypress logic for solving maze with q-learning (q)
    if (key == 'q'){
      agentActive = true;
      activeAgent = new QSolver(maze, startCell, endCell, 0.1, 0.99, 1.0);
      stepsPerFrame = 1;
      activeAgent.step();
      
      if ((key == 't') && activeAgent != null) { // test QTable by turning off training
        activeAgent.isTraining = !activeAgent.isTraining;
        activeAgent.reset();
      }
    }
    // keypress logic for solving maze with sarsa (s)
    if (key == 's'){
      agentActive = true;
      activeAgent = new SarsaSolver(maze, startCell, endCell, 0.1, 0.99, 0.99);
      stepsPerFrame = 1;
      activeAgent.step();
      
      if ((key == 't') && activeAgent != null) { // test QTable by turning off training
        activeAgent.isTraining = !activeAgent.isTraining;
        activeAgent.reset();
      }
    }
    // keypress logic for solving maze with expected-sarsa (e)
    if (key == 'e'){
      agentActive = true;
      activeAgent = new eSarsaSolver(maze, startCell, endCell, 0.1, 0.99, 0.99);
      stepsPerFrame = 1;
      activeAgent.step();
      
      if ((key == 't') && activeAgent != null) { // test QTable by turning off training
        activeAgent.isTraining = !activeAgent.isTraining;
        activeAgent.reset();
      }
    }
  }
}

void drawAgent(Cell agent){ // draw where the agent currently is
  if (agent == null) return;
  float w = (float) width / cols;
  float h = (float) height / rows;
  
  fill(0, 128, 0);
  noStroke();
  ellipse(agent.x * w + w / 2, agent.y * h + h / 2, w * 0.6, h * 0.6);
  imageMode(CENTER);
  image(spidey, agent.x * w + w / 2, agent.y * h + h / 2, w * 0.6, h * 0.6);
}

void drawPath(List<Cell> path) {
  if (path.size() == 0) return;
  noFill();
  stroke(0, 255, 0, 150);
  strokeWeight(5);

  beginShape();
  for (int i = 0; i < path.size(); i++) {
    float x = path.get(i).x * w + w / 2;
    float y = path.get(i).y * w + w / 2;
    vertex(x, y);
  }
  endShape();
  
}

// log current episode, reward, and steps for each algorithm
void exportMetrics(RLAgent agent, String filename) {
  Table table = new Table();
  table.addColumn("episode");
  table.addColumn("reward");
  table.addColumn("steps");

  for (int i = 0; i < agent.episodeRewards.size(); i++) {
    TableRow row = table.addRow();
    row.setInt("episode", i + 1);
    row.setDouble("reward", agent.episodeRewards.get(i));
    row.setInt("steps", agent.episodeSteps.get(i));
  }

  saveTable(table, "data/" + filename);
  println("Saved metrics to data/" + filename);
}

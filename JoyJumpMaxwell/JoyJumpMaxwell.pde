int brickHeight = 12;
int brickWidth = 40;
final int PLAYER_WIDTH = 30;
final int PLAYER_HEIGHT = 45;
final int LEVEL_2_SCORE = 100;

levelGen level1;
Player player;
boolean movingLeft;
boolean movingRight;
boolean jumpRequested;
boolean gameOver = false;
int score = 0;
int currentLevel = 1;
// ADDED 2 NEW GLOBAL VARIABLES
int transitionStart = -1;
final int TRANSITION_FRAMES = 200;   // 1.5 seconds at 60 fps

// Player image
PImage bbbird;

// Level 1 platform image
PImage leafImg;

// Level 2 platform images (loaded from the "Images" folder in the sketch's data/sketch folder)
PImage cloudImg;
PImage airplaneImg;

void setup(){
    size(400, 600);
    // Change these file names if yours are different
    cloudImg = loadImage("Images/cloudClipart.png");
    airplaneImg = loadImage("Images/AirplaneClipart.png.png");
    leafImg = loadImage("Images/Leaf.png");
    bbbird = loadImage("Images/bbbird.png");
   
    resetGame();
}

void resetGame(){
    currentLevel = 1;
    transitionStart = -1; // RESTARTS THE TRANSITION
    level1 = new levelGen(1);   // see note below
    
    Platform startingPlatform = level1.platforms.get(0);
    player = new Player(
        startingPlatform.x + startingPlatform.w / 2 - PLAYER_WIDTH / 2,
        startingPlatform.y - PLAYER_HEIGHT
    );
    score = 0;
    movingLeft = false;
    movingRight = false;
    jumpRequested = false;
    gameOver = false;
    loop();
}

// Load the next level: swap in a cloud/airplane platform set and put the player on its first platform
// CHANGED THIS FOR SMOOTHER TRANSITION
void loadLevel2(){
    currentLevel = 2;
    transitionStart = frameCount;   // used for the fades below
}

void mousePressed(){
    if(gameOver){
        resetGame();
    }
}

void draw(){
  // CHANGED THIS FOR THE BACKGROUND FOR A GRADIENT CHANGED
    float t = 0;   // 0 = level 1 look, 1 = level 2 look
    if(currentLevel == 2){
        t = constrain((frameCount - transitionStart) / (float) TRANSITION_FRAMES, 0, 1);
    }
    color bg = lerpColor(color(240), color(135, 206, 235), t);
    background(bg);
    
    // Fade the tree out instead of removing it instantly
    if(t < 1){
        drawTree(1 - t);
    }

    player.update(level1);

    float scrollLine = height * 0.35;
    if(player.y < scrollLine){
        float scrollAmount = scrollLine - player.y;
        level1.scrollDown(scrollAmount);
        player.y = scrollLine;
    }

    level1.drawLevel();
    player.drawPlayer();

    if(player.y > height){
        gameOver = true;
        fill(0);
        textSize(32);
        textAlign(CENTER, CENTER);
        text("Game Over", width / 2, height / 2);
        noLoop();
    }

    for(Platform platform : level1.platforms){
        if(!platform.scored && player.y + PLAYER_HEIGHT < platform.y){
            score++;
            platform.scored = true;
        }
    }

    // Create a next level when the score hits 100
    // Level 2 the platforms are clouds and airplanes
    // The images I want to use for the cloud and airplane platforms are in an "Images" folder
    // Load the next level
    if(score >= LEVEL_2_SCORE && currentLevel == 1 && !gameOver){
        loadLevel2();
    }

    fill(0);
    textSize(16);
    textAlign(RIGHT, TOP);
    text("Score: " + score, width - 10, 10);
    textAlign(LEFT, TOP);
    text("Level " + currentLevel, 10, 10);
}

// COMPLETELY REPLACED THIS FUNCTION
void drawTree(float alpha){
    float a = 255 * alpha;
    float trunkWidth = 36;
    float trunkLeft = width / 2 - trunkWidth / 2;
    float trunkRight = width / 2 + trunkWidth / 2;

    noStroke();
    fill(110, 70, 40, a);
    rect(trunkLeft, 0, trunkWidth, height);

    stroke(125, 80, 45, a);
    strokeWeight(8);
    for(Platform platform : level1.platforms){
        if(platform.type != Platform.BRICK) continue;   // no branches for clouds/planes
        float platformCenter = platform.x + platform.w / 2;
        float branchStart = platformCenter < width / 2 ? trunkLeft : trunkRight;
        float branchY = platform.y + platform.h / 2;
        float branchEnd = platformCenter < width / 2 ? platform.x : platform.x + platform.w;
        line(branchStart, branchY, branchEnd + 5 , branchY);
        imageMode(CENTER);
        image(leafImg, platformCenter, branchY - 20, 60, 60);
    }
    noStroke();
}

void keyPressed(){
    if(key == 'a' || key == 'A' || keyCode == LEFT){
        movingLeft = true;
    }
    if(key == 'd' || key == 'D' || keyCode == RIGHT){
        movingRight = true;
    }
}

void keyReleased(){
    if(key == 'a' || key == 'A' || keyCode == LEFT){
        movingLeft = false;
    }
    if(key == 'd' || key == 'D' || keyCode == RIGHT){
        movingRight = false;
    }
}

class levelGen{
    int platformCount = 12;
    int levelNumber;
    ArrayList<Platform> platforms = new ArrayList<Platform>();

    levelGen(int levelNumber){
        this.levelNumber = levelNumber;

        float currentY = height - 30;
        Platform first = makePlatform(0, currentY);
        first.x = random(0, width - first.w);
        platforms.add(first);

        for(int i = 1; i < platformCount; i++){
            Platform lowerPlatform = platforms.get(i - 1);
            currentY = lowerPlatform.y - random(45, 70);
            platforms.add(makePlatformNear(lowerPlatform, currentY));
        }
    }

    // Level 1: green bricks. Level 2: randomly a cloud or an airplane.
    // CHANGED TO BE GLOBAL
      Platform makePlatform(float x, float y){
          if(currentLevel == 2){
              int type = random(1) < 0.5 ? Platform.CLOUD : Platform.AIRPLANE;
              return new Platform(x, y, type);
          }
          return new Platform(x, y, Platform.BRICK);
      }

    Platform makePlatformNear(Platform reference, float y){
        Platform p = makePlatform(0, y);
        p.x = random(
            max(0, reference.x - 180),
            min(width - p.w, reference.x + 180)
        );
        return p;
    }

    void drawLevel(){
        for(Platform platform : platforms){
            platform.display();
        }
    }

    void scrollDown(float amount){
        for(Platform platform : platforms){
            platform.y += amount;
        }

        for(int i = platforms.size() - 1; i >= 0; i--){
            if(platforms.get(i).y > height){
                platforms.remove(i);
            }
        }

        while(platforms.size() < platformCount){
            Platform topPlatform = getTopPlatform();
            float newY = topPlatform.y - random(45, 70);
            platforms.add(makePlatformNear(topPlatform, newY));
        }
    }

    Platform getTopPlatform(){
        Platform topPlatform = platforms.get(0);
        for(Platform platform : platforms){
            if(platform.y < topPlatform.y){
                topPlatform = platform;
            }
        }
        return topPlatform;
    }
}

class Platform{
    static final int BRICK = 0;
    static final int CLOUD = 1;
    static final int AIRPLANE = 2;

    float x;
    float y;
    float w;
    float h;
    int type;
    boolean scored = false;

    Platform(float x, float y, int type){
        this.x = x;
        this.y = y;
        this.type = type;

        if(type == CLOUD){
            w = 90;
            h = 40;
        } else if(type == AIRPLANE){
            w = 105;
            h = 40;
        } else {
            w = brickWidth;
            h = brickHeight;
        }
    }

    void display(){
        PImage img = null;
        if(type == CLOUD){
            img = cloudImg;
        } else if(type == AIRPLANE){
            img = airplaneImg;
        }

        if(img != null && img.width > 0){
            image(img, x, y, w, h);
        } else {
            // Fallback shapes if an image is missing
            noStroke();
            if(type == CLOUD){
                fill(255);
            } else if(type == AIRPLANE){
                fill(180, 190, 200);
            } else {
                fill(40, 150, 90);
            }
            //rect(x, y, w, h);
        }
    }
}

class Player{
    float x;
    float y;
    float velocityY = 0;
    float moveSpeed = 4;
    float gravity = 0.45;
    float jumpStrength = 11;
    boolean onPlatform = true;

    Player(float x, float y){
        this.x = x;
        this.y = y;
    }

    void update(levelGen level){
        if(movingLeft){
            x -= moveSpeed;
        }
        if(movingRight){
            x += moveSpeed;
        }
        x = constrain(x, 0, width - PLAYER_WIDTH);

        jumpRequested = true;

        if(jumpRequested && onPlatform){
            velocityY = -jumpStrength;
            onPlatform = false;
        }

        float previousBottom = y + PLAYER_HEIGHT;
        velocityY += gravity;
        y += velocityY;
        onPlatform = false;

        if(velocityY > 0){
            for(Platform platform : level.platforms){
                boolean overlapsPlatform =
                    x + PLAYER_WIDTH > platform.x &&
                    x < platform.x + platform.w;
                boolean crossedPlatformTop =
                    previousBottom <= platform.y &&
                    y + PLAYER_HEIGHT >= platform.y;

                if(overlapsPlatform && crossedPlatformTop){
                    y = platform.y - PLAYER_HEIGHT;
                    velocityY = 0;
                    onPlatform = true;
                    break;
                }
            }
        }
    }

    void drawPlayer(){
        fill(50, 100, 220);
        imageMode(CENTER);
        if(movingLeft == true){ 
            pushMatrix();
            translate(x + PLAYER_WIDTH / 2, y + PLAYER_HEIGHT / 2);
            scale(-1, 1); // Flip horizontally
            image(bbbird, 0, 0, PLAYER_WIDTH, PLAYER_HEIGHT);
            popMatrix();
        } else {
            image(bbbird, x + PLAYER_WIDTH / 2, y + PLAYER_HEIGHT / 2, PLAYER_WIDTH, PLAYER_HEIGHT);
        }
        //rect(x, y, PLAYER_WIDTH, PLAYER_HEIGHT);
    }
}

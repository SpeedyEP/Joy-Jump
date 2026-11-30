int brickHeight = 10;
int brickWidth = 40;
final int PLAYER_WIDTH = 20;
final int PLAYER_HEIGHT = 30;

levelGen level1;
Player player;
boolean movingLeft;
boolean movingRight;
boolean jumpRequested;
boolean gameOver = false;
int score = 0;

void setup(){
    size(400, 600);
    resetGame();
}

void resetGame(){
    level1 = new levelGen();

    Platform startingPlatform = level1.platforms.get(0);
    player = new Player(
        startingPlatform.x + brickWidth / 2 - PLAYER_WIDTH / 2,
        startingPlatform.y - PLAYER_HEIGHT
    );
    score = 0;
    movingLeft = false;
    movingRight = false;
    jumpRequested = false;
    gameOver = false;
    loop();
}

void mousePressed(){
    if(gameOver){
        resetGame();
    }
}

void draw(){
    background(240);

    player.update(level1);

    float scrollLine = height * 0.35;
    if(player.y < scrollLine){
        float scrollAmount = scrollLine - player.y;
        level1.scrollDown(scrollAmount);
        player.y = scrollLine;
    }

    drawTree();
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

    fill(0);
    textSize(16);
    textAlign(RIGHT, TOP);
    text("Score: " + score, width - 10, 10);
}

void drawTree(){
    float trunkWidth = 36;
    float trunkLeft = width / 2 - trunkWidth / 2;
    float trunkRight = width / 2 + trunkWidth / 2;

    noStroke();
    fill(110, 70, 40);
    rect(trunkLeft, 0, trunkWidth, height);

    stroke(125, 80, 45);
    strokeWeight(8);
    for(Platform platform : level1.platforms){
        float platformCenter = platform.x + brickWidth / 2;
        float branchStart = platformCenter < width / 2 ? trunkLeft : trunkRight;
        float branchY = platform.y + brickHeight / 2;
        line(branchStart, branchY, platformCenter, branchY);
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
    ArrayList<Platform> platforms = new ArrayList<Platform>();

    levelGen(){
        float currentY = height - 30;
        float currentX = random(0, width - brickWidth);
        platforms.add(new Platform(currentX, currentY));

        for(int i = 1; i < platformCount; i++){
            Platform lowerPlatform = platforms.get(i - 1);
            currentY = lowerPlatform.y - random(45, 70);
            currentX = random(
                max(0, lowerPlatform.x - 120),
                min(width - brickWidth, lowerPlatform.x + 120)
            );
            platforms.add(new Platform(currentX, currentY));
        }
    }

    void drawLevel(){
        fill(40, 150, 90);
        for(Platform platform : platforms){
            rect(platform.x, platform.y, brickWidth, brickHeight);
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
            float newX = random(
                max(0, topPlatform.x - 120),
                min(width - brickWidth, topPlatform.x + 120)
            );
            platforms.add(new Platform(newX, newY));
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
    float x;
    float y;
    boolean scored = false;

    Platform(float x, float y){
        this.x = x;
        this.y = y;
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

        jumpRequested = true;;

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
                    x < platform.x + brickWidth;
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
        rect(x, y, PLAYER_WIDTH, PLAYER_HEIGHT);
    }
}

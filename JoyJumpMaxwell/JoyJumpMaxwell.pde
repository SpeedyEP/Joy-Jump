// Global Variables
int brickHeight = 10;
int brickWidth = 40;
levelGen level1;

void setup(){
    size(400, 600);
    level1 = new levelGen();
}

void draw(){
    level1.drawLevel();
}

class levelGen{
    int platformCount = 12;
    float[] platformX = new float[platformCount];
    float[] platformY = new float[platformCount];

    levelGen(){
        float currentY = height - 30;
        for(int i = 0; i < platformCount; i++){
            platformX[i] = random(0, width - brickWidth);
            platformY[i] = currentY;
            currentY -= random(45, 70);
        }
    }

    void drawLevel(){
        for(int i = 0; i < platformCount; i++){
            rect(platformX[i], platformY[i], brickWidth, brickHeight);
        }
    }
}
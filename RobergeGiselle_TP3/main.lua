-- variables locales
local screenWidth = 256
local screenHeight = 192
local screenScale = 3
local gridTilesX = 16
local gridTilesY = 12
local gridSize = 16

local font = nil

local kills = nil

local playMode = false

local startScreen = {}
local environement = nil
local levelElements = nil
local button = nil
local UI = nil
local character = nil
local screenFilter = {}

function love.load()
    math.randomseed(os.time())
    love.window.setMode(screenWidth*screenScale, screenHeight*screenScale)
    font = love.graphics.newFont("assets/DOSFont.ttf", 16)
    CreateScreenFilter()
    CreateStartScreen()
end

-- Start la game
function InitGame()
    environement = {}
    levelElements = {}
    button = {}
    UI = {}
    character = {}
    kills = 0

    CreateEnvironement()
    CreateButton()
    CreateUI()
    CreateLevelElements()
    SpawnEnvironement()
    SpawnLevelElements()
    CreateCharacter()
end

-- Crée l'écran du début
function CreateStartScreen()

    startScreen.beginGame = function()
        playMode = true
        InitGame()
    end

    startScreen.draw = function()
        love.graphics.print("Press Space to start", font, 32, screenHeight/2)
    end
end

-- Crée le bouton
function CreateButton()
    button = InitButton()

    button.draw = function()
        love.graphics.draw(button.image, button.posX, button.posY)
    end

    button.OnPress = function()
        button.switch = not button.switch
        character.CheckIfNotInWall()
    end
end

-- valeurs d'initialisation du bouton
function InitButton()
    local button = {}
    button.image = love.graphics.newImage("assets/button.png")
    local spriteWidth = button.image:getWidth()
    local spriteHeight = button.image:getHeight()
    button.posX = screenWidth - spriteWidth
    button.posY = screenHeight - spriteHeight
    button.hitBoxMargin = 6
    button.hitBoxX = button.posX + 6
    button.hitBoxY = button.posY + 6
    button.hitBoxWidth = spriteWidth - (6*2)
    button.hitBoxHeight = spriteHeight - (6*2)
    button.switch = false

    return button
end

-- crée l'environement
function CreateEnvironement()
    environement.floorSpriteList = {}
    environement.door = nil
    environement.blueWallList = {}
    environement.redWallList = {}

    -- la map des murs de la phase bleu
    environement.wallMapBlue = {
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1},
    {1, 1, 1, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1},
    {1, 1, 0, 0, 1, 0, 0, 1, 2, 1, 1, 0, 1, 1, 0, 1},
    {1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1},
    {1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1},
    {1, 0, 1, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1},
    {1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1},
    {1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 1, 0, 0, 1},
    {1, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 1, 0, 0, 1},
    {1, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 1, 0, 1, 1},
    {1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 1, 1},
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}
    };

    -- la map des murs de la phase rouge
    environement.wallMapRed = {
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1},
    {1, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 1, 1, 1},
    {1, 0, 0, 1, 1, 0, 1, 1, 2, 1, 1, 0, 0, 0, 1, 1},
    {1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1, 0, 0, 1},
    {1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1},
    {1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1},
    {1, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1},
    {1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1},
    {1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1},
    {1, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 1, 0, 1},
    {1, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1},
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}
    };

    -- les quads du sol
    environement.floorImage = love.graphics.newImage("assets/floor.png")
    local floorCols = 2
    local floorRows = 1
    local floorSpriteWidth = environement.floorImage:getWidth()
    local floorSpriteHeight = environement.floorImage:getHeight()
    local floorTileWidth = floorSpriteWidth/floorCols
    local floorTileHeight = floorSpriteHeight/floorRows

    environement.floorQuads = {}
    for y = 0, floorRows - 1, 1 do
        for x = 0, floorCols - 1, 1 do
            local spriteX = x * floorTileWidth
            local spriteY = y * floorTileHeight
            local quad = love.graphics.newQuad(spriteX, spriteY, floorTileWidth, floorTileHeight, floorSpriteWidth, floorSpriteHeight)
            table.insert(environement.floorQuads, quad)
        end
    end

    --les quads des murs
    environement.wallImage = love.graphics.newImage("assets/walls.png")
    local wallCols = 6
    local wallRows = 4
    local wallSpriteWidth = environement.wallImage:getWidth()
    local wallSpriteHeight = environement.wallImage:getHeight()
    local wallTileWidth = wallSpriteWidth/wallCols
    local wallTileHeight = wallSpriteHeight/wallRows

    environement.wallQuads = {}
    for y = 0, wallRows - 1, 1 do
        for x = 0, wallCols - 1, 1 do
            local spriteX = x * wallTileWidth
            local spriteY = y * wallTileHeight
            local quad = love.graphics.newQuad(spriteX, spriteY, wallTileWidth, wallTileHeight, wallSpriteWidth, wallSpriteHeight)
            table.insert(environement.wallQuads, quad)
        end
    end

    -- crée le sol
    environement.CreateFloor = function(indexX, indexY, posX, posY)
        local floor = environement.InitFloor(indexX, indexY, posX, posY)

        floor.draw = function()
            love.graphics.draw(environement.floorImage, floor.quad, floor.posX, floor.posY)
        end

        table.insert(environement.floorSpriteList, floor)
    end

    -- crée les murs
    environement.CreateWall = function(indexX, indexY, posX, posY, isRed)
        local wall = environement.InitWall(indexX, indexY, posX, posY, isRed)


        wall.draw = function()
            love.graphics.draw(environement.wallImage, wall.quad, wall.posX, wall.posY)
        end

        if(isRed == true) then
            table.insert(environement.redWallList, wall)
        else
            table.insert(environement.blueWallList, wall)
        end


    end

    -- crée la porte
    environement.CreateDoor = function(indexX, indexY, posX, posY)
        local door = environement.InitDoor(indexX, indexY, posX, posY)

        door.draw = function()
            love.graphics.setColor(1, 1, 0, 1)
            love.graphics.draw(environement.wallImage, door.quad, door.posX, door.posY)
            SetWorldColor()
        end

        environement.door = door
    end

    -- valeurs d'initialisation du sol
    environement.InitFloor = function(indexX, indexY, posX, posY)
        local floor = {}
        local spriteIndex = 1
        if(environement.CheckIfSafeTile(indexX, indexY)) then
            spriteIndex = 2
        end
        floor.posX = posX
        floor.posY = posY
        floor.quad = environement.floorQuads[spriteIndex]
        return floor
    end

    -- valeurs d'initialisation des murs
    environement.InitWall = function(indexX, indexY, posX, posY, isRed)
        local wall = {}
        local spriteIndex = environement.CheckWhichWallToPlace(indexX, indexY, isRed)
        wall.posX = posX
        wall.posY = posY
        wall.spriteSize = 16
        wall.quad = environement.wallQuads[spriteIndex]
        return wall
    end

    -- valeurs d'initialisation de la porte
    environement.InitDoor = function(indexX, indexY, posX, posY)
        local door = {}
        door.posX = posX
        door.posY = posY
        door.spriteSize = 16
        door.quad = environement.wallQuads[21]
        return door
    end

    -- vérifie la collision avec les murs et la porte (la valeur isRed est bool et true si on doit checker la collision avec les murs rouge)
    environement.CheckForCollision = function(posX, posY, width, height, isRed)
        if(environement.door ~= nil) then
            if(CollisionCheck(posX, posY, width, height, environement.door.posX, environement.door.posY, environement.door.spriteSize, environement.door.spriteSize)) then
                if(character.keysInHand > 0) then
                    character.keysInHand = character.keysInHand - 1
                    environement.RemoveDoor()
                end
                return false
            end
        end
        if(isRed == true) then
            for i, wall in ipairs(environement.redWallList) do
                if(CollisionCheck(posX, posY, width, height, wall.posX, wall.posY, wall.spriteSize, wall.spriteSize)) then
                    return false
                end
            end
        else
            for i, wall in ipairs(environement.blueWallList) do
                if(CollisionCheck(posX, posY, width, height, wall.posX, wall.posY, wall.spriteSize, wall.spriteSize)) then
                    return false
                end
            end
        end
        return true
    end

    -- enlève la porte et le mur invisible lié
    environement.RemoveDoor = function(door)
        for i, wall in ipairs(environement.redWallList) do
            if(wall.posX == environement.door.posX and wall.posY == environement.door.posY) then
                table.remove(environement.redWallList, i)
                break
            end
        end
        for i, wall in ipairs(environement.blueWallList) do
            if(wall.posX == environement.door.posX and wall.posY == environement.door.posY) then
                table.remove(environement.blueWallList, i)
            end
        end
        environement.door = nil
    end

    -- Ceci est un système qui retourne les quads approprié des murs selon l'endroit et les autres murs adjacent
    environement.CheckWhichWallToPlace = function(indexX, indexY, isRed)
        -- retourne l'index du quad pour les murs des côté
        if(indexX == 1) then
            if(indexY == 1) then
                return 6
            elseif(indexY == gridTilesY) then
                return 5
            end
            return 1
        end
        if(indexX == gridTilesX) then
            if(indexY == 1) then
                return 7
            elseif(indexY == gridTilesY) then
                return 8
            end
            return 2
        end
        if(indexY == 1) then
            return 4
        end
        if(indexY == gridTilesY) then
            return 3
        end
        local listToCheck = nil
        if(isRed == true) then
            listToCheck = environement.wallMapRed
        else
            listToCheck = environement.wallMapBlue
        end
                

        -- cette partie check les mur adjecent à l'index et retourne le quad du mur approprié
        local x0y1 = listToCheck[indexY+1][indexX] ~= nil and listToCheck[indexY+1][indexX] == 1
        local xMin1y0 = listToCheck[indexY][indexX-1] ~= nil and listToCheck[indexY][indexX-1] == 1
        local x1y0 = listToCheck[indexY][indexX+1] ~= nil and listToCheck[indexY][indexX+1] == 1
        local x0yMin1 = listToCheck[indexY-1][indexX] ~= nil and listToCheck[indexY-1][indexX] == 1

        if(x0y1 == true and x0yMin1 == true and x1y0 == true and xMin1y0 == true) then
            return 18
        elseif(x0y1 == false and x0yMin1 == false and x1y0 == false and xMin1y0 == false) then
            return 17
        elseif(x0y1 == true and x0yMin1 == false and x1y0 == false and xMin1y0 == false) then
            return 16
        elseif(x0y1 == false and x0yMin1 == true and x1y0 == false and xMin1y0 == false) then
            return 14
        elseif(x0y1 == false and x0yMin1 == false and x1y0 == true and xMin1y0 == false) then
            return 15
        elseif(x0y1 == false and x0yMin1 == false and x1y0 == false and xMin1y0 == true) then
            return 13
        elseif(x0y1 == true and x0yMin1 == false and x1y0 == false and xMin1y0 == true) then
            return 9
        elseif(x0y1 == false and x0yMin1 == true and x1y0 == false and xMin1y0 == true) then
            return 10
        elseif(x0y1 == false and x0yMin1 == true and x1y0 == true and xMin1y0 == false) then
            return 11
        elseif(x0y1 == true and x0yMin1 == false and x1y0 == true and xMin1y0 == false) then
            return 12
        elseif(x0y1 == true and x0yMin1 == true and x1y0 == false and xMin1y0 == true) then
            return 1
        elseif(x0y1 == true and x0yMin1 == true and x1y0 == true and xMin1y0 == false) then
            return 2
        elseif(x0y1 == true and x0yMin1 == false and x1y0 == true and xMin1y0 == true) then
            return 3
        elseif(x0y1 == false and x0yMin1 == true and x1y0 == true and xMin1y0 == true) then
            return 4
        elseif(x0y1 == true and x0yMin1 == true and x1y0 == false and xMin1y0 == false) then
            return 19
        elseif(x0y1 == false and x0yMin1 == false and x1y0 == true and xMin1y0 == true) then
            return 20
        end

        --fallback
        return 1
    end

    -- retourne vrai s'il n'y a pas de mur sur l'index
    environement.CheckIfSafeTile = function(indexX, indexY)
        return environement.wallMapRed[indexY][indexX] ~= 1 and environement.wallMapBlue[indexY][indexX] ~= 1
    end

    -- draw le sol
    environement.drawFloors = function()
        for i, floor in ipairs(environement.floorSpriteList) do
            floor.draw()
        end
    end

    -- draw les murs
    environement.drawWalls = function()
        if(button.switch == true) then
            for i, wall in ipairs(environement.redWallList) do
                wall.draw()
            end
        else
            for i, wall in ipairs(environement.blueWallList) do
                wall.draw()
            end
        end
        if(environement.door ~= nil) then
            environement.door.draw()
        end
    end
end

-- spawn l'environement en utilisant les maps
function SpawnEnvironement()
    for y = 1, gridTilesY, 1 do
        for x = 1, gridTilesX, 1 do
            if(environement.wallMapRed[y][x] == 1) then
                environement.CreateWall(x, y, ((x-1)*gridSize), ((y-1)*gridSize), true)
            end
            if(environement.wallMapBlue[y][x] == 1) then
                environement.CreateWall(x, y, ((x-1)*gridSize), ((y-1)*gridSize), false)
            end
            if(environement.wallMapBlue[y][x] == 2 and environement.wallMapRed[y][x] == 2) then
                environement.CreateDoor(x, y, ((x-1)*gridSize), ((y-1)*gridSize))
                environement.CreateWall(x, y, ((x-1)*gridSize), ((y-1)*gridSize), true)
                environement.CreateWall(x, y, ((x-1)*gridSize), ((y-1)*gridSize), false)
            end
            environement.CreateFloor(x, y, ((x-1)*gridSize), ((y-1)*gridSize))
        end
    end
end

-- crée les élément du niveau (enemi, clé, arme à ramasser)
function CreateLevelElements()
    levelElements.enemyList = {}
    levelElements.keyList = {}
    levelElements.gunPickupList = {}

    -- les valeurs qui gère le spawn des enemis
    levelElements.baseEnemySpawnDelay = 2
    levelElements.addedEnemySpawnDelay = 14
    levelElements.elapsedSinceLastEnemySpawn = 0
    levelElements.timeScalePerKill = 1

    -- la map que les éléments du niveau spawn
    levelElements.itemMap = {
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
    };

    -- crée les enemis
    levelElements.CreateEnemy = function(posX, posY)
        local enemy = levelElements.InitEnemy(posX, posY)

        enemy.update = function(dt)
            if(enemy.isDead == false) then
                enemy.animate(dt)
                enemy.decideDirection()
                enemy.move(dt)
                enemy.CheckForBulletCollision()
            else
                enemy.despawnElapsed = enemy.despawnElapsed + dt
            end
        end

        -- gère l'animation de l'enemi
        enemy.animate = function(dt)
            enemy.animElapsed = enemy.animElapsed + dt
            if(enemy.animElapsed > enemy.animSpeed) then
                enemy.animStep = enemy.animStep + 1
                enemy.animElapsed = 0
                if(enemy.animStep == 1 or enemy.animStep == 3) then
                    enemy.animStep = 1
                    enemy.frameIndex = 1
                else
                    enemy.frameIndex = 2
                end
            end
        end

        -- gère la direction que l'enemi se dirige (pour s'attaquer au joueur)
        enemy.decideDirection = function()
            local distanceX = math.floor((character.posX-(character.tileWidth/2))/gridSize) - math.floor((enemy.posX-(enemy.tileWidth/2))/gridSize)
            local distanceY = math.floor((character.posY-(character.tileHeight/2))/gridSize) - math.floor((enemy.posY-(enemy.tileHeight/2))/gridSize)
            if(math.abs(distanceX) >=  math.abs(distanceY)) then
                if(distanceX > 0) then
                    enemy.dirX = 1
                    enemy.dirY = 0
                else
                    enemy.dirX = -1
                    enemy.dirY = 0
                end
            else
                if(distanceY > 0) then
                    enemy.dirX = 0
                    enemy.dirY = 1
                else
                    enemy.dirX = 0
                    enemy.dirY = -1
                end
            end
        end

        -- fait bouger l'enemi
        enemy.move = function(dt)
            enemy.posX = enemy.posX + (enemy.dirX*enemy.moveSpeed*dt)
            enemy.posY = enemy.posY + (enemy.dirY*enemy.moveSpeed*dt)
        end

        -- vérifie s'il se fait toucher par une balle
        enemy.CheckForBulletCollision = function()
            if(character.CheckBulletCollision(enemy.posX + enemy.hitBoxMargin, enemy.posY + enemy.hitBoxMargin, enemy.hitBoxWidth, enemy.hitBoxHeight)) then
                enemy.isDead = true
                enemy.frameIndex = 3
                kills = kills + 1
            end
        end

        enemy.draw = function()
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(enemy.image, enemy.quads[enemy.frameIndex], enemy.posX, enemy.posY)
            SetWorldColor()
        end

        table.insert(levelElements.enemyList, enemy)
    end

    -- valeurs d'initialisation des enemis
    levelElements.InitEnemy = function(posX, posY)
        local enemy = {}
        enemy.image = love.graphics.newImage("assets/laCreatura.png")
        enemy.image:setFilter("nearest", "nearest")
        enemy.posX = posX
        enemy.posY = posY
        enemy.moveSpeed = 10
        enemy.isDead = false
        enemy.dirX = 0
        enemy.dirY = 0
        
        local cols = 3
        local rows = 1
        local spriteWidth = enemy.image:getWidth()
        local spriteHeight = enemy.image:getHeight()
        enemy.tileWidth = spriteWidth/cols
        enemy.tileHeight = spriteHeight/rows
        
        enemy.quads = {}
        for y = 0, rows - 1, 1 do
            for x = 0, cols - 1, 1 do
                local spriteX = x * enemy.tileWidth
                local spriteY = y * enemy.tileHeight
                local quad = love.graphics.newQuad(spriteX, spriteY, enemy.tileWidth, enemy.tileHeight, spriteWidth, spriteHeight)
                table.insert(enemy.quads, quad)
            end
        end
        
        enemy.animElapsed = 0
        enemy.animSpeed = 0.1
        enemy.animStep = 1
        enemy.frameIndex = 1

        enemy.hitBoxMargin = 4
        enemy.hitBoxWidth = enemy.tileWidth - (enemy.hitBoxMargin*2)
        enemy.hitBoxHeight = enemy.tileHeight - (enemy.hitBoxMargin*2)

        enemy.despawnDelay = 10
        enemy.despawnElapsed = 0

        return enemy
    end

    -- va spawner un enemi si assez de temps passe
    levelElements.manageEnemySpawns = function(dt)
        levelElements.elapsedSinceLastEnemySpawn = levelElements.elapsedSinceLastEnemySpawn + dt
        local addedDelay = levelElements.addedEnemySpawnDelay - (kills * levelElements.timeScalePerKill)
        if(addedDelay <= 0) then
            if(levelElements.elapsedSinceLastEnemySpawn > levelElements.baseEnemySpawnDelay) then
                levelElements.elapsedSinceLastEnemySpawn = 0
                levelElements.SpawnEnemy()
            end
        else
            if(levelElements.elapsedSinceLastEnemySpawn > levelElements.baseEnemySpawnDelay + addedDelay) then
                levelElements.elapsedSinceLastEnemySpawn = 0
                levelElements.SpawnEnemy()
            end
        end
    end

    -- trouve l'endroit où faire apparaitre l'enemi
    levelElements.SpawnEnemy = function()
        local location = math.random(1, 4)
        local posX = nil
        local posY = nil
        if(location == 1) then
            levelElements.CreateEnemy(0 - gridSize, math.random(0, screenHeight))
        elseif(location == 2) then
            levelElements.CreateEnemy(screenWidth + gridSize, math.random(0, screenHeight))
        elseif(location == 3) then
            levelElements.CreateEnemy(math.random(0, screenHeight), 0 - gridSize)
        elseif(location == 4) then
            levelElements.CreateEnemy(math.random(0, screenHeight), screenHeight + gridSize)
        end
    end

    -- crée la clé
    levelElements.CreateKey = function(posX, posY)
        local key = levelElements.InitKey(posX, posY)

        key.update = function(dt)
            if(key.taken == true) then
                key.animElapsed = key.animElapsed + dt
                if(key.animElapsed > key.animSpeed) then
                    key.animElapsed = 0
                    if(key.spriteIndex ~= key.animFrames) then
                        key.spriteIndex = key.spriteIndex + 1
                    end
                end
            else
                key.CheckIfPlayerGotKey()
            end
        end

        key.draw = function()
           love.graphics.draw(key.image, key.quads[key.spriteIndex], key.posX, key.posY) 
        end

        key.CheckIfPlayerGotKey = function()
            local keyHBX = key.posX + key.hitBoxMargin
            local keyHBY = key.posY + key.hitBoxMargin
            local charHBX = character.posX + character.hitBoxMarginX
            local charHBY =  character.posY + character.hitBoxMarginY + character.hitBoxHeightOffset
            if(CollisionCheck(keyHBX, keyHBY, key.hitBoxWidth, key.hitBoxHeight, charHBX, charHBY, character.hitBoxWidth, character.hitBoxHeight)) then
                key.taken = true
                character.keysInHand = character.keysInHand + 1
            end
        end

        table.insert(levelElements.keyList, key)
    end

    -- valeurs d'initialisation de la clé
    levelElements.InitKey = function(posX, posY)
        local key = {}
        key.image = love.graphics.newImage("assets/key.png")
        key.spriteIndex = 1
        key.posX = posX
        key.posY = posY
        key.taken = false
        
        local cols = 5
        local rows = 1
        local spriteWidth = key.image:getWidth()
        local spriteHeight = key.image:getHeight()
        local tileWidth = spriteWidth/cols
        local tileHeight = spriteHeight/rows
        
        key.quads = {}
        for y = 0, rows - 1, 1 do
            for x = 0, cols - 1, 1 do
                local spriteX = x * tileWidth
                local spriteY = y * tileHeight
                local quad = love.graphics.newQuad(spriteX, spriteY, tileWidth, tileHeight, spriteWidth, spriteHeight)
                table.insert(key.quads, quad)
            end
        end

        key.animFrames = cols
        key.animSpeed = 0.1
        key.animElapsed = 0

        key.hitBoxMargin = 3
        key.hitBoxWidth = tileWidth - (key.hitBoxMargin*2)
        key.hitBoxHeight = tileHeight - (key.hitBoxMargin*2)

        return key
    end

    -- crée l'arme à ramasser
    levelElements.CreateGunPickup = function(posX, posY)
        local gunPickup = levelElements.InitGunPickup(posX, posY)

        gunPickup.update = function(dt)
            if(gunPickup.taken == true) then
                gunPickup.animElapsed = gunPickup.animElapsed + dt
                if(gunPickup.animElapsed > gunPickup.animSpeed) then
                    gunPickup.animElapsed = 0
                    if(gunPickup.spriteIndex ~= gunPickup.animFrames) then
                        gunPickup.spriteIndex = gunPickup.spriteIndex + 1
                    end
                end
            else
                gunPickup.CheckIfPlayerGotGun()
            end
        end

        gunPickup.draw = function()
           love.graphics.draw(gunPickup.image, gunPickup.quads[gunPickup.spriteIndex], gunPickup.posX, gunPickup.posY) 
        end

        gunPickup.CheckIfPlayerGotGun = function()
            local gunHBX = gunPickup.posX + gunPickup.hitBoxMargin
            local gunHBY = gunPickup.posY + gunPickup.hitBoxMargin
            local charHBX = character.posX + character.hitBoxMarginX
            local charHBY = character.posY + character.hitBoxMarginY + character.hitBoxHeightOffset
            if(CollisionCheck(gunHBX, gunHBY, gunPickup.hitBoxWidth, gunPickup.hitBoxHeight, charHBX, charHBY, character.hitBoxWidth, character.hitBoxHeight)) then
                gunPickup.taken = true
                character.getGun()
            end
        end

        table.insert(levelElements.gunPickupList, gunPickup)

    end

    -- valeurs d'initialisation de l'arme
    levelElements.InitGunPickup = function(posX, posY)
        local gunPickup = {}
        gunPickup.image = love.graphics.newImage("assets/gun.png")
        gunPickup.spriteIndex = 1
        gunPickup.posX = posX
        gunPickup.posY = posY
        gunPickup.taken = false
        
        local cols = 5
        local rows = 1
        local spriteWidth = gunPickup.image:getWidth()
        local spriteHeight = gunPickup.image:getHeight()
        local tileWidth = spriteWidth/cols
        local tileHeight = spriteHeight/rows
        
        gunPickup.quads = {}
        for y = 0, rows - 1, 1 do
            for x = 0, cols - 1, 1 do
                local spriteX = x * tileWidth
                local spriteY = y * tileHeight
                local quad = love.graphics.newQuad(spriteX, spriteY, tileWidth, tileHeight, spriteWidth, spriteHeight)
                table.insert(gunPickup.quads, quad)
            end
        end

        gunPickup.animFrames = cols
        gunPickup.animSpeed = 0.1
        gunPickup.animElapsed = 0

        gunPickup.hitBoxMargin = 3
        gunPickup.hitBoxWidth = tileWidth - (gunPickup.hitBoxMargin*2)
        gunPickup.hitBoxHeight = tileHeight - (gunPickup.hitBoxMargin*2)

        return gunPickup
    end

    -- retourne vrai si le joueur est touché par l'enemi
    levelElements.CheckForEnemyCollision = function(posX, posY, width, height)
        for i, enemy in ipairs(levelElements.enemyList) do
            if(CollisionCheck(posX, posY, width, height, enemy.posX + enemy.hitBoxMargin, enemy.posY + enemy.hitBoxMargin, enemy.hitBoxWidth, enemy.hitBoxHeight) and enemy.isDead == false) then
                return true
            end
        end
        return false
    end

    levelElements.update = function(dt)
        levelElements.updateEnemies(dt)
        levelElements.updateKeys(dt)
        levelElements.updateGunPickup(dt)
        levelElements.manageEnemySpawns(dt)
    end

    levelElements.updateEnemies = function(dt)
        for i, enemy in ipairs(levelElements.enemyList) do
            enemy.update(dt)
            if(enemy.despawnElapsed > enemy.despawnDelay) then
                table.remove(levelElements.enemyList, i)
            end
        end
    end

    levelElements.updateGunPickup = function(dt)
        for i, gunPickup in ipairs(levelElements.gunPickupList) do
            if(gunPickup.spriteIndex == gunPickup.animFrames) then
                table.remove(levelElements.gunPickupList, i)
            else
                gunPickup.update(dt)
            end
        end
    end

    levelElements.updateKeys = function(dt)
        for i, key in ipairs(levelElements.keyList) do
            if(key.spriteIndex == key.animFrames) then
                table.remove(levelElements.keyList, i)
            else
                key.update(dt)
            end
        end
    end

    levelElements.draw = function()
        love.graphics.setColor(1, 1, 1, 1)
        levelElements.drawKey()
        levelElements.drawGunPickup()
        levelElements.drawEnemies()
        SetWorldColor()
    end

    levelElements.drawKey = function()
        for i, key in ipairs(levelElements.keyList) do
            key.draw()
        end
    end

    levelElements.drawGunPickup = function()
        for i, gunPickup in ipairs(levelElements.gunPickupList) do
            gunPickup.draw()
        end
    end

    levelElements.drawEnemies = function()
        for i, enemy in ipairs(levelElements.enemyList) do
            enemy.draw()
        end
    end
end

-- spawn les éléments du niveau
function SpawnLevelElements()
    for y = 1, gridTilesY, 1 do
        for x = 1, gridTilesX, 1 do
            if(levelElements.itemMap[y][x] == 1) then
                levelElements.CreateKey(((x-1)*gridSize), ((y-1)*gridSize))
            elseif(levelElements.itemMap[y][x] == 2) then
                levelElements.CreateGunPickup(((x-1)*gridSize), ((y-1)*gridSize))
            end
        end
    end
    levelElements.CreateEnemy(224, 48)
end

-- crée le UI
function CreateUI()
    UI.bulletDisplayList = {}
    UI.reloadIcon = nil

    -- montre les stats et l'écran de fin si le joueur meurt
    UI.DisplayStats = function()
        if(character.isAlive == false) then
            love.graphics.print("You Died!", font, 64, 64)
            love.graphics.print("Creatures killed : " .. kills, font, 32, 80)
            love.graphics.print("Press Space to restart", font, 32, 96)
        else
            love.graphics.print("Creatures killed : " .. kills, font, 0, 0)
        end
    end

    -- crée les icones de balles
    UI.CreateBulletIcon = function()
        local bulletIcon = {}
        bulletIcon.image = love.graphics.newImage("assets/bulletIcon.png")
        bulletIcon.image:setFilter("nearest", "nearest")
        bulletIcon.spriteWidth = bulletIcon.image:getWidth()
        bulletIcon.spriteHeight = bulletIcon.image:getHeight()
        bulletIcon.posX = bulletIcon.spriteWidth * character.bulletInGun
        bulletIcon.posY = screenHeight - bulletIcon.spriteHeight

        bulletIcon.draw = function()
            love.graphics.draw(bulletIcon.image, bulletIcon.posX, bulletIcon.posY)
        end

        table.insert(UI.bulletDisplayList, bulletIcon)
    end

    -- crée l'icone de recharge
    UI.CreateReloadIcon = function()
        local reloadIcon = UI.InitReloadIcon()
        
        reloadIcon.changeFrame = function(elapsed, delay)
            reloadIcon.frameIndex = math.floor(((elapsed/delay)*reloadIcon.frameAmount)+1)
        end

        reloadIcon.draw = function()
            love.graphics.draw(reloadIcon.image, reloadIcon.quads[reloadIcon.frameIndex], reloadIcon.posX, reloadIcon.posY)
        end

        UI.reloadIcon = reloadIcon
    end

    -- valeurs d'initialisation de l'icone de recharge
    UI.InitReloadIcon = function()
        local reloadIcon = {}
        reloadIcon.image = love.graphics.newImage("assets/loadingIcon.png")
        reloadIcon.image:setFilter("nearest", "nearest")

        reloadIcon.frameIndex = 1

        local cols = 8
        local rows = 1
        local spriteWidth = reloadIcon.image:getWidth()
        local spriteHeight = reloadIcon.image:getHeight()
        local tileWidth = spriteWidth/cols
        local tileHeight = spriteHeight/rows
        
        reloadIcon.quads = {}
        for y = 0, rows - 1, 1 do
            for x = 0, cols - 1, 1 do
                local spriteX = x * tileWidth
                local spriteY = y * tileHeight
                local quad = love.graphics.newQuad(spriteX, spriteY, tileWidth, tileHeight, spriteWidth, spriteHeight)
                table.insert(reloadIcon.quads, quad)
            end
        end
        reloadIcon.frameAmount = #reloadIcon.quads
        reloadIcon.posX = 0
        reloadIcon.posY = screenHeight - (spriteHeight*2)

        return reloadIcon
    end

    -- delete l'icone de balle si le joueur tire
    UI.RemoveBulletIcon = function()
        table.remove(UI.bulletDisplayList, #UI.bulletDisplayList)
    end

    -- change la frame de l'icone de recharge selon le progrès de la recharge
    UI.changeReloadFrame = function(elapsed, delay)
        if(UI.reloadIcon == nil) then
            UI.CreateReloadIcon()
        end
        UI.reloadIcon.changeFrame(elapsed, delay)
        if(elapsed == 0) then
            UI.reloadIcon = nil
        end
    end

    UI.draw = function()
        love.graphics.setColor(1, 1, 1, 1)
        UI.DisplayStats()
        for i, bulletIcon in ipairs(UI.bulletDisplayList) do
            bulletIcon.draw()
        end
        if(UI.reloadIcon ~= nil) then
            UI.reloadIcon.draw()
        end
        SetWorldColor()
    end
end

-- crée le joueur
function CreateCharacter()
    character = InitCharacter()
    character.bulletList = {}

    -- crée la balle lorsque tiré
    character.CreateBullet = function()
        local bullet = character.InitBullet()


        bullet.update = function(dt)
            bullet.move(dt)
        end

        bullet.move = function(dt)
            bullet.posX = bullet.posX + (bullet.speed*bullet.dirX*dt)
            bullet.posY = bullet.posY + (bullet.speed*bullet.dirY*dt)
        end

        bullet.draw = function()
            love.graphics.draw(bullet.image, bullet.posX, bullet.posY)
        end

        table.insert(character.bulletList, bullet)
    end

    -- valeurs d'initialisation de la balle
    character.InitBullet = function()
        local bullet = {}
        bullet.image = love.graphics.newImage("assets/bullet.png")
        bullet.image:setFilter("nearest", "nearest")
        bullet.posX = character.posX + (character.tileWidth/2)
        bullet.posY = character.posY + (character.tileHeight/2)
        bullet.dirX = character.dirX
        bullet.dirY = character.dirY
        bullet.speed = 80

        bullet.spriteWidth = bullet.image:getWidth()
        bullet.spriteHeight = bullet.image:getHeight()
        return bullet
    end

    character.update = function(dt)
        character.updateBullets(dt)
        character.reload(dt)
        --check si le joueur est touché par l'enemi
        if(levelElements.CheckForEnemyCollision(character.posX + character.hitBoxMarginX, character.posY + character.hitBoxMarginY + character.hitBoxHeightOffset, character.hitBoxWidth, character.hitBoxHeight)) then
            character.activateDeath()
        end
        if(character.isShooting == true) then
            character.shootElapsed = character.shootElapsed + dt
            if(character.shootElapsed > character.shootDelay) then
                character.isShooting = false
                character.shootElapsed = 0
            end
        end
    end

    -- recharge une balle à chaque fois que le délai est passé
    character.reload = function(dt)
        if(character.hasWeapon == true and character.bulletInGun ~= character.maxBullets) then
            character.reloadElapsed = character.reloadElapsed + dt
            if(character.reloadElapsed > character.reloadTime) then
                character.reloadElapsed = 0
                UI.CreateBulletIcon()
                character.bulletInGun = character.bulletInGun + 1
            end
            UI.changeReloadFrame(character.reloadElapsed, character.reloadTime)
        end
    end

    character.updateBullets = function(dt)
        for i, bullet in ipairs(character.bulletList) do
            bullet.update(dt)
            if(environement.CheckForCollision(bullet.posX, bullet.posY, bullet.spriteWidth, bullet.spriteHeight, button.switch) == false) then
                table.remove(character.bulletList, i)
            end
        end
    end

    -- active l'arme lorsque ramassé
    character.getGun = function()
        character.hasWeapon = true
        for i = 1, character.maxBullets, 1 do
            UI.CreateBulletIcon()
            character.bulletInGun = character.bulletInGun + 1
        end
    end

    -- tire une balle
    character.shoot = function()
        if(character.hasWeapon == true and character.isShooting == false and character.bulletInGun ~= 0) then
            character.CreateBullet()
            UI.RemoveBulletIcon()
            character.bulletInGun = character.bulletInGun - 1
            character.isShooting = true
            character.shootElapsed = 0
            character.frameIndex = 4
        end
    end

    character.move = function(dt)
        local newPosX = character.posX + (character.dirX*character.moveSpeed*dt)
        local newPosY = character.posY + (character.dirY*character.moveSpeed*dt)
        -- collision check
        if(environement.CheckForCollision(newPosX + character.hitBoxMarginX, newPosY + character.hitBoxMarginY + character.hitBoxHeightOffset, character.hitBoxWidth, character.hitBoxHeight, button.switch)) then
            character.posX = newPosX
            character.posY = newPosY
        end

        character.animateRun(dt)
    end

    -- gère l'animation du joueur
    character.animateRun = function(dt)
        character.animElapsed = character.animElapsed + dt
        if(character.animElapsed >= character.animSpeed) then
            character.animElapsed = 0
            character.animStep = character.animStep + 1
            if(character.animStep == 5) then
                character.animStep = 1
            end
            if(character.animStep == 1) then
                character.frameIndex = 2
            elseif(character.animStep == 3) then
                character.frameIndex = 3
            elseif(character.animStep == 2 or character.animStep == 4) then
                character.frameIndex = 1
            end
        end
    end

    -- check lorsque le bouton est appuyé, si le joueur n'est pas pris dans le mur
    character.CheckIfNotInWall = function()
        if(environement.CheckForCollision(character.posX + character.hitBoxMarginX, character.posY + character.hitBoxMarginY + character.hitBoxHeightOffset, character.hitBoxWidth, character.hitBoxHeight, button.switch) == false) then
            character.activateDeath()
        end
    end

    -- active la mort du joueur
    character.activateDeath = function()
        character.isAlive = false
        character.frameIndex = 1
        character.animRow = 4
    end

    -- check la collision entre les balles et autres
    character.CheckBulletCollision = function(posX, posY, width, height)
        for i, bullet in ipairs(character.bulletList) do
            if(CollisionCheck(posX, posY, width, height, bullet.posX, bullet.posY, bullet.spriteWidth, bullet.spriteHeight) == true) then
                table.remove(character.bulletList, i)
                return true
            end
        end
        return false
    end

    character.draw = function()
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(character.image, character.quads[character.frameIndex+(character.animRow*4)], character.posX, character.posY)
        character.drawBullets()
        SetWorldColor()
    end

    character.drawBullets = function()
        for i, bullet in ipairs(character.bulletList) do
            bullet.draw()
        end
    end
end

-- valeurs d'initialisation du joueur
function InitCharacter()
    local character = {}
    character.image = love.graphics.newImage("assets/player.png")
    character.image:setFilter("nearest", "nearest")
    character.posX = 16
    character.posY = 144
    character.moveSpeed = 30
    character.isAlive = true
    character.dirX = 0
    character.dirY = 0
    character.keysInHand = 0
    character.hasWeapon = false
    
    character.isShooting = false
    character.shootElapsed = 0
    character.shootDelay = 0.5

    character.bulletInGun = 0
    character.maxBullets = 6
    character.reloadTime = 3
    character.reloadElapsed = 0

    local cols = 4
    local rows = 5
    local spriteWidth = character.image:getWidth()
    local spriteHeight = character.image:getHeight()
    character.tileWidth = spriteWidth/cols
    character.tileHeight = spriteHeight/rows
    
    character.quads = {}
    for y = 0, rows - 1, 1 do
        for x = 0, cols - 1, 1 do
            local spriteX = x * character.tileWidth
            local spriteY = y * character.tileHeight
            local quad = love.graphics.newQuad(spriteX, spriteY, character.tileWidth, character.tileHeight, spriteWidth, spriteHeight)
            table.insert(character.quads, quad)
        end
    end

    character.animElapsed = 0
    character.animSpeed = 0.2
    character.animStep = 1
    character.frameIndex = 1
    character.animRow = 0 -- chaque rangé est une direction, et chaque colonne est une frame d'animation, donc cette variable est multiplié par le nb de colonne et ajouté à frame index pour avoir la frame à jouer

    character.hitBoxMarginX = 5
    character.hitBoxMarginY = 3
    character.hitBoxHeightOffset = 2
    character.hitBoxWidth = character.tileWidth - (character.hitBoxMarginX*2)
    character.hitBoxHeight = character.tileHeight - (character.hitBoxMarginY*2)
    
    return character
end

-- au lieu de faire un sprite tilable, j'ai fais une fonction qui crée un effet CRT et qui scale avec la taille de l'écran et qui est désactivé lorsque le screen scale est à 1
function CreateScreenFilter()
    screenFilter.tileList = {}

    --Petites lignes verticales
    for x = 0, screenWidth*screenScale, screenScale do
        local filterTile = {}
        filterTile.posX = x
        filterTile.posY = 0

        filterTile.draw = function()
            love.graphics.setColor(0, 0, 0, 0.15)
            love.graphics.rectangle("fill", filterTile.posX, filterTile.posY, 1, screenHeight*screenScale)
            love.graphics.setColor(1, 1, 1, 1)

        end

        table.insert(screenFilter.tileList, filterTile)

    end

    --Petites lignes horizontales
    for y = 0, screenHeight*screenScale, screenScale do
        local filterTile = {}
        filterTile.posX = 0
        filterTile.posY = y

        filterTile.draw = function()
            love.graphics.setColor(0, 0, 0, 0.15)
            love.graphics.rectangle("fill", filterTile.posX, filterTile.posY, screenWidth*screenScale, 1)
            love.graphics.setColor(1, 1, 1, 1)
        end

        table.insert(screenFilter.tileList, filterTile)

    end
    --Grosses lignes horizontales
    for y = 0, screenHeight*screenScale, screenScale*2 do
        local filterTile = {}
        filterTile.posX = 0
        filterTile.posY = y

        filterTile.draw = function()
            love.graphics.setColor(0, 0, 0, 0.2)
            love.graphics.rectangle("fill", filterTile.posX, filterTile.posY, screenWidth*screenScale, screenScale)
            love.graphics.setColor(1, 1, 1, 1)
        end

        table.insert(screenFilter.tileList, filterTile)
    end

    screenFilter.draw = function()
        for i, filterTile in ipairs(screenFilter.tileList) do
            filterTile.draw()
        end
    end
end

function love.update(dt)
    if(playMode == true) then
        MoveInputs(dt)
        character.update(dt)
        levelElements.update(dt)
    end
end

function MoveInputs(dt)
    if(character.isAlive == true and character.isShooting == false) then
        if(love.keyboard.isDown('w')) then
            character.dirX = 0
            character.dirY = -1
            character.animRow = 2
            character.move(dt)
        elseif(love.keyboard.isDown('s')) then
            character.dirX = 0
            character.dirY = 1
            character.animRow = 0
            character.move(dt)
        elseif(love.keyboard.isDown('a')) then
            character.dirX = -1
            character.dirY = 0
            character.animRow = 3
            character.move(dt)
        elseif(love.keyboard.isDown('d')) then
            character.dirX = 1
            character.dirY = 0
            character.animRow = 1
            character.move(dt)
        else
            character.frameIndex = 1
        end
    end
end

function love.keypressed(key, scancode, isrepeat)
    if (key == "space") then
        if(playMode == true and character.isAlive == true) then
            character.shoot()
        else
            startScreen.beginGame()
        end
    end
end

function love.mousepressed(x, y, buttonPress, istouch, presses)
    if(playMode == true and buttonPress == 1 and PointCollisionCheck(x, y, button.hitBoxX*screenScale, button.hitBoxY*screenScale, button.hitBoxWidth*screenScale, button.hitBoxHeight*screenScale)) then
        button.OnPress()
    end
end

function love.draw()
    DrawCanvas()
    if(screenScale ~= 1) then
        screenFilter.draw()
    end
end

-- draw tout les éléments du jeu pour donner un effet pixel perfect (le screenFilter est drawé à part)
function DrawCanvas()
    local canvas = love.graphics.newCanvas(screenWidth, screenHeight)
    canvas:setFilter("nearest", "nearest")
    love.graphics.setCanvas(canvas)
        if(playMode == true) then
            SetWorldColor()
            environement.drawFloors()
            levelElements.draw()
            environement.drawWalls()
            character.draw()
            button.draw()
            UI.draw()
        else
            startScreen.draw()
        end
    love.graphics.setCanvas()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(canvas, 0, 0, 0, screenScale, screenScale)
end

-- reset la couleur du monde
function SetWorldColor()
    if(button.switch == true) then
        love.graphics.setColor(1, 0.4, 0.4, 1)
    else
        love.graphics.setColor(0.4, 0.4, 1, 1)
    end
end

-- utilisé pour les collisions entre rects
function CollisionCheck(rect1PosX, rect1PosY, rect1SizeX, rect1SizeY, rect2PosX, rect2PosY, rect2SizeX, rect2SizeY)
    inX = rect1PosX < rect2PosX + rect2SizeX and rect1PosX + rect1SizeX > rect2PosX
    inY = rect1PosY < rect2PosY + rect2SizeY and rect1PosY + rect1SizeY > rect2PosY
    return inX and inY
end

--utilisé pour les collision entre curseur et bouton
function PointCollisionCheck(pointPosX, pointPosY, rect2PosX, rect2PosY, rect2SizeX, rect2SizeY)
    inX = pointPosX < rect2PosX + rect2SizeX and pointPosX > rect2PosX
    inY = pointPosY < rect2PosY + rect2SizeY and pointPosY > rect2PosY
    return inX and inY
end

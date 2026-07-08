local HolyLandBattle = class("HolyLandBattle", cc.Node)
local BALL_WIDTH = 64
local headcount = 0
local actAction = true
local AniAngle = (180 / math.pi)
local offset = {cc.p(0,-45),cc.p(0,100),cc.p(-100,0),cc.p(100,0)}

-- 集结小车移动总时间
local carriageMoveTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k6")) * 60

-- 集结小球追车时间
local pendingMarchTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k7"))

-- 部队行军所需要的时间
local armyMarchTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k3"))

-- 迁城所需要的时间
local moveCityTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_cross_user","k1"))

-- 连胜多少次后才开始冒火(虚弱)
local maxCtWin = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_fight","k5"))

local attackCityCurvePoint={0, 0.084242, 0.24406, 0.36525, 0.45802, 0.55323, 0.64087, 0.70536, 0.74979, 0.78319, 0.81982, 0.87072, 0.92875, 0.98013, 1,
0.97934, 0.92486, 0.85863, 0.78481, 0.70347, 0.61363, 0.51602, 0.41912, 0.32633, 0.21293, 0.072379, 0, 0}

-- 攻城动画时长
local attackCityAnimTime = 0.43
-- 两次攻城动画之间的间隔
local twoAttackSpan = 0.07
--攻城的次数
local attackCityTimes = 2

-- 小球碰撞动画时长
local attackEnemyAnimTime = 0.54
-- 死亡动画时长
local deadAnimTime = 0.3

local maxBallCount = 400    -- onMarchInfo和onBuildingDetail中创建球的上限
local ballTolerance = 50    -- 允许超过上限的数量
local opForBatch = 30       -- 每个分帧时间中的操作数量

local fightPushExceedThreshold = 500    -- 战斗推送过期阈值

local campColor = {
	cc.c3b(0x5b, 0x9d, 0xff),	-- 绿色
	cc.c3b(0xf7, 0x5f, 0x41),	-- 红色
	cc.c3b(0xcd, 0xe5, 0xeb)	-- 白色
}

local BallNode = class("BallNode", cc.Node)

-- 马车
local CarriageNode = class("CarriageNode", cc.Node)
function CarriageNode:create(startNodeId, targetNodeId, curTime)
    local node = CarriageNode.new(startNodeId, targetNodeId, curTime)
    if node:initNode(data) then
        return node
    end
end

function CarriageNode:ctor(startNodeId, targetNodeId, curTime)
    self.startNodeId = startNodeId
    self.targetNodeId = targetNodeId
    local model = HolyLandController:getInstance():getConfigModel()
    local startNodeConfig = model:getCityConfigByIndex(startNodeId)
    local targetNodeConfig = model:getCityConfigByIndex(targetNodeId)
    self.startNodePosInPoint = HolyLandController.getInstance():tilePosToViewPos(startNodeConfig.coord)
    self.targetNodePosInPoint = HolyLandController.getInstance():tilePosToViewPos(targetNodeConfig.coord)

    self.time = curTime or 0
    self.direction = -1

    local function onNodeEvent( event )
        if event == "enter" then
           
        elseif event == "exit" then
            if self.marchLine then
                self.marchLine:removeFromParent()
                self.marchLine = nil
            end
	    end
	end

	self:registerScriptHandler(onNodeEvent)
end

function CarriageNode:initNode(data)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/carriage.json"
    local _spineAtlas = _rootPath .. "sk_carriage_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local ani = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if ani then
            ani:setAnchorPoint(ccp(0.5, 0.5))
            ani:setPosition(cc.p(0, 0))
            self:addChild(ani)
            self.m_ani = ani
        end
    end     
    
    local touchLayer = cc.LayerColor:create(cc.c4b(0, 0, 0,0), 100, 200)
    touchLayer:setContentSize(cc.size(100, 150))
    touchLayer:setAnchorPoint(cc.p(0.5,0.5))
    touchLayer:setPosition(cc.p(0,50))
    touchLayer:ignoreAnchorPointForPosition(false)
    self:addChild(touchLayer)
    self.m_touchLayer = touchLayer
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
             
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)

    local node = CCNode:create()
    node:setPosition(cc.p(0,180))
    self:addChild(node)

    local black  = CCLoadSprite:createSprite("zhujiemian_xinxidi.png")
    --black:setPreferredSize(cc.size(355,56))
    black:setAnchorPoint(cc.p(0.5,0.5))
    
    black:setScaleX(0.4)
    node:addChild(black)

    local powerSp =  CCLoadSprite:createSprite("shengyu_icon_zhanli.png")
    powerSp:setAnchorPoint(cc.p(0.5,0.5))
    powerSp:setPosition(cc.p(-37,9))
    powerSp:setScale(0.35)
    node:addChild(powerSp)

    local powerLab = CCLabelIF:call("create1", "0")
    powerLab:call("setFontSize", 18)
    powerLab:call("setColor",cc.c3b(251,235,187))
    powerLab:setPosition(cc.p(5,9))
    node:addChild(powerLab)
    self.m_powerLab = powerLab
   
    self:updateView()
    local progressBG =  CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiaodi.png")
    progressBG:setAnchorPoint(cc.p(0.5,0.5))
    progressBG:setPosition(cc.p(-1,-15))
    progressBG:setScaleX(0.38)
    node:addChild(progressBG)   

    self.m_progress = CCLoadSprite:createSprite("Common666_1tili.png")
    self.m_progress:setAnchorPoint(cc.p(0,0.5))
    self.m_progress:setPosition(cc.p(-62,-15))
    self.m_progress:setScaleX(0.38)
    node:addChild(self.m_progress)

    self.m_timeLab = CCLabel:create()
    self.m_timeLab:setSystemFontSize(20)
    self.m_timeLab:setColor(cc.c3b(255,255,255))
    self.m_timeLab:setPosition(cc.p(0,-15))
    node:addChild(self.m_timeLab)

    return true
end

function CarriageNode:updateView()
    local declareWars = HolyLandController:getInstance().m_declareWars
    local key = tostring(self.startNodeId).."_"..self.targetNodeId
    if declareWars[key] then
        self.m_powerLab:call("setString",CC_ITOA_K(tonumber(declareWars[key].totalPower)))
    end
end

function CarriageNode:onTouchBegan(x, y)
    if HolyLandMapView:call("instance"):isSmallCityNode() then
        return false
    end
    return touchInside(self.m_touchLayer, x, y)
end

function CarriageNode:onTouchEnded(x, y)
    if touchInside(self.m_touchLayer, x, y) then
        if self.troopInfoView then
            self.troopInfoView:removeFromParent()
			self.troopInfoView = nil
        else
            local data = {
                nodeId = self.startNodeId,
                targetNode = self.targetNodeId,
                type = 1,
            }
            self.troopInfoView = Drequire("game.holyland.ui.HolyTroopInfoView"):create(data, function()
                self.troopInfoView = nil
            end)
         
            self:addChild(self.troopInfoView)
            self.troopInfoView:setPosition(cc.p(0,-20))
        end
    end
end

function CarriageNode:getStartNodeId()
    return self.startNodeId
end

function CarriageNode:getTargetNodeId()
    return self.targetNodeId
end

function CarriageNode:updateDirection(direction)
    if self.direction ~= direction then
        self.direction = direction
        local dirs = {1, 3, 4, 2}
        local own = HolyLandController.getInstance():getConfigModel():isOwnNode(self.startNodeId)
        local color = own and "Blue" or "Red"
        self.m_ani:setAnimation(0, string.format("%s_walk_%d", color, dirs[direction]), true)
    end
end

function CarriageNode:setStartTimeEndTime(startTime, endTime)
    self.startTime = startTime
    if math.abs(startTime - endTime) < 0.01 then
        self.endTime = self.startTime + 0.01
        self.deltaTime = 0.01
    else
        self.endTime = endTime
        self.deltaTime = endTime - startTime
    end
end

function CarriageNode:addTime(deltaTime)
    self.time = self.time + deltaTime
    self:showTime()
    return self.time
end

function CarriageNode:showTime()
    local remainingTime = (1-self:getRealTimeLerp()) * self.deltaTime
    self.m_timeLab:setString(format_time(remainingTime))
    self.m_progress:setScaleX(self:getTimeLerp() * 6.1)
end

function CarriageNode:getTimeLerp()
    return self.time / self.deltaTime
end

function CarriageNode:getRealTimeLerp()
    local elapsedTime = HolyLandController.getInstance():getServerTime() - self.startTime
    if elapsedTime < 0 then
        elapsedTime = 0
    end
    return elapsedTime / self.deltaTime
end

function CarriageNode:updteMarchingLine()
    if self.marchingLine then

    end
end

function CarriageNode:actionFinished()
    if self.actionFinishCallback then
        self.actionFinishCallback(self)
        self.actionFinishCallback = nil
    end
end

function CarriageNode:setActionFinishCallback(callback)
    self.actionFinishCallback = callback
end

-- 小球的状态，一下状态都需要通过lerp控制
BallNode.BallState = {
    NONE = 1,                   -- 无状态
    CIRCLE_AROUND = 2,          -- 绕着targetId旋转
    MOVE_ALONG_ROAD = 3,        -- 沿着路线移动
    MOVE_BETWEEN_TWO_POINT = 4, -- 在两点之间移动
    SPREAD = 5,                 -- 移动到要攻打的城市后，从要攻打的城市中心散开
    ATTACK_ENEMY = 6,           -- 打敌人，也就是两个小球碰撞
    ATTACK_CITY = 7,            -- 打城
    DEAD = 8,                   -- 死亡
    WAIT_FOR_FIGHT = 9,         -- 在战斗点位等待下一次战斗推送
}

BallNode.BallCount = 0

-- 创建用于领主移动的小球
function BallNode:createLordMovingBall(lordUid, headIcon, startNodeId, targetNodeId, curTime, movePath)
    local node = BallNode.new(curTime)
    node:setStartTargetNodeId(startNodeId, targetNodeId)
    node:initLordMovingBall(lordUid, headIcon, movePath)
    return node
end

-- 创建用于战斗用的小球，战斗用的小球因为有表演特效，因此需要actionSpineLayer
function BallNode:createBattleBall(uuid, actionSpineLayer, curTime, exp)
    local node = BallNode.new(curTime)
    local _, glIndex = node:initBattleBall(uuid, actionSpineLayer, exp)
    return node, glIndex
end

function BallNode:createBattleBallTest(uuid, actionSpineLayer, curTime, exp)
    local node = BallNode.new(curTime)
    local _, glIndex = node:initBattleBallTest(uuid, actionSpineLayer, exp)
    return node, glIndex
end

function BallNode:ctor(curTime)
    self.time = curTime or 0
    self.targetLerp = 1

    self.reverseMove = false

    self.movingParamsStack = {}
end

function BallNode:setStartTargetNodeId(startNodeId, targetNodeId)
    self.startNodeId = startNodeId
    self.targetNodeId = targetNodeId
    local model = HolyLandController:getInstance():getConfigModel()
    local startNodeConfig = model:getCityConfigByIndex(startNodeId)
    local targetNodeConfig = model:getCityConfigByIndex(targetNodeId)
    self.startNodePosInPoint = HolyLandController.getInstance():tilePosToViewPos(startNodeConfig.coord)
    self.targetNodePosInPoint = HolyLandController.getInstance():tilePosToViewPos(targetNodeConfig.coord)
end

function BallNode:getLordUid()
    return self.lordUid
end

-- 初始化领主移动小球
function BallNode:initLordMovingBall(lordUid, headIcon, movePath)
    self.expPower = 1
    self.lordUid = lordUid
    self.ballState = BallNode.BallState.MOVE_ALONG_ROAD

    local lordType = HolyLandController.getInstance():getLordTypeByUid(lordUid)
    local bg = CCLoadSprite:createSprite("qiancheng_di"..lordType..".png")

    local head = CCLoadSprite:createSprite("qiancheng_icon_mache.png")
    head:setScale(1)

    local circle = CCLoadSprite:createSprite("qiancheng_di_quan.png")

    local rotateAction = cc.RotateBy:create(5, 360)  -- 2秒内旋转360度
    local repeatAction = cc.RepeatForever:create(rotateAction)
    circle:runAction(repeatAction)

    self:addChild(bg)
    self:addChild(head)
    self:addChild(circle)

    local path = nil
    if string.isNilOrEmpty(movePath) then
        path = HolyLandController.getInstance():getConfigModel():findNodeBetween(self.startNodeId, self.targetNodeId)
    else
        local nodes = string.split(movePath, ";")
        for k,v in pairs(nodes) do
            nodes[k] = tonumber(v)
        end
        path = nodes
    end
    
    if path then
        local pathPoints, weights = HolyLandController.getInstance():getConfigModel():calcPathForNodeList(path)
        self.pathPoints = pathPoints
        self.weights = weights
    end
end

function BallNode:getDynamicPathData()
    return self.pathPoints, self.weights
end

function BallNode:getArmyUuid()
    return self.armyUuid
end

_G.generalPicName = {}
_G.name1 = {}
_G.name2 = {}

-- 初始化战斗小球
function BallNode:initBattleBall(uuid, actionSpineLayer, exp)
    BallNode.BallCount = BallNode.BallCount + 1
    self.expPower = exp or (math.random(850, 1150) / 1000)

    self.armyUuid = uuid
    self.ballState = BallNode.BallState.NONE
    self.timeScale = (math.random(30, 250) / 1000) * (math.random(0,1) - 0.5) * 2

    local lordData = HolyLandController:getInstance():getLordData()
    local queueInfo = HolyLandController.getInstance():getMarchInfo(uuid)
    local selfQueueInfo = HolyLandController.getInstance():getSelfQueueDataByUuid(uuid)

    local marchType = 1
    if selfQueueInfo then
        -- 是自己的编队
        marchType = 3
    elseif lordData.user.camp == queueInfo.camp then
        -- 不是自己的编队，但是是同阵营
        marchType = 2
    else
        -- 敌方
        marchType = 1
    end

    self.m_fightAni = self:createControlSpine()
    self:addChild(self.m_fightAni)

    local node = cc.Node:create()
    local ctrlNode = cc.Node:create()
    self.ballScale = HolyLandController.getInstance():getScaleByPower(queueInfo.armyPower)
    ctrlNode:setScale(self.ballScale)
    node:addChild(ctrlNode)

    local pic = nil
    if queueInfo.isNPC then
        pic = queueInfo.generalId..".png"
    else
        local heroInfo = HeroManager.getHeroInfoById(queueInfo.generalId)
        pic = heroInfo.pic..".png"
    end

    -- BallNode.generalPicName[pic] = 1
    
    local head = CCLoadSprite:createSprite(pic)
    _G.generalPicName[pic] = head:getSpriteFrame():getTexture():getPath()
    head:setScale(0.9)

    local glState, prefix = BallNode.getGLProgramState(head:getSpriteFrame():getTexture():getPath())
    head:setProgramState(glState)

    local bg = CCLoadSprite:createSprite(string.format("%s_touxiangdi%d.png", glState.prefix, marchType))
    bg:setProgramState(glState)

    self.hpProgress = CCLoadSprite:createSprite(string.format("%s_xueliang%d.png", glState.prefix, marchType))
    self.hpProgress:setProgramState(glState)
    _G.name1[glState.prefix] = 1

    ctrlNode:addChild(bg)
    ctrlNode:addChild(head)
    ctrlNode:addChild(self.hpProgress)

    self.m_standbyAni, self.m_violentAni = self:createActionSpine(marchType == 1 and "hong" or "lan")
    ctrlNode:addChild(self.m_violentAni)
    self.m_standbyAni:setScale(self.ballScale)

    local actionSpineNode = cc.Node:create()
    actionSpineNode:addChild(self.m_standbyAni)
    actionSpineLayer:addChild(actionSpineNode)
    self.actionSpineNode = actionSpineNode

    self:addChild(node)
    self.ctrlNode = ctrlNode

    self.m_fightAni:call("addNodeToBone", "Lan01_3",actionSpineNode,3,true)
    self.m_fightAni:call("addNodeToBone", "Lan01_3",node,3,true)

    self:setPercentage(queueInfo.curHp * 100 / queueInfo.maxHp)

    self.glIndex = glState.glIndex

    return true, glState.glIndex
end

function BallNode:initBattleBallTest(uuid, actionSpineLayer, exp)
    BallNode.BallCount = BallNode.BallCount + 1
    self.expPower = exp or (math.random(800, 1200) / 1000)

    self.armyUuid = uuid
    self.ballState = BallNode.BallState.NONE
    self.timeScale = (math.random(30, 250) / 1000) * (math.random(0,1) - 0.5) * 2

    local lordData = HolyLandController:getInstance():getLordData()
    local queueInfo = HolyLandController.getInstance():getMarchInfo(uuid)
    local selfQueueInfo = HolyLandController.getInstance():getSelfQueueDataByUuid(uuid)

    local marchType = 1

    self.m_fightAni = self:createControlSpine()
    self:addChild(self.m_fightAni)

    local node = cc.Node:create()
    local ctrlNode = cc.Node:create()
    -- self.ballScale = HolyLandController.getInstance():getScaleByPower(queueInfo.armyPower)
    self.ballScale = 0.8
    ctrlNode:setScale(self.ballScale)
    node:addChild(ctrlNode)

    local pic = "hero_head_8.png"
    -- if queueInfo.isNPC then
    --     pic = queueInfo.generalId..".png"
    -- else
    --     local heroInfo = HeroManager.getHeroInfoById(queueInfo.generalId)
    --     pic = heroInfo.pic..".png"
    -- end
    
    local head = CCLoadSprite:createSprite(pic)
    head:setScale(0.9)

    local glState, prefix = BallNode.getGLProgramState(head:getSpriteFrame():getTexture():getPath())
    head:setProgramState(glState)

    local bg = CCLoadSprite:createSprite(string.format("%s_touxiangdi%d.png", glState.prefix, marchType))
    bg:setProgramState(glState)

    self.hpProgress = CCLoadSprite:createSprite(string.format("%s_xueliang%d.png", glState.prefix, marchType))
    self.hpProgress:setProgramState(glState)
    _G.name1[glState.prefix] = 1

    ctrlNode:addChild(bg)
    ctrlNode:addChild(head)
    ctrlNode:addChild(self.hpProgress)

    self.m_standbyAni, self.m_violentAni = self:createActionSpine(marchType == 1 and "hong" or "lan")
    self.m_standbyAni:setScale(self.ballScale)

    local actionSpineNode = cc.Node:create()
    actionSpineNode:addChild(self.m_standbyAni)
    actionSpineNode:addChild(self.m_violentAni)
    actionSpineLayer:addChild(actionSpineNode)
    self.actionSpineNode = actionSpineNode

    self:addChild(node)
    self.ctrlNode = ctrlNode

    self.m_fightAni:call("addNodeToBone", "Lan01_3",actionSpineNode,3,true)
    self.m_fightAni:call("addNodeToBone", "Lan01_3",node,3,true)

    self:setPercentage(100)

    self.glIndex = glState.glIndex

    return true, glState.glIndex
end

function BallNode:getBallScale()
    return self.ballScale
end

function BallNode:getSpreadDistance()
    if BallNode.BallCount > 150 then
        return 320
    elseif BallNode.BallCount > 100 then
        return 220
    elseif BallNode.BallCount > 50 then
        return 120
    else
        return 70
    end
end

function BallNode:getSpreadAmplitude()
    if BallNode.BallCount > 150 then
        return 300
    elseif BallNode.BallCount > 100 then
        return 260
    elseif BallNode.BallCount > 50 then
        return 230
    else
        return 200
    end
end

function BallNode:initParamsForSpread(amplitude)
    self.time = 0
    self:setStartTimeEndTime(0, math.random(30,50)/10)
    local x,y,a = getRandomDirection()
    self.deltaDistance = math.random(300, 300+self:getSpreadDistance())
    self.amplitude = amplitude or self:getSpreadAmplitude()
    self.xBasis = ccp(x, y)
    self.yBasis = rotatePoint(self.xBasis, math.pi / 2)
    self.spreadParamInited = true
end

function BallNode:initParamsForCircleAround(useNewPos)
    self.time = 0
    if useNewPos then
        local x,y,a = getRandomDirection()
        local randomDistance = math.random(300, 300+self:getSpreadDistance())
        local delta = cc.pMul(ccp(x,y), randomDistance)
        self:setPosition(cc.pAdd(self.targetNodePosInPoint, delta))
    end
    local x, y = self:getPosition()
    self.bias = cc.pGetDistance(ccp(x,y), self.targetNodePosInPoint)

    local v = cc.pSub(ccp(x, y), self.targetNodePosInPoint)
    self.initAngle = math.atan2(v.y, v.x)
    self.amplitude = math.random(-500, 500) / 100
    self.circleAroundParamInited = true
end

function BallNode:initParamsForAttackCity(actionTimes)
    self.time = 0
    self.actionTimes = actionTimes
    self:setStartTimeEndTime(0, attackCityAnimTime * actionTimes)
    self.lastLerp = 1

    local x, y = self:getPosition()
    local p1 = ccp(x, y)
    local p2 = lerpForPoint(p1, self.targetNodePosInPoint, math.random(20,50)/100)
    self:setTwoPoint(p1, p2)
    self.attackCityParamInited = true
end

function BallNode:initParamsForAttackEnemy(actionTimes, attackPos, attackEnemyType)
    self.time = 0
    self.actionTimes = actionTimes
    self:setStartTimeEndTime(0, attackEnemyAnimTime * actionTimes)
    self.lastLerp = 1
    self:setTwoPoint(attackPos, attackPos)
    self.attackEnemyType = attackEnemyType + 1
    self.attackEnemyParamInited = true
end

function BallNode:initParamsForDead()
    self.time = 0
    self.actionTimes = 1
    self:setStartTimeEndTime(0, deadAnimTime)
    self.lastLerp = 1
    self.deadParamInited = true
end

function BallNode:initParamsForMoveBetweenTwoPoints(totalTime)
    self.time = 0
    self:setStartTimeEndTime(0, totalTime)
end

function BallNode:initParamsForWaitForFight(centerPos)
    self.time = 0
    self:setStartTimeEndTime(0, 5)
    self.targetLerp = 1
    self.amplitude = math.random(1000, 2000) / 100
    self.bias = 0
    self.timeScale = math.random(5, 10)/10
    self.timeScale = self.timeScale * math.random(0, 1) * 2 - 1
    self:setTwoPoint(centerPos, centerPos)
end

function BallNode:saveMovingParams()
    local savedData = {time=self.time, timeScale=self.timeScale, startTime=self.startTime, endTime=self.endTime, deltaDistance=self.deltaDistance, 
                        amplitude=self.amplitude, xBasis=self.xBasis, yBasis=self.yBasis, bias=self.bias, 
                        initAngle=self.initAngle, lastLerp=self.lastLerp, p1=self.p1, p2=self.p2}
    table.insert(self.movingParamsStack, savedData)
end

function BallNode:restoreMovingParams()
    if #self.movingParamsStack > 0 then
        local restoredData = table.remove(self.movingParamsStack)
        self.time = restoredData.time
        self.timeScale = restoredData.timeScale
        self.startTime = restoredData.startTime
        self.endTime = restoredData.endTime
        self.deltaDistance = restoredData.deltaDistance
        self.amplitude = restoredData.amplitude
        self.xBasis = restoredData.xBasis
        self.yBasis = restoredData.yBasis
        self.bias = restoredData.bias
        self.initAngle = restoredData.initAngle
        self.lastLerp = restoredData.lastLerp
        self.p1 = restoredData.p1
        self.p2 = restoredData.p2
    else
        print("restoreMovingParams: no params to restore")
    end
end

function BallNode:setBallState(state)
    if state == BallNode.BallState.NONE then
        print("to none")
    end
    self.ballState = state
end

function BallNode:getBallState()
    return self.ballState
end

function BallNode:setReverseMove(reversed)
    self.reverseMove = reversed
end

function BallNode:setTime(time)
    self.time = time
end

function BallNode:addTime(deltaTime)
    self.time = self.time + deltaTime
    return self.time
end

function BallNode:getTimeScale()
    return self.timeScale
end

function BallNode:setTimeScale(time)
    self.timeScale = time
end

function BallNode:getTime()
    return self.time
end

function BallNode:setTargetLerp(targetLerp)
    self.targetLerp = targetLerp
end

function BallNode:getTargetLerp()
    return self.targetLerp
end

function BallNode:getScaledTime()
    return self.time * self.timeScale
end

function BallNode:setActionFinishCallback(callback)
    self.actionFinishCallback = callback
end

-- attackEnemyFinishCallback用来处理小球在碰撞过程中就收到小球回城的推送的情况
function BallNode:setAttackEnemyFinishCallback(callback)
    self.attackEnemyFinishCallback = callback
end

function BallNode:attackEnemyFinished()
    if self.attackEnemyFinishCallback then
        self.ballState = BallNode.BallState.NONE
        local cb = self.attackEnemyFinishCallback
        self.attackEnemyFinishCallback = nil
        -- cb需要在下一帧调用
        local handle
        handle = scheduleScriptFunc(nil, function()
            print("unscheduleCB")
            unscheduleScriptFunc(handle)
            cb(self)
        end, 0)
        return true
    end
    return false
end

function BallNode:setPlayAnimCallback(callback)
    self.playAnimCallback = callback
end

function BallNode:setTwoPoint(p1, p2)
    self.p1 = p1
    self.p2 = p2
    self.deltaDistance = cc.pGetDistance(p1, p2)
end

function BallNode.getGLProgramState(texName)
    if not BallNode.glProgram then
        BallNode.glStates = {}
        BallNode.glIndex = 0
        local vs = "lua_static/shaders/common.vert"
        local fs = "lua_static/shaders/circle_progress_a.frag"
        if isIOS() then
            fs = "lua_static/shaders/circle_progress_i.frag"
        end
        local commonVS = cc.FileUtils:getInstance():getStringFromFile(vs)
        local tilemapFS = cc.FileUtils:getInstance():getStringFromFile(fs)
        local glProgram = ccb.Device:getInstance():newProgram(commonVS, tilemapFS)
        glProgram:retain()
        BallNode.glProgram = glProgram
    end

    if not BallNode.glStates[texName] then
        local glState = ccb.ProgramState:new(BallNode.glProgram)
        glState:setForceBatching(true)
        glState:retain()
        glState.glIndex = BallNode.glIndex

        local prefix = "shengyu"
        if string.find(texName, "newHero_head") then
            prefix = "shengyu2"
        elseif string.find(texName, "newHero") then
            prefix = "shengyu3"
        else
            print("grg")
        end
        glState.prefix = prefix

        BallNode.glStates[texName] = glState
        BallNode.glIndex = BallNode.glIndex + 1
    end

    return BallNode.glStates[texName]
end

function BallNode.releaseGLProgramState()
    if BallNode.glProgram then
        for k,v in pairs(BallNode.glStates) do
            v:release()
        end
        BallNode.glProgram:release()
        BallNode.glProgram = nil
        BallNode.glStates = nil
    end
end

-- 获取起始点在cocos2dx坐标系下的坐标
function BallNode:getStartNodePosInPoint()
    return self.startNodePosInPoint
end

-- 获取起始点在cocos2dx坐标系下的坐标
function BallNode:getTargetNodePosInPoint()
    return self.targetNodePosInPoint
end

-- 获取起始点在地图上的坐标0-500
function BallNode:getStartNodeId()
    return self.startNodeId
end

-- 获取目标点在地图上的坐标0-500
function BallNode:getTargetNodeId()
    return self.targetNodeId
end

function BallNode:setAttackCityAngle(angle)
    self:setRotation(angle)
    self.ctrlNode:setRotation(-angle)
    self.actionSpineNode:setRotation(angle)
    self.m_violentAni:setRotation(-angle)
end

function BallNode:setScale(scale)
    self:setScale(scale)
    if self.m_standbyAni then
        self.m_standbyAni:setScale(scale)
    end
end

function BallNode:setPercentage(percent)
    self.hpProgress:setColor(cc.c3b(255 * percent/100.0, 0, 0))
end

-- 播放打城市动画 
function BallNode:playAttackCityAnim()
    self.m_fightAni:setAnimation(0, "CB_gj_2", false)
    local delta = cc.pSub(self.p1, self.p2)
    local angle = math.atan2(delta.y, delta.x) * 180 / math.pi
    angle = 90 - angle
    self:setAttackCityAngle(angle)
end

-- 播放碰撞动画
function BallNode:playAttackEnemyAnim(violent)
    self.m_fightAni:setAnimation(0, "TX_gj_"..self.attackEnemyType, false)
    if violent then
        self:playViolentAnim()
    end
end

function BallNode:playViolentAnim()
    self.m_violentAni:setVisible(true)
    self.m_violentAni:setAnimation(0, "animation", true)
end

function BallNode:stopPlayViolentAnim()
    self.m_violentAni:clearTrack(0)
    self.m_violentAni:setVisible(false)
end

function BallNode:playDeadAnim()
    self.m_standbyAni:setVisible(true)
    self.m_standbyAni:setAnimation(0, "sw_hong", false)
end

function BallNode:actionFinished()
    if self.actionFinishCallback then
        self.actionFinishCallback = self.actionFinishCallback(self)
    end
end

function BallNode:needPlayAnim(round)
    if self.playAnimCallback then
        self.playAnimCallback(self, round)
    end
end

-- 创建控制用spine，这里是Fight动画
function BallNode:createControlSpine()
    -- m_fightAni是只取骨骼数据的动画
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/ballFight.json"
    local _spineAtlas = _rootPath .. "sk_ballFight.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animation = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animation then
            -- animation:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            return animation
        end
    end
end

-- 创建表演用spine，这里是standByAni用于表演死亡动画和violentAni用于表演狂暴动画
function BallNode:createActionSpine(skin)
    local standByAni = nil
    local violentAni = nil

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/ballStandby.json"
    local _spineAtlas = _rootPath .. "sk_ballStandby.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        standByAni = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if standByAni then
            standByAni:setSkin(skin)
            standByAni:setVisible(false)
        end
    end

    _spineJson = _rootPath .. "skinparticle/ballFire.json"
    _spineAtlas = _rootPath .. "sk_ballFire.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        violentAni = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if violentAni then
            violentAni:setSkin(skin)
            violentAni:setVisible(false)
        end
    end
    return standByAni, violentAni
end

function BallNode:setStartTimeEndTime(startTime, endTime)
    self.startTime = startTime
    if math.abs(startTime - endTime) < 0.01 then
        self.endTime = self.startTime + 0.01
        self.deltaTime = 0.01
    else
        self.endTime = endTime
        self.deltaTime = endTime - startTime
    end
end

function BallNode:getTimeLerp()
    local lerp = self.time / self.deltaTime
    return lerp
end

function BallNode:getRealTimeLerp()
    local elapsedTime = HolyLandController.getInstance():getServerTime() - self.startTime
    if elapsedTime < 0 then
        elapsedTime = 0
    end
    return elapsedTime / self.deltaTime
end

function BallNode:destroy()
    -- 以下一定要先删除m_fightAni, 这样底层就会自动停止addNodeToBone接口所添加update事件
    if self.actionSpineNode then
        -- 只有战斗小球才有actionSpineNode,当战斗小球销毁时,战斗小球总数减一
        BallNode.BallCount = BallNode.BallCount - 1
        self.actionSpineNode:removeFromParent()
    end
    self:removeFromParent()
end

--------------------------------------HolyLandBattle-------------------------------
function HolyLandBattle:create(marchLineLayer)
    return HolyLandBattle.new(marchLineLayer)
end

function HolyLandBattle:ctor(marchLineLayer)
    -- cc.Director:getInstance():setDisplayStats(true)
    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self:registerScriptHandler(onNodeEvent)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")
    
    self.marchLineLayer = marchLineLayer

    self.createAttackBallEventList = {}
    self.createMovingBallEventList = {}
    self.createLordMovingBallEventList = {}

    self.fightPushList = {}
    self.fightCityPushList = {}
    self.campFightFlag = {}

    self.attackingBallList = {}
    self.lordBallList = {}
    self.carriageList = {}

    self.attackPointStates = {}

    self.pathData = require("game.holyland.model.HolyLandPathData")
end

function HolyLandBattle:onEnter()
    self:createLayers()
    gNotifierCenter:listen("sanctuaryArmy.muster", self.onAssemble, self)
    gNotifierCenter:listen("sanctuaryArmy.cancelMuster", self.onCancelAssemble, self)
    registerScriptObserver(self, self.onDeclareWar, "sanctuaryCross.declareWar")
    registerScriptObserver(self, self.onMusterOver, "push.sanctuary.muster.over")
    gNotifierCenter:listen("sanctuaryBuilding.marchInfo", self.onMarchInfo, self)
    gNotifierCenter:listen("sanctuaryBuilding.buildingDetail", self.onBuildingDetail, self)
    gNotifierCenter:listen("sanctuaryArmy.march", self.onMarchPush, self)
    gNotifierCenter:listen("push.sanctuary.fight", self.onFightPush, self)
    gNotifierCenter:listen("push.sanctuary.fight.city", self.onFightCityPush, self)
    gNotifierCenter:listen("push.sanctuary.army.back", self.onArmyBack, self)
    gNotifierCenter:listen("push.sanctuary.army.back.over", self.onArmyBackOver, self)
    gNotifierCenter:listen("on_init_callback", self.onInitCallBack, self)
    gNotifierCenter:listen("push.sanctuary.stop.all.fight", self.stopAllFightForCity, self)

    gNotifierCenter:listen("push.sanctuary.user.move", self.onLordStartMove, self)
    gNotifierCenter:listen("push.sanctuary.user.back", self.noLordStartMoveBack, self)
    gNotifierCenter:listen("lockToNode", self.onLockToNode, self)

    gNotifierCenter:listen("ujh_test", self.test, self)
    gNotifierCenter:listen("ujh_test1", self.test0, self)
end

function HolyLandBattle:onExit()
    unscheduleUpdate(self)

    gNotifierCenter:ignore("sanctuaryArmy.muster", self.onAssemble, self)
    gNotifierCenter:ignore("sanctuaryArmy.cancelMuster", self.onCancelAssemble, self)
    unregisterScriptObserver(self, "sanctuaryCross.declareWar")
    unregisterScriptObserver(self, "push.sanctuary.muster.over")
    gNotifierCenter:ignore("sanctuaryBuilding.marchInfo", self.onMarchInfo, self)
    gNotifierCenter:ignore("sanctuaryBuilding.buildingDetail", self.onBuildingDetail, self)
    gNotifierCenter:ignore("sanctuaryArmy.march", self.onMarchPush, self)
    gNotifierCenter:ignore("push.sanctuary.fight", self.onFightPush, self)
    gNotifierCenter:ignore("push.sanctuary.fight.city", self.onFightCityPush, self)
    gNotifierCenter:ignore("push.sanctuary.army.back", self.onArmyBack, self)
    gNotifierCenter:ignore("on_init_callback", self.onInitCallBack, self)
    gNotifierCenter:ignore("push.sanctuary.stop.all.fight", self.stopAllFightForCity, self)

    gNotifierCenter:ignore("push.sanctuary.user.move", self.onLordStartMove, self)
    gNotifierCenter:ignore("push.sanctuary.user.back", self.noLordStartMoveBack, self)
    gNotifierCenter:ignore("push.sanctuary.army.back.over", self.onArmyBackOver, self)
    gNotifierCenter:ignore("lockToNode", self.onLockToNode, self)

    gNotifierCenter:ignore("ujh_test", self.test, self)
    gNotifierCenter:ignore("ujh_test1", self.test0, self)
end

function HolyLandBattle:getPathPointByPercent(nodeA, nodeB, percent, needDirection)
    local node0 = nodeA
    local node1 = nodeB
    percent = clampForScalar(0, 1, percent)
    if nodeA > nodeB then
        node0 = nodeB
        node1 = nodeA
        percent = 1.0 - percent
    end
    local key = string.format("%d_%d", node0, node1)
    local path = self.pathData[key]
    if path then
        for k, v in ipairs(path.weight) do
            if path.weight[k] <= percent and percent <= path.weight[k+1] then
                local delta = path.weight[k+1] - path.weight[k]
                local lerp = (percent - path.weight[k]) / delta
                local p1 = path.points[k]
                local p2 = path.points[k+1]
                local x = lerpForScalar(p1[1], p2[1], lerp)
                local y = lerpForScalar(p1[2], p2[2], lerp)
                local pos = HolyLandController.getInstance():tilePosToViewPos(ccp(x, y))
                local dir = nil
                if needDirection then
                    local angle = math.atan2(p2[2]-p1[2], p2[1]-p1[1])
                    angle = angle / math.pi
                    angle = angle * 2.0
                    if nodeA > nodeB then
                        angle = angle + 2
                    end
                    dir = (angle % 4) + 1
                end
                return pos.x, pos.y, dir
            end
        end
    end
    local model = HolyLandController:getInstance():getConfigModel()
    local nodeBConfig = model:getCityConfigByIndex(nodeB)
    local pos = HolyLandController.getInstance():tilePosToViewPos(nodeBConfig.coord)
    return pos.x, pos.y, 1
end

function HolyLandBattle:getRemainingPathPointsByPercent(nodeA, nodeB, percent)
    percent = clampForScalar(0, 1, percent)
    local points = {}
    local key = nil
    local compare = nil
    local insert = nil
    if nodeA < nodeB then
        compare = function(a, b) return a > b end
        insert = function(t,v) table.insert(t, v) end
        key = string.format("%d_%d", nodeA, nodeB)
    else
        compare = function(a, b) return a < b end
        insert = function(t,v) table.insert(t, 1, v) end
        key = string.format("%d_%d", nodeB, nodeA)
        percent = 1 - percent
    end
    local path = self.pathData[key]
    for k,v in ipairs(path.weight) do
        if compare(v, percent) then
            local p = path.points[k]
            p = HolyLandController.getInstance():tilePosToViewPos(ccp(p[1], p[2]))
            insert(points, p)
        end
    end

    return points
end

function HolyLandBattle:getDynamicPathPointByPercent(pathPoints, pathWeights, percent)
    local pos = nil
    percent = clampForScalar(0, 1, percent)
    for k,v in ipairs(pathWeights) do
        if pathWeights[k] <= percent and percent <= pathWeights[k+1] then
            local delta = pathWeights[k+1] - pathWeights[k]
            local lerp = (percent - pathWeights[k]) / delta
            local p1 = pathPoints[k]
            local p2 = pathPoints[k+1]
            local x = lerpForScalar(p1[1], p2[1], lerp)
            local y = lerpForScalar(p1[2], p2[2], lerp)
            pos = HolyLandController.getInstance():tilePosToViewPos(ccp(x, y))
        end
    end
    return pos.x, pos.y
end

function HolyLandBattle:onInitCallBack(lordData)
    -- if lordData.user.startTime then
    --     lordData.user.startId = lordData.user.nodeId
    --     self:createOrUpdateLordBall(lordData.user)
    -- end
    scheduleUpdate(self, function(what, dt)
        self:update(dt)
    end)
end


function HolyLandBattle:onAssemble(param)
    if HolyLandController.getInstance():getSelfQueueDataByUuid(param.uuid) then
        HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(param.nodeId, 0.9, 0.5)
    end
    self:createOrUpdateArmyBall(param) 
    local declareWars = HolyLandController:getInstance().m_declareWars
   
    local key = tostring(param.nodeId).."_"..param.targetId
    if declareWars[key] then
        declareWars[key].assembleArmy = declareWars[key].assembleArmy + 1
        declareWars[key].totalPower = param.totalPower
    end
  
    self:refreshCarriage(tonumber(param.nodeId),tonumber(param.targetId))
end

-- 因为服务器的集结和取消集结是瞬时行为,即服务器认为部队一集结就马上上车,没有行进到车上或者从车上下来回到城里的行为,
-- 但客户端需要做表现,因此取消集结不调用createOrUpdateArmyBall接口
function HolyLandBattle:onCancelAssemble(param)
    HolyLandController.getInstance():setMarchInfo(param)
    local carriageData = HolyLandController.getInstance():getCarriageData(param.nodeId, param.targetId)
    local declareWars = HolyLandController:getInstance().m_declareWars
    local lerp = 1
    local now = HolyLandController.getInstance():getServerTime()
    local key = tostring(param.nodeId).."_"..param.targetId
    if self.attackingBallList[param.uuid] then
        lerp = self.attackingBallList[param.uuid]:getRealTimeLerp()
        lerp = math.pow(lerp, self.attackingBallList[param.uuid].expPower)
    elseif declareWars[key] and carriageData then
        lerp = (now - carriageData.startTime) / (carriageData.endTime - carriageData.startTime)
        declareWars[key].assembleArmy = declareWars[key] .assembleArmy - 1
        declareWars[key].totalPower = param.totalPower
    end

    self:refreshCarriage(tonumber(param.nodeId),tonumber(param.targetId))

    local ball = nil
    if self.attackingBallList[param.uuid] then
        ball = self.attackingBallList[param.uuid]
    else
        local glIndex = nil
        ball, glIndex = BallNode:createBattleBall(param.uuid, self.actionSpineLayer, 0, 1)
        self.attackingBallList[param.uuid] = ball
        self["ballLayer"..tostring(glIndex)]:addChild(ball)
    end
    ball:setStartTargetNodeId(param.nodeId, param.targetId)

    local totalTime = pendingMarchTime / lerp
    local currTime = totalTime * (1 - lerp)

    local startTime = now - currTime
    local endTime = startTime + totalTime

    ball:setTargetLerp(1)
    ball:setStartTimeEndTime(startTime, endTime)
    ball:setTime(now)
    ball:setActionFinishCallback(function(thisBall)
        self:removeAttackingBall(thisBall:getArmyUuid())
    end)
    ball:setReverseMove(true)
    ball:setBallState(BallNode.BallState.MOVE_ALONG_ROAD)
end

function HolyLandBattle:onDeclareWar(param)
    local data = dictToLuaTable(param)
    if data then
        for key, v in pairs(data.declareWarNodeIds2) do
            self:createCarriage(v,v.dwNodeId,data.nodeId)
        end
    end
end

-- 部队出征
function HolyLandBattle:onMarchPush(param)
    self:createOrUpdateArmyBall(param)
end

function HolyLandBattle:onLordStartMove(data)
    local lordData = HolyLandController:getInstance():getLordData()
    if data and data.camp == lordData.user.camp then
        self:createOrUpdateLordBall(data)
    end
end

function HolyLandBattle:noLordStartMoveBack(data)
    local lordData = HolyLandController:getInstance():getLordData()
    if self.lordBallList[data.uid] then
        data.state = 2
        self:createOrUpdateLordBall(data)
    end
end

function HolyLandBattle:onLockToNode(node)
    print("HolyLandBattle:onLockToNode")
    self.centered_city = node
    self.fightPushList = {}
    self.fightCityPushList = {}
    self.campFightFlag = {}
end

function HolyLandBattle:onFightPush(data)
    if data.nodeId == self.centered_city then
        local now = HolyLandController.getInstance():getServerTime()
        if now-fightPushExceedThreshold > data.nextFightTime then    -- 这里减去的fightPushExceedThreshold是一个阈值,哪怕现在时间与data.nextFightTime相比已经过了少于这么多毫秒,仍然认为推送有效
            print("HolyLandBattle:onFightPush nextFightTime already passed, ditch it")
        else
            print("HolyLandBattle:onFightPush accept new fight push")
            if not self.fightPushList[data.atk.camp] then
                self.fightPushList[data.atk.camp] = {}
            end
            table.insert(self.fightPushList[data.atk.camp], data)
        end
    else
        print("HolyLandBattle:onFightPush this fight push is not current node, ditch it")
    end
end

-- 战斗结果推送
function HolyLandBattle:processFightPush(data)
    local attackData = data.atk
    local defeatData = data.def

    local attackMarchInfo = HolyLandController.getInstance():getMarchInfo(attackData.uuid)
    if attackMarchInfo and attackMarchInfo.armyState == NB_BATTLE_MARCH_STATE.BACK then
        -- 攻击方小球已经回城了,此战斗推送没有意义,直接丢弃
        print("HolyLandBattle:processFightPush ditch it for attack ball is back")
        return
    end

    local defeatMarchInfo = HolyLandController.getInstance():getMarchInfo(defeatData.uuid)
    if defeatMarchInfo and defeatMarchInfo.armyState == NB_BATTLE_MARCH_STATE.BACK then
        -- 防守方小球已经回城了,此战斗推送没有意义,直接丢弃
        print("HolyLandBattle:processFightPush ditch it for defeat ball is back")
        return
    end

    local attackBall = self:createOrUpdateArmyBall(attackData)
    if not attackBall.circleAroundParamInited then
        attackBall:initParamsForCircleAround(true)
    else
        attackBall:restoreMovingParams()
    end

    local defeatBall = self:createOrUpdateArmyBall(defeatData)
    if not defeatBall.circleAroundParamInited then
        defeatBall:initParamsForCircleAround(true)
    else
        attackBall:restoreMovingParams()
    end
    
    local attackPoint = self:takeAttackPointForCamp(attackData.camp)
    print("take attackPoint", attackPoint, "for camp", attackData.camp)
    self:setBallToAttackEnemy(attackBall, attackPoint, attackData, data.round, data.nodeId, data.defNum, attackData.camp)
    self:setBallToAttackEnemy(defeatBall, attackPoint, defeatData, data.round, data.nodeId, data.defNum, attackData.camp)
end

-- 占用一个战斗点位，在城的周围分布着六个战斗点位，调用这个接口，返回一个可用的战斗点位
-- 2025.9.5接口改为一个阵营的战斗点位是固定的
function HolyLandBattle:takeAttackPointForCamp(camp)
    for k,v in pairs(self.attackPointStates) do
        if v == camp then
            return k
        end
    end
    table.insert(self.attackPointStates, camp)
    return #self.attackPointStates
end

-- 某个战斗点位的战斗结束了，释放这个战斗点位
function HolyLandBattle:freeAttackPoint(index)
    -- print("freeAttackPoint", index)
    -- self.attackPointStates[index] = true
end

-- 打城推送
function HolyLandBattle:onFightCityPush(param)
    local cityServerData = HolyLandController:getInstance():getCityDetail()
    if cityServerData and tonumber(cityServerData.info.nodeId) == tonumber(param.nodeId)  then
        cityServerData.info.cityDefValue = param.cityDefValue
        cityServerData.info.camp = param.camp
        cityServerData.info.firstNode = param.firstNode
        HolyLandMapView:call("instance"):upCityCamp()
    end
    local each = param.dead / attackCityTimes
    local function createFlyDamage()
        self:flyDamageForNode(param.nodeId, each)
    end
    for i=1,attackCityTimes do
        local delay = cc.DelayTime:create(attackCityAnimTime * (i - 0.5))
        local func = cc.CallFunc:create(createFlyDamage)
        local sequence = cc.Sequence:create(delay, func)
        self:runAction(sequence)
    end
  
    if param.isOver then
        -- 当前城被占领了 清楚下被宣战的信息
        local d = {
            nodeId = param.nodeId,
            declareWar = ""
        }
        HolyLandController:getInstance():setDeclareWar(d)
    end
    
    for k,v in pairs(self.attackingBallList) do
        if v:getTargetNodeId() == param.nodeId then
            local valid = param.isOver or v:getBallState() == BallNode.BallState.CIRCLE_AROUND
            if valid then
                v:saveMovingParams()
                v:initParamsForAttackCity(attackCityTimes)
                v:setBallState(BallNode.BallState.ATTACK_CITY)

                v:setPlayAnimCallback(function(thisBall, round)
                    thisBall:playAttackCityAnim()
                end)
                v:setActionFinishCallback(function(thisBall)
                    if param.isOver then
                        -- 如果是打城结束,那么所有的小球都需要回城,回城之后删除就行
                        thisBall:initParamsForMoveBetweenTwoPoints(math.random(800,1000)/100)
                        local x, y = thisBall:getPosition()
                        thisBall:setTwoPoint(ccp(x,y), thisBall:getStartNodePosInPoint())
                        thisBall:setBallState(BallNode.BallState.MOVE_BETWEEN_TWO_POINT)
                        thisBall:stopPlayViolentAnim()
                        HolyLandController.getInstance():updateCityCampForFight(param.nodeId, param.camp)
                        HolyLandMapView:call("instance"):upCityInfo()
                        return function(_thisBall)
                            self:removeAttackingBall(_thisBall:getArmyUuid())
                        end
                    else
                        thisBall:restoreMovingParams()
                        thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
                        thisBall:setPlayAnimCallback()
                        thisBall:setAttackCityAngle(0)
                    end
                end)
            end
        end
    end
end

-- 行军回城
function HolyLandBattle:onArmyBack(param)
    self:createOrUpdateArmyBall(param)
end

-- 行军回城完成
function HolyLandBattle:onArmyBackOver(param)
    self:removeAttackingBall(param.uuid)
    if param.push and HolyLandController.getInstance():getSelfQueueDataByUuid(param.uuid) then
        LuaController:flyHint("", "", getLang("23107807"))  --撤回成功
    end
end

function HolyLandBattle:onMusterOver(param)
    local data = dictToLuaTable(param)
    local atk = data.params.atk
    --dump(data,"onMusterOver")
    for key, v in pairs(atk) do
        self:createOrUpdateArmyBall(v)
    end
end
-- 点队列信息
function HolyLandBattle:onMarchInfo(data)
    if #data.info < 1 then
        return
    end

    self.createMovingBallEventList = {}
    self.createLordMovingBallEventList = {}

    local lordData = HolyLandController:getInstance():getLordData()
    self.attackPointStates = {}
    for key, v in pairs(data.info) do
        ------------------- 分帧创建领主移动小球 ---------------------- 
        local willCreatedBallCount = #v.srcUser + #v.dstUser
        local groupCount = math.ceil(willCreatedBallCount / opForBatch)
        local groups0 = {}
        for i=1, groupCount do
            groups0[i] = {}
            table.insert(self.createLordMovingBallEventList, function()
                for k,v in pairs(groups0[i]) do
                    self:createOrUpdateLordBall(v)
                end
            end)
        end
        local index = 0
        -- 从这个出发移动的领主信息
        for key, v1 in pairs(v.srcUser) do
            -- HolyLandController:getInstance():upUserData(v1)
            if v1.camp == lordData.user.camp then
                local groupId = math.floor(index / opForBatch) + 1
                table.insert(groups0[groupId], v1)
                -- self:createOrUpdateLordBall(v1)
                index = index + 1
            end
        end
        -- 移动到这个点的领主信息
        for key, v1 in pairs(v.dstUser) do
            -- HolyLandController:getInstance():upUserData(v1)
            if v1.camp == lordData.user.camp then
                local groupId = math.floor(index / opForBatch) + 1
                table.insert(groups0[groupId], v1)
                -- self:createOrUpdateLordBall(v1)
                index = index + 1
            end
        end

        ------------------- 分帧创建移动的小球 ----------------------
        local willCreatedBallCount = #v.srcArmy + #v.dstArmy
        local groupCount = math.ceil(willCreatedBallCount / opForBatch)
        local groups1 = {}
        for i=1, groupCount do
            groups1[i] = {}
            table.insert(self.createMovingBallEventList, function()
                for k,v in pairs(groups1[i]) do
                    self:createOrUpdateArmyBall(v)
                end
            end)
        end

        local index = 0
        -- 从这个出发的队列信息（包括 出征的 返回的 战斗的 援助的）
        for key, v1 in pairs(v.srcArmy) do
            local groupId = math.floor(index / opForBatch) + 1
            table.insert(groups1[groupId], v1)
            -- self:createOrUpdateArmyBall(v1)
            index = index + 1
        end
        -- 到这个点的队列信息（包括 出征的 返回的 战斗的 援助的）
        for key, v1 in pairs(v.dstArmy) do
            local groupId = math.floor(index / opForBatch) + 1
            table.insert(groups1[groupId], v1)
            -- self:createOrUpdateArmyBall(v1)
            index = index + 1
        end
    end
end

function HolyLandBattle:removeAllAttackingBalls()
    self.attackingBallList = {}
    self.ballLayer0:removeAllChildren()
    self.ballLayer1:removeAllChildren()
end

function HolyLandBattle:getAttackingBallCount()
    return self.ballLayer0:getChildrenCount() + self.ballLayer1:getChildrenCount()
end

-- 建筑点详细信息
function HolyLandBattle:onBuildingDetail(data)
    if self.lastDetailCityNode then
        local model = HolyLandController:getInstance():getConfigModel()
        local configA = model:getCityConfigByIndex(self.lastDetailCityNode)
        local configB = model:getCityConfigByIndex(data.info.nodeId)
        local distance = manhattenDistance(configA.coord, configB.coord)
        if distance >= 30 then
            self:removeAllAttackingBalls()
        end
    end
    self.lastDetailCityNode = data.info.nodeId
    
    local createdBallCount = self:getAttackingBallCount()
    local willCreatedBallCount = #data.atkArray + #data.defHelpArray
    if createdBallCount + willCreatedBallCount > maxBallCount then
        self:removeAllAttackingBalls()
    end

    self.createAttackBallEventList = {}

    -- 以下为分帧创建战斗小球,防止因为一次创建小球太多而卡顿
    local groupCount = math.ceil(willCreatedBallCount / opForBatch)
    local groups = {}
    for i=1,groupCount do
        groups[i] = {}
        table.insert(self.createAttackBallEventList, function()
            for k,v in pairs(groups[i]) do
                self:createOrUpdateArmyBall(v)
            end
        end)
    end

    local index = 1
    for k, v in pairs(data.atkArray) do
        local groupId = math.floor(index / opForBatch) + 1
        table.insert(groups[groupId], v)
        -- self:createOrUpdateArmyBall(v)
        index = index + 1
    end

    local sub_stage = HolyLandController:getInstance():getCurSubStage()
    for k,v in pairs(data.defHelpArray) do
        -- 只有在战斗阶段才显示所有的援助小球,非战斗阶段只显示自己援助的小球
        if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE or HolyLandController.getInstance():getSelfQueueDataByUuid(v.uuid) then 
            local groupId = math.floor(index / opForBatch) + 1
            table.insert(groups[groupId], v)
            -- self:createOrUpdateArmyBall(v)
            index = index + 1
        end
    end
    
    -- 战斗阶段才显示
    -- local sub_stage = HolyLandController:getInstance():getCurSubStage()
    -- if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then 
    --     for key, v in pairs(data.defHelpArray) do
    --         self:createOrUpdateArmyBall(v)
    --     end
    -- end
    HolyLandMapView:call("instance"):upCityInfo()

    for key, v in pairs(data.info.declareWarNodeIds) do
        self:createCarriage(v,data.info.nodeId,v.dwNodeId)
    end
    
    for key, v in pairs(data.info.declareWarNodeIds2) do
        self:createCarriage(v,v.dwNodeId,data.info.nodeId)
    end
end

function HolyLandBattle:createCarriageData(data,nodeId,targetId)
    -- 马车数据
    local declareWars = HolyLandController:getInstance().m_declareWars
    local declare = {
        nodeId = nodeId,
        targetId = targetId,
        startTime = data.declareWarTime,
        endTime = tonumber(data.declareWarTime)/1000 + HolyLandController:getInstance():getAssembleTime(),
        assembleArmy = data.assembleArmy,
        totalPower = data.totalPower or 0
    }
    local key = tostring(nodeId).."_"..targetId
    declareWars[key] = declare
end

-- 马车
function HolyLandBattle:createCarriage(data,nodeId,targetId)
    self:createCarriageData(data,nodeId,targetId)
    local carriageKey = string.format("%d_%d", nodeId, targetId)
    if self.carriageList[carriageKey] then 
        self.carriageList[carriageKey]:updateView()
        return 
    end
    local startTime = data.declareWarTime / 1000
    local endTime = startTime +  HolyLandController:getInstance():getAssembleTime()
    if getTimeStampWithMicroSeconds() >= endTime then return end
    local curTime = getTimeStampWithMicroSeconds() - startTime

    HolyLandController.getInstance():setCarriageData(nodeId, targetId, startTime, endTime)

    local carriage = CarriageNode:create(nodeId, targetId, curTime)
    carriage:setStartTimeEndTime(startTime, endTime, curTime)
    carriage:setActionFinishCallback(function(thisCarriage)
        self:removeCarriage(thisCarriage:getStartNodeId(), thisCarriage:getTargetNodeId())
    end)

    self.carriageList[carriageKey] = carriage
    self.carriageLayer:addChild(carriage)

    -- -- 宣战 行动期 阶段才显示 马车
    -- local sub_stage = HolyLandController:getInstance():getCurSubStage()
    -- if sub_stage >= NB_BATTLE_SUB_STAGE.NB_SUB_WAGEWAR_READY and  sub_stage < NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
    --     if not list[key] then
    --         local node = self:getCarriageNode(declare)
    --         list[key] = node
    --     end
    -- end
   
end

-- 领主迁城,
-- direction:移动方向,是迁城还是取消迁城
--      true 迁城移动
--      false 取消迁城
function HolyLandBattle:createOrUpdateLordBall(data)
    local userData = {
        camp=data.camp,
        pic=data.pic,
        picVer=data.picVer,
        name=data.name,
        picfraId=data.picfraId,
        state=data.state,
        uid=data.uid,
        moveCdTime=data.moveCdTime,
        targetId = data.targetId,
        startTime = data.startTime,
        endTime = data.endTime
    }
    HolyLandController:getInstance():upUserData(userData)
    local startTime = data.startTime / 1000
    local endTime = data.endTime / 1000
    local curTime = HolyLandController.getInstance():getServerTime() - startTime

    if not self.lordBallList[data.uid] then
        local ball = BallNode:createLordMovingBall(data.uid, data.pic, data.startId, data.targetId, curTime, data.movePath)
        self.lordBallList[data.uid] = ball
        self.lordBallLayer:addChild(ball)
    end
    local ball = self.lordBallList[data.uid]

    if data.state == 1 then
        -- 是迁城
        ball:setReverseMove(false)
    else
        -- 是取消迁城
        startTime = endTime - moveCityTime
        curTime = getTimeStampWithMicroSeconds() - startTime
        ball:setReverseMove(true)
    end

    ball:setActionFinishCallback(function(thisBall)
        self:removeLordBall(thisBall:getLordUid())
    end)
    ball:setStartTimeEndTime(startTime, endTime)
    ball:setTime(curTime)
end

function HolyLandBattle:flyDamageForNode(nodeId, damage)
    local model = HolyLandController:getInstance():getConfigModel()
    local nodeConfig = model:getCityConfigByIndex(nodeId)
    local pos = HolyLandController.getInstance():tilePosToViewPos(nodeConfig.coord)

    local damageText = Drequire("game.holyland.ui.HolyLandDamageText").new()
    damageText:setDamage(damage)
    damageText:setPosition(pos)
    damageText:fly()
    self:addChild(damageText)
end

local testIndex = 0

function HolyLandBattle:test0()
    -- for i=1,10 do
    --     self:createOrUpdateArmyBallTest()
    -- end
    self:flyDamageForNode(1721, 100)
end

function HolyLandBattle:test()
    self.createAttackBallEventList = {}
    local createFunc = function()
        for i=1,20 do
            self:createOrUpdateArmyBallTest()
        end
    end
    for i=1,50 do
        table.insert(self.createAttackBallEventList, createFunc)
    end
    -- for i=1,1000 do
    --     self:createOrUpdateArmyBallTest()
    -- end
end

function HolyLandBattle:createOrUpdateArmyBallTest()
    local startTime = getTimeStampWithMicroSeconds()
    local endTime = startTime + 30
    local curTime = startTime + 27
    local ballState = BallNode.BallState.NONE
    local targetLerp = 1
    local callback = nil
    local reversed = false

    local uuid = "ujh_test"..testIndex
    if not self.attackingBallList[uuid] then
        local ball, glIndex = BallNode:createBattleBallTest(uuid, self.actionSpineLayer, 1611, 1733, curTime, exp)
        self.attackingBallList[uuid] = ball
        self["ballLayer"..tostring(glIndex)]:addChild(ball)
        testIndex = testIndex + 1
    end

    local ball = self.attackingBallList[uuid]
    if true then
        local state = ball:getBallState()
        local unchangedState = {[BallNode.BallState.SPREAD]=1, 
                                [BallNode.BallState.CIRCLE_AROUND]=1, 
                                [BallNode.BallState.ATTACK_ENEMY]=1, 
                                [BallNode.BallState.ATTACK_CITY]=1}
        if unchangedState[state] then
            -- 如果当前小球已经处于这些状态，则小球状态不做任何改变
            return ball
        else
            -- 一开始创建的时候就是战斗或者援助状态，那么需要从中心散开，散开之后才能开始战斗
            ball:initParamsForSpread()
            startTime = ball.startTime
            endTime = ball.endTime
            curTime = 0
            callback = function(_thisBall)
                -- 散开完成之后，小球进入战斗等待状态
                _thisBall:initParamsForCircleAround()
                _thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
            end
            ballState = BallNode.BallState.SPREAD
        end
    end

    ball:setBallState(ballState)
    ball:setTargetLerp(targetLerp)
    ball:setStartTimeEndTime(startTime, endTime)
    ball:setTime(curTime)
    ball:setActionFinishCallback(callback)
    ball:setReverseMove(reversed)
    return ball
end

function HolyLandBattle:createOrUpdateArmyBall(data, exp)
    HolyLandController.getInstance():setMarchInfo(data)
    local startTime = data.startTime / 1000
    local endTime = data.endTime / 1000
    local curTime = math.max(getTimeStampWithMicroSeconds() - startTime, 0)

    if not self.attackingBallList[data.uuid] then
        local ball, glIndex = BallNode:createBattleBall(data.uuid, self.actionSpineLayer, curTime, exp)
        self.attackingBallList[data.uuid] = ball
        self["ballLayer"..tostring(glIndex)]:addChild(ball)
    end

    local ball = self.attackingBallList[data.uuid]
    ball:setStartTargetNodeId(data.nodeId, data.targetId)

    local targetLerp = 1
    local ballState = BallNode.BallState.NONE
    local callback = nil
    local reversed = false
    if data.armyState == NB_BATTLE_MARCH_STATE.PENDING then
        -- 根据集结小车的位置计算targetLerp
        local carriageData = HolyLandController.getInstance():getCarriageData(data.nodeId, data.targetId)
        local now = HolyLandController.getInstance():getServerTime()
        if carriageData then
            targetLerp = (now - carriageData.startTime) / (carriageData.endTime - carriageData.startTime)
        end
        startTime = now
        curTime = 0
        endTime = startTime + pendingMarchTime / targetLerp
        -- 如果小球处于集结状态，那么当小球到达小车后就可以直接删除掉
        callback = function(thisBall)
            self:removeAttackingBall(thisBall:getArmyUuid())
        end
        ballState = BallNode.BallState.MOVE_ALONG_ROAD
    elseif data.armyState == NB_BATTLE_MARCH_STATE.BACK then
        -- 当需要小球撤退时,要考虑一种情况,就是小球现在可能还在战斗点位战斗或者正在死亡表演呢,那就必须等到战斗表演结束再返回
        local currState = ball:getBallState()
        if currState == BallNode.BallState.ATTACK_ENEMY or currState == BallNode.BallState.DEAD then
            print("ball back home, but current is attack enemy", ball:getArmyUuid())
            ball:setAttackEnemyFinishCallback(function()
                print("ball attack finished, now it can back home", ball:getArmyUuid())
                self:createOrUpdateArmyBall(data, exp)
            end)
            return ball
        else
            -- 如果小球处于撤退状态，那么当小球到达目的地后就可以直接删除掉
            local oldStartTime = startTime
            startTime = endTime-armyMarchTime
            local ts = HolyLandController.getInstance():getServerTime()
            curTime = math.max(ts - startTime, 0)
            print("oldStartTime", oldStartTime, "startTime", startTime, "endTime", endTime, "curTime", curTime, "ts", ts, "armyMarchTime", armyMarchTime)
            ball:stopPlayViolentAnim()
            ball:setPercentage(data.curHp*100/data.maxHp)
            callback = function(thisBall)
                self:removeAttackingBall(thisBall:getArmyUuid())
            end
            reversed = true
            ballState = BallNode.BallState.MOVE_ALONG_ROAD
        end
    elseif data.armyState == NB_BATTLE_MARCH_STATE.MARCH then
        callback = function(thisBall)
            local sub_stage = HolyLandController:getInstance():getCurSubStage()
            -- 援助的小球在达到之后,根据当前阶段有不同的表现
            -- 如果小球是援助的,那么只有当前时战斗阶段或者是自己的部队才会绕城转,否则到达后直接消失
            -- 如果不是援助的小球,那么到达后就开始绕城转
            if data.type == NB_BATTLE_MARCH_TYPE.HELP then
                if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE or HolyLandController.getInstance():getSelfQueueDataByUuid(data.uuid) then 
                    thisBall:initParamsForSpread(0)
                    thisBall:setBallState(BallNode.BallState.SPREAD)
                    return function(_thisBall)
                        -- 散开完成之后，小球进入战斗等待状态
                        _thisBall:initParamsForCircleAround()
                        _thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
                    end
                else
                    self:removeAttackingBall(thisBall:getArmyUuid())
                end
            else
                thisBall:initParamsForSpread(0)
                thisBall:setBallState(BallNode.BallState.SPREAD)
                return function(_thisBall)
                    -- 散开完成之后，小球进入战斗等待状态
                    _thisBall:initParamsForCircleAround()
                    _thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
                end
            end
        end
        ballState = BallNode.BallState.MOVE_ALONG_ROAD
    elseif data.armyState == NB_BATTLE_MARCH_STATE.FIGHT_WAIT or data.armyState == NB_BATTLE_MARCH_STATE.HELP then
        local state = ball:getBallState()
        -- if data.armyState == NB_BATTLE_MARCH_STATE.FIGHT_WAIT and data.ctWinNum >= maxCtWin then
        if data.ctWinNum >= maxCtWin then
            ball:playViolentAnim()
        end
        local unchangedState = {[BallNode.BallState.SPREAD]=1, 
                                [BallNode.BallState.CIRCLE_AROUND]=1, 
                                [BallNode.BallState.ATTACK_ENEMY]=1, 
                                [BallNode.BallState.ATTACK_CITY]=1,
                                [BallNode.BallState.MOVE_BETWEEN_TWO_POINT]=1,
                                [BallNode.BallState.WAIT_FOR_FIGHT]=1}
        if unchangedState[state] then
            -- 如果当前小球已经处于这些状态，则小球状态不做任何改变
            return ball
        else
            -- 一开始创建的时候就是战斗或者援助状态，那么需要从中心散开，散开之后才能开始战斗
            ball:initParamsForSpread()
            startTime = ball.startTime
            endTime = ball.endTime
            curTime = 0
            callback = function(_thisBall)
                -- 散开完成之后，小球进入战斗等待状态
                _thisBall:initParamsForCircleAround()
                _thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
            end
            ballState = BallNode.BallState.SPREAD
        end
    end

    ball:setBallState(ballState)
    ball:setTargetLerp(targetLerp)
    ball:setStartTimeEndTime(startTime, endTime)
    ball:setTime(curTime)
    ball:setActionFinishCallback(callback)
    ball:setReverseMove(reversed)
    return ball
end

function HolyLandBattle:getAttackingBallByUuid(uuid)
    return self.attackingBallList[uuid]
end

function HolyLandBattle:getLordMovingBallbyUid(uid)
    return self.lordBallList[uid]
end

function HolyLandBattle:getCarriageById(startId, targetId)
    local key = string.format("%d_%d", startId, targetId)
    if self.carriageList[key] then
        return self.carriageList[key]
    end
    return nil
end

function HolyLandBattle:createLayers()
    self.carriageLayer = cc.Node:create()       -- 马车层，因为马车在小球下方
    self.lordBallLayer = cc.Node:create()       -- 领主移动小球层,领主移动小球因为上面有领主的头像,导致无法合批,所以单独一层
    self.ballLayer0 = cc.Node:create()           -- 战斗小球层,因为英雄头像分了两个图集,因此小球层也分两层,两层分别合批,这是第一层
    self.ballLayer1 = cc.Node:create()           -- 战斗小球层,因为英雄头像分了两个图集,因此小球层也分两层,两层分别合批,这是第二层
    self.ballAttackLayer0 = cc.Node:create()    -- 战斗对撞时,需要把小球放到最上面,因为分两个图集,所以也要分两层,这是第一层
    self.ballAttackLayer1 = cc.Node:create()    -- 战斗对撞时,需要把小球放到最上面,因为分两个图集,所以也要分两层,这是第二层
    self.nameLayer = cc.Node:create()           -- 名字层，虽让名字不显示，但仍然保留
    self.actionSpineLayer = cc.Node:create()    -- 做表演的动画层，比如死亡表演和狂暴表演
    self:addChild(self.carriageLayer)
    self:addChild(self.lordBallLayer)
    self:addChild(self.ballLayer0)
    self:addChild(self.ballLayer1)
    self:addChild(self.ballAttackLayer0)
    self:addChild(self.ballAttackLayer1)
    self:addChild(self.nameLayer)
    self:addChild(self.actionSpineLayer)
end


-- 清除小车及数据
function HolyLandBattle:removeCarriage(startNodeId, targetNodeId)
    local carriageKey = string.format("%d_%d", startNodeId, targetNodeId)
    if self.carriageList[carriageKey] then
        self.carriageList[carriageKey]:removeFromParent()
        HolyLandController.getInstance():removeCarriageData(startNodeId, targetNodeId)
        self.carriageList[carriageKey] = nil
    end
end

-- 清除领主小球及数据
function HolyLandBattle:removeLordBall(lordUid)
    if self.lordBallList[lordUid] then
        self.lordBallList[lordUid]:destroy()
        self.lordBallList[lordUid] = nil
    end
end

-- 清除战斗小球及数据
function HolyLandBattle:removeAttackingBall(armyUuid)
    if self.attackingBallList[armyUuid] then
        self.attackingBallList[armyUuid]:destroy()
        HolyLandController.getInstance():removeMarchInfo(armyUuid)
        self.attackingBallList[armyUuid] = nil
    end
end

function HolyLandBattle:stopAllFightForCity(nodeId)
    for k,v in pairs(self.attackingBallList) do
        if v:getTargetNodeId() == nodeId then
            local queueInfo = HolyLandController.getInstance():getMarchInfo(v:getArmyUuid())
            if queueInfo.type == NB_BATTLE_MARCH_TYPE.DEF then
                self:removeAttackingBall(v:getArmyUuid())
            else
                v:initParamsForMoveBetweenTwoPoints(math.random(800,1000)/100)
                local x, y = v:getPosition()
                v:setTwoPoint(ccp(x,y), v:getStartNodePosInPoint())
                v:setBallState(BallNode.BallState.MOVE_BETWEEN_TWO_POINT)
                v:stopPlayViolentAnim()
                v:setActionFinishCallback(function(thisBall)
                    self:removeAttackingBall(thisBall:getArmyUuid())
                end)
            end
        end
    end
end

function HolyLandBattle:attackCityFunction(phase)
    phase = math.fmod(phase, 1)
    local span = 1/26
    local index = math.floor(phase/span)
    local lerp = (phase-index*span)/span
    local value = lerpForScalar(attackCityCurvePoint[index+1], attackCityCurvePoint[index+2], lerp)
    return value
end

function HolyLandBattle:rotateFunction(phase, amplitude, bias)
    return (13 * math.sin(3 * phase) + 12 * math.sin(5 * phase) + 15 * math.sin(8 * phase)) * amplitude + bias
end

function HolyLandBattle:idleFunction(phase, amplitude, bias)
    return (math.sin(2 * phase) / 3 + math.sin(math.pi * phase / 2)) * amplitude + bias
end

function HolyLandBattle:ditherMoveFunction(phase, amplitude)
    return math.sin(100*phase)*amplitude/math.sqrt(100*phase)
end

function HolyLandBattle:normalMoveFunction(phase, amplitude)
    return phase
end

function HolyLandBattle:update(dt)
    self:processEvent(dt)
    self:updateForAttackingBalls(dt)
    self:updateForLordBalls(dt)
    self:updateForCarriages(dt)
end

function HolyLandBattle:processEvent(dt)
    if #self.createAttackBallEventList > 0 then
        local event = self.createAttackBallEventList[1]
        table.remove(self.createAttackBallEventList, 1)
        event(dt)
    elseif #self.createMovingBallEventList > 0 then
        local event = self.createMovingBallEventList[1]
        table.remove(self.createMovingBallEventList, 1)
        event(dt)
    elseif #self.createLordMovingBallEventList > 0 then
        local event = self.createLordMovingBallEventList[1]
        table.remove(self.createLordMovingBallEventList, 1)
        event(dt)
    end

    for k,v in pairs(self.fightPushList) do
        self:processFightPushListForCamp(k, v)
    end
end

function HolyLandBattle:processFightPushListForCamp(camp, pushList)
    if self.campFightFlag[camp] then
        return
    end
    while #pushList > 0 do
        local fightPush = pushList[1]
        local now = HolyLandController.getInstance():getServerTime()
        if now-fightPushExceedThreshold > fightPush.nextFightTime then   -- 这里的fightPushExceedThreshold同下面的onFightPush
            -- 过时的推送,直接删除掉
            print("HolyLandBattle:processFightPushListForCamp fight push already timeout, ditch it")
            table.remove(pushList, 1)
        else
            print("HolyLandBattle:processFightPushListForCamp now process fight push")
            self:processFightPush(fightPush)
            table.remove(pushList, 1)
            break
        end
    end
end

-- 更新战斗小球
function HolyLandBattle:updateForAttackingBalls(dt)
    for _,v in pairs(self.attackingBallList) do
        v:addTime(dt)
        local ballState = v:getBallState()
        if ballState == BallNode.BallState.NONE then
            print("ball in none state, do nothing")
        elseif ballState == BallNode.BallState.CIRCLE_AROUND then
            -- 绕城
            self:updateBallForCircleAround(v)
        elseif ballState == BallNode.BallState.MOVE_ALONG_ROAD then
            -- 沿着路线行进
            self:updateBallForAlongRoad(v)
        elseif ballState == BallNode.BallState.MOVE_BETWEEN_TWO_POINT then
            -- 在两点之间行进
            self:updateBallForMoveBetweenTwoPoint(v)
        elseif ballState == BallNode.BallState.SPREAD then
            -- 散开
            self:updateBallForSpread(v)
        elseif ballState == BallNode.BallState.ATTACK_ENEMY then
            -- 小球碰撞
            self:updateBallForAttackEnemy(v)
        elseif ballState == BallNode.BallState.ATTACK_CITY then
            -- 小球打城
            self:updateBallForAttackCity(v)
        elseif ballState == BallNode.BallState.DEAD then
            -- 小球死亡，需要一定的时间播放死亡动画
            self:updateBallForDead(v)
        elseif ballState == BallNode.BallState.WAIT_FOR_FIGHT then
            -- 在战斗点位等待下一次战斗
            self:updateBallForWaitForFight(v)
        end
    end
end

-- 更新领主移动小球
function HolyLandBattle:updateForLordBalls(dt)
    for _,v in pairs(self.lordBallList) do
        v:addTime(dt)
        self:updateLordMovingForAlongRoad(v)
    end
end

-- 领主眼路径移动,因为迁城能迁到间接连接的城,所以需要使用动态算出的路径
function HolyLandBattle:updateLordMovingForAlongRoad(ball)
    local lerp = ball:getRealTimeLerp()
    if lerp < ball.targetLerp and ball.pathPoints and ball.weights then
        if ball.reverseMove then
            lerp = 1 - lerp
        end
        lerp = math.pow(lerp, ball.expPower)
        local x, y = self:getDynamicPathPointByPercent(ball.pathPoints, ball.weights, lerp)
        ball:setPosition(x, y)
    else
        ball:actionFinished()
    end
end

function HolyLandBattle:updateForCarriages(dt)
    for _,v in pairs(self.carriageList) do
        v:addTime(dt)
        self:updateCarriageForAlongRoad(v)
    end
end

-- 将战斗小球置于战斗层,用于战斗表演
function HolyLandBattle:bringBallToTop(ball)
    print("bringBallToTop", ball.glIndex)
    ball:retain()
    ball:removeFromParent()
    self["ballAttackLayer"..tostring(ball.glIndex)]:addChild(ball)
    ball:release()
end

-- 战斗表演结束后,将小球放回原来的层
function HolyLandBattle:putBallBack(ball)
    print("bringBallToTop putBallBack", ball.glIndex)
    ball:retain()
    ball:removeFromParent()
    self["ballLayer"..tostring(ball.glIndex)]:addChild(ball)
    ball:release()
end

-- 设置小球为对撞状态，
-- ball，要设置为对撞状态的小球
-- attackPointIndex，两个小球的中心位置
-- fightData，当前攻击数据
-- attackTimes，攻击轮次
-- 以下两个参数是为了战斗结束后更新城上的部队数量
-- attackNodeId, 战斗发生的城
-- defNum,战斗结束后,此城剩余不对数量
-- attackCamp 发起攻击的阵营
function HolyLandBattle:setBallToAttackEnemy(ball, attackPointIndex, fightData, attackTimes, attackNodeId, defNum, attackCamp)
    if fightData.curHp > 0 then
        -- todo 由战败方标记攻击方阵营正在战斗, 下面还需要由战败方取消标记,因为战败方要表演死亡动画,时间会比攻击方稍多,临时测试,改成胜利方标记
        self.campFightFlag[attackCamp] = true
    end
    self:bringBallToTop(ball)
    ball:saveMovingParams()
    local attackPoints = {ccp(1,0), ccp(0.5, 0.87), ccp(-0.5, 0.97), ccp(-1,0), ccp(-0.5, -0.87), ccp(0.5, -0.87)}
    local factor = 200
    local delta = cc.pMul(attackPoints[attackPointIndex], factor)
    delta = cc.pAdd(ball.targetNodePosInPoint, delta)

    local each = fightData.dead / attackTimes

    local attackType = fightData.type == 1 and 0 or 1
    local offset = (attackType * 2 - 1) * (93 - 40 * (1-ball:getBallScale()))
    local pos = cc.pAdd(delta, ccp(offset, 0))
    ball:setPosition(pos)
    ball:initParamsForAttackEnemy(attackTimes, pos, attackType)
    ball:setBallState(BallNode.BallState.ATTACK_ENEMY)
    ball:setPlayAnimCallback(function(thisBall, round)
        thisBall:playAttackEnemyAnim(fightData.ctWinNum >= maxCtWin)
        local hp = fightData.curHp + fightData.dead
        hp = hp - (round + 1) * each
        thisBall:setPercentage(hp * 100 / fightData.maxHp)
    end)
    ball:setActionFinishCallback(function(thisBall)
        self:putBallBack(thisBall)
        self:freeAttackPoint(attackPointIndex)
        if fightData.curHp < 1 then
            -- 战斗后死亡
            return self:onBallAttackFailed(thisBall, fightData)
        else
            -- 只在战斗结束后,战斗胜利的一方发送消息
            gNotifierCenter:trigger("def_num_changed_for_fight", {node=attackNodeId, num=defNum})
            self.campFightFlag[attackCamp] = false
            return self:onBallAttackWin(thisBall, fightData, pos)
        end
    end)
end

function HolyLandBattle:onBallAttackFailed(ball, fightData)
    ball:initParamsForDead()
    ball:setBallState(BallNode.BallState.DEAD)
    ball:setPlayAnimCallback(function(thisBall, round)
        print("need to play dead anim")
        thisBall:playDeadAnim()
    end)
    
    if fightData.type == NB_BATTLE_MARCH_TYPE.DEF then
        return function(thisBall)
            -- HolyLandController.getInstance():setQueueState(thisBall:getArmyUuid(), NB_BATTLE_MARCH_STATE.NONE)
            self:removeAttackingBall(thisBall:getArmyUuid())
        end
    else
        -- 非NPC战斗死亡,需要绕城旋转,等到接收到服务器的战败回城推送后就会回城
        return function(thisBall)
            thisBall:restoreMovingParams()
            thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
            thisBall:attackEnemyFinished()
        end
    end
end

function HolyLandBattle:onBallAttackWin(ball, fightData, attackPos)
    if fightData.type == NB_BATTLE_MARCH_TYPE.DEF then
        HolyLandController.getInstance():setQueueState(ball:getArmyUuid(), NB_BATTLE_MARCH_STATE.NONE)
        ball:initParamsForWaitForFight(attackPos)
        ball:setBallState(BallNode.BallState.WAIT_FOR_FIGHT)
        return function(thisBall)
            self:removeAttackingBall(thisBall:getArmyUuid())
        end
    else
        if ball:attackEnemyFinished() then return end
        ball:restoreMovingParams()
        local x = ball:getScaledTime()
        local y = self:rotateFunction(x, ball.amplitude, ball.bias)
        x = x + ball.initAngle
        local nx = math.cos(x) * y
        local ny = math.sin(x) * y
        local backToPos = cc.pAdd(ball:getTargetNodePosInPoint(), ccp(nx, ny))
        ball:saveMovingParams()
        ball:initParamsForWaitForFight(attackPos)
        ball:setBallState(BallNode.BallState.WAIT_FOR_FIGHT)
        return function(thisBall)
            -- local x,y = thisBall:getPosition()
            -- thisBall:initParamsForMoveBetweenTwoPoints(0.3)
            -- thisBall:setTwoPoint(ccp(x,y), backToPos)
            -- thisBall:setBallState(BallNode.BallState.MOVE_BETWEEN_TWO_POINT)
            --return function(_thisBall)
                local scaleTime = (math.random(30, 250) / 1000) * (math.random(0,1) - 0.5) * 2
                thisBall:setTimeScale(scaleTime)
                thisBall:initParamsForCircleAround()
                thisBall:setBallState(BallNode.BallState.CIRCLE_AROUND)
            --end
        end
    end
end

-- 绕城
function HolyLandBattle:updateBallForCircleAround(ball)
    local x = ball:getScaledTime()
    local y = self:rotateFunction(x, ball.amplitude, ball.bias)
    x = x + ball.initAngle
    local nx = math.cos(x) * y
    local ny = math.sin(x) * y
    
    ball:setPosition(cc.pAdd(ball:getTargetNodePosInPoint(), ccp(nx, ny)))
end

-- 沿着路线行进
function HolyLandBattle:updateBallForAlongRoad(ball)
    local lerp = ball:getRealTimeLerp()
    if lerp < ball.targetLerp then
        if ball.reverseMove then
            lerp = 1 - lerp
        end
        lerp = clampForScalar(0, 1, lerp)
        lerp = math.pow(lerp, ball.expPower)
        local x, y = self:getPathPointByPercent(ball:getStartNodeId(), ball:getTargetNodeId(), lerp)
        ball:setPosition(x, y)
    else
        ball:actionFinished()
    end
end

-- 在两点之间行进
function HolyLandBattle:updateBallForMoveBetweenTwoPoint(ball)
    local lerp = ball:getTimeLerp()
    lerp = math.pow(lerp, ball.expPower)
    if lerp < ball.targetLerp then
        ball:setPosition(lerpForPoint(ball.p1, ball.p2, lerp))
    else
        ball:actionFinished()
    end
end

-- 从城中心散开
function HolyLandBattle:updateBallForSpread(ball)
    local lerp = ball:getTimeLerp()
    if lerp < ball.targetLerp then
        local x = lerp * ball.deltaDistance
        local deltaPos = ccp(x, self:ditherMoveFunction(x, ball.amplitude))
        deltaPos = cc.pAdd(cc.pMul(ball.xBasis, deltaPos.x), cc.pMul(ball.yBasis, deltaPos.y))
        deltaPos = cc.pAdd(ball:getTargetNodePosInPoint(), deltaPos)
        ball:setPosition(deltaPos)
    else
        ball:actionFinished()
    end
end

-- 小球碰撞
function HolyLandBattle:updateBallForAttackEnemy(ball)
    local lerp = ball:getTimeLerp()
    if lerp < ball.targetLerp then
        lerp = lerp * ball.actionTimes
        local round = math.floor(lerp)
        lerp = math.fmod(lerp, 1)
        if lerp < ball.lastLerp then
            ball:needPlayAnim(round)
            ball:setPosition(ball.p1)
        end
        ball.lastLerp = lerp
    else
        ball:actionFinished()
    end
end

-- 小球打城
function HolyLandBattle:updateBallForAttackCity(ball)
    local lerp = ball:getTimeLerp()
    if lerp < ball.targetLerp then
        lerp = lerp * ball.actionTimes
        local round = math.floor(lerp)
        lerp = math.fmod(lerp, 1)
        if lerp < ball.lastLerp then
            ball:needPlayAnim(round)
        end
        local attackCityCurveValue = self:attackCityFunction(lerp)
        ball:setPosition(lerpForPoint(ball.p1, ball.p2, attackCityCurveValue))
        ball.lastLerp = lerp
    else
        ball:actionFinished()
    end
end

-- 死亡，只需要等待死亡动画播放结束
function HolyLandBattle:updateBallForDead(ball)
    local lerp = ball:getTimeLerp()
    if lerp < ball.targetLerp then
        lerp = lerp * ball.actionTimes
        local round = math.floor(lerp)
        lerp = math.fmod(lerp, 1)
        if lerp < ball.lastLerp then
            ball:needPlayAnim(round)
        end
        ball.lastLerp = lerp
    else
        ball:actionFinished()
    end
end

-- 在战斗点位等待下一次战斗
function HolyLandBattle:updateBallForWaitForFight(ball)
    local lerp = ball:getTimeLerp()
    if lerp < ball.targetLerp then
        local x = ball:getScaledTime()
        local y = self:idleFunction(x, ball.amplitude, ball.bias)
        local nx = math.cos(x) * y
        local ny = math.sin(x) * y
        
        ball:setPosition(cc.pAdd(ball.p1, ccp(nx, ny)))
    else
        ball:actionFinished()
    end
end

-- 马车沿着路线行进
function HolyLandBattle:updateCarriageForAlongRoad(carriage)
    local lerp = carriage:getRealTimeLerp()
    if lerp < 1 then
        local x, y, dir = self:getPathPointByPercent(carriage:getStartNodeId(), carriage:getTargetNodeId(), lerp, true)
        carriage:setPosition(x, y)
        carriage:updateDirection(dir)
        if carriage.marchLine then
            carriage.marchLine:removeFromParent()
            carriage.marchLine = nil
        end
        local line = cc.Node:create()
        self.marchLineLayer:addChild(line)
        local points = self:getRemainingPathPointsByPercent(carriage:getStartNodeId(), carriage:getTargetNodeId(), lerp)
        table.insert(points, 1, ccp(x, y))

        local own = HolyLandController.getInstance():getConfigModel():isOwnNode(carriage:getStartNodeId())
        if #points > 1 then
            local p1 = points[1]
            local p2 = nil
            for i=2,#points do
                p2 = points[i]
                local distance = ccpDistance(p1, p2)
                local angle = math.atan2(p2.y-p1.y, p2.x-p1.x)
                angle = angle * 180 / math.pi
                local road = self:createStraightMarchLine(distance, own and campColor[1] or campColor[2])
                road:setRotation(-angle)
                road:setPosition(p1)
                line:addChild(road)
                -- local a = cc.Label:createWithSystemFont("0", "Helvetica", 22, cc.size(0.0,0))
                -- a:setAnchorPoint(0.5, 0.5)
                -- a:setPosition(p1)
                -- line:addChild(a)

                p1 = p2
            end
        end
        carriage.marchLine = line
    else
        carriage:actionFinished()
    end
end

function HolyLandBattle:createStraightMarchLine(length, color)
	local road = cc.Sprite:create("dresource/holyland_map/xingjuxian.png")
    road:setColor(color)
	road:setAnchorPoint(0, 0.5)
	local sz = road:getContentSize()
    length = math.floor(length / sz.width) * sz.width
	road:setTextureRect(cc.rect(0,0, length, sz.height))
	return road
end

function HolyLandBattle:refreshCarriage(nodeId,targetId)
    local carriage = self:getCarriageById(nodeId,targetId) 
    if carriage then 
       carriage:updateView()
    end
end

return HolyLandBattle


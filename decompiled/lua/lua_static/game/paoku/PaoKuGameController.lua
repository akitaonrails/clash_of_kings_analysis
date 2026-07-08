local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")
local PaoKuGameController = class("PaoKuGameController")

local PaoKuGameInstance = nil
function PaoKuGameController.getInstance()
	if PaoKuGameInstance == nil then
		PaoKuGameInstance = PaoKuGameController.new()
	end
	return PaoKuGameInstance
end

function PaoKuGameController:ctor()   
    self.m_enemySystem = Drequire("game.paoku.Enemy.PaoKuEnemySystem"):create(self)
    self.m_playerSystem = Drequire("game.paoku.Player.PaoKuPlayerSystem"):create(self)
    self.m_bulletSystem = Drequire("game.paoku.Bullet.PaoKuBulletSystem"):create(self)
    self.m_hpSystem = Drequire("game.paoku.Hp.PaoKuHpBarSystem"):create(self)
    self.m_numberSystem = Drequire("game.paoku.Number.PaoKuNumberSystem"):create(self)
    self.m_blockSystem = Drequire("game.paoku.Block.PaoKuBlockSystem"):create(self)
    self.m_barrelSystem = Drequire("game.paoku.Barrel.PaoKuBarrelSystem"):create(self)
end

function PaoKuGameController:start()
    self.m_start = true
    self.m_t = 0
    self:schedule()
end

function PaoKuGameController:stop()
    self:unSchedule() 
    self.m_start = false 
    self.m_t = 0
end

function PaoKuGameController:purge() 
    self:stop()  
    self.m_enemySystem:unSchedule()
    -- bullet / player 的对象池预热定时器同样挂在全局 Director scheduler 上（scheduleScriptFunc），
    -- 其闭包持有 system 自身引用。这里若只把字段置 nil 不停定时器，view 销毁后定时器仍会继续跑
    -- _cacheTick → _buildBulletNodes → addChild 到已被释放的 bulletLayer/playerLayer，
    -- 触发 "invalid 'cobj' in lua_cocos2dx_Node_addChild" 崩溃。必须和 enemy 一样显式停掉。
    if self.m_bulletSystem then self.m_bulletSystem:_unSchedule() end
    if self.m_playerSystem then self.m_playerSystem:_unSchedule() end
    self.m_enemySystem = nil
    self.m_playerSystem = nil
    self.m_bulletSystem = nil
    self.m_hpSystem = nil
    self.m_numberSystem = nil
    self.m_blockSystem = nil
    self.m_barrelSystem = nil
    PaoKuGameInstance = nil
end

function PaoKuGameController:schedule()
    local function update(dt) self:update(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0.01, false)

    -- 原 0.01s 定时会让 scheduler 每秒唤醒 100 次，而逻辑步长是 GameSpeed(=1/30)，
    -- 意味着约 2/3 的唤醒只是累加 m_t 然后立即 return。
    -- 改为 GameSpeed 后每次唤醒都能直接驱动一次逻辑，减少无效 Lua<->C++ 胶水调用
    -- self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, PaoKuCommon.GameSpeed, false)
end

function PaoKuGameController:unSchedule()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    end
    self.entry = nil
end

function PaoKuGameController:update(dt)
    if not self.m_start then
        return
    end

    -- self.m_t = self.m_t + t
    -- if self.m_t < PaoKuCommon.GameSpeed then
    --     return
    -- end
    -- local dt = math.min(PaoKuCommon.GameSpeed, self.m_t)
    -- self.m_t = self.m_t - PaoKuCommon.GameSpeed

    if not self.m_curentLevelCtrl then
        return
    end
    self.m_curentLevelCtrl:update(dt)

    -- 敌人空间网格由 PaoKuEnemySystem 增量维护（addEnemy / updateMove / recycle），无需每帧全量重建
    -- 注意：子弹碰撞不可放在 player update 之前，否则本帧新生成的子弹不会参与检测，贴脸首帧会整段穿过敌人

    local collideData = self.m_blockSystem:onCollisionSoldiers(self.m_playerSystem:getSoldierList())
    if collideData.isCollide then
        if collideData.value < 0 then
            -- 负值板：|value| >= 当前士兵数 → 全灭；否则按生成顺序（最早出来的先死）杀 |value| 个
            local toKill = -collideData.value
            local liveCount = self.m_playerSystem:getLiveSoldierCount()
            if toKill >= liveCount then
                self.m_playerSystem:destoryAllSoldier()
            else
                self.m_playerSystem:destorySoldiersBySpawnOrder(toKill)
            end
        else
            self:addSoldier(collideData.value, { blockSpawnImmunity = true, showAppearEffect = true })
        end
    end

    self.m_barrelSystem:onCollisionSoldiers(self.m_playerSystem:getSoldierList())
    self.m_playerSystem:removeDeadSoldier()

    self.m_blockSystem:updateMove(dt)

    self.m_barrelSystem:updateMove(dt)
    
    self.m_enemySystem:updateMove(dt)
    self.m_playerSystem:removeDeadSoldier()
    
    self.m_playerSystem:update(dt)

    if self.m_bulletSystem then
        -- 在发射后、位移前检测（含扫掠），本帧新子弹可命中；再 updateMove 与检测所用位移一致
        self.m_bulletSystem:updateCollision(dt)
        self.m_bulletSystem:updateMove(dt)
    end
    
    self.m_hpSystem:update(dt)
end

-- 碰撞相关

function PaoKuGameController:onCollisionBullet(bullet, dt)
    local isCollide = false
    if self.m_blockSystem then
        isCollide = self.m_blockSystem:onCollisionBullet(bullet)
    end
    if isCollide then
        return isCollide, PaoKuCommon.CollisionType.Block
    end
    if self.m_barrelSystem then
        isCollide = self.m_barrelSystem:onCollisionBullet(bullet)
    end
    if isCollide then
        return isCollide, PaoKuCommon.CollisionType.Barrel
    end
    if self.m_enemySystem then
        isCollide = self.m_enemySystem:onCollisionBullet(bullet, dt)
    end
    if isCollide then
        return isCollide, PaoKuCommon.CollisionType.Enemy
    end
    return isCollide
end

function PaoKuGameController:onHit(node, hurt, isDead, showNumber, isPlayer)
    self:showHpBar(node, isDead)
    if showNumber then
        self:showNumber(hurt, node:getPosition(), false, isPlayer)
    end
end

-- 关卡管理器

function PaoKuGameController:startGame(level, str, configStr)
    self.m_level = level
    self.m_editStr = str
    self.m_configStr = configStr
    self:start()
    self:createLevelCtrl(self.m_mapConfig, self.view)
    self:initSoldier()
end

function PaoKuGameController:startGameWithFileName(fileName)
    self.m_fileName = fileName
    self:start()
    self:createLevelCtrl(self.m_mapConfig, self.view)
    self:initSoldier()
end

function PaoKuGameController:createLevelCtrl(config, view)
    self.m_curentLevelCtrl = Drequire("game.paoku.PaoKuLevelCtrl"):create(config, self, view)
    if self.m_editStr then
        self.m_curentLevelCtrl:start(self.m_editStr, self.m_configStr)
    elseif self.m_fileName then
        -- self.m_curentLevelCtrl:startWithFileName(self.m_fileName)
        self.m_curentLevelCtrl:startWithJsonData(self.m_enemyArray, self.m_enemyTotal)
    else
        self.m_curentLevelCtrl:startWithLevel(self.m_level)
    end
    self:updateProgress(0)
    self.m_curentLevelCtrl:update(0)
end

function PaoKuGameController:updateProgress(num)
    self.m_curentLevelCtrl:updateNum(num)
    local current, total = self.m_curentLevelCtrl:getNum()
    self.m_view:setProgress(current, total)
    if current <= 0 then
        self:showResultView(true)
    end
end

function PaoKuGameController:showResultView(isWin)
    if not self.m_start then
        return
    end
    self:stop()
    self.m_view:showResultView(isWin)
end

function PaoKuGameController:resetGame()
    self:stop()
    self.m_bulletSystem:reset()
    self.m_enemySystem:reset()
    self.m_blockSystem:reset()
    self.m_barrelSystem:reset()
    self.m_playerSystem:reset()
    self.m_hpSystem:reset()
    self:startGame(self.m_level, self.m_editStr)
end

-- 子弹逻辑

function PaoKuGameController:createBullet(index, pos)
    local param = {
        index = index,
        startPos = pos,
        parentNode = self.m_view:getBulletLayer(),
    }
    self.m_bulletSystem:addBullet(param)
end

function PaoKuGameController:getBulletData(index)
    return self.m_bulletSystem:getBulletData(index)
end

function PaoKuGameController:getBulletAnimationFrames(index, name)
    return self.m_bulletSystem:getAnimationFrames(index, name)
end

-- 敌人逻辑

function PaoKuGameController:addEnemyCachOver()
    self.m_view.m_isOk = true
    -- self.m_view:showGuideViewWithFileName()
    -- local ctrl = require("game.paoku.PaoKuController").getInstance()
    -- ctrl:hideSpineCloud()
end

function PaoKuGameController:createEnemy(index, pos)
    local param = {
        index = index,
        startPos = pos,
        parentNode = self.m_view:getEnemyLayer(),
        enemyMinY = self.m_mapConfig.enemyMinY
    }
    self.m_enemySystem:addEnemy(param)
end

function PaoKuGameController:createEnemyWithFormation(posData, enemyType, enemyFormation, enemyNumber, index, formationIndex)
    local param = {
        parentNode = self.m_view:getEnemyLayer(),
        enemyMinY = self.m_mapConfig.enemyMinY
    }
    self.m_enemySystem:createEnemyWithFormation(param, posData, enemyType, enemyFormation, enemyNumber, index, formationIndex)
end

function PaoKuGameController:getEnemyMoveToTargetPos()
    local pos = self.m_playerSystem:getSoldierCenterPos()
    local size = self.m_playerSystem:getSoldierSize()
    return cc.p(pos.x, pos.y + size.height / 2)
end

function PaoKuGameController:getEnemyDefaultConfig()
    local param = {
        parentNode = self.m_view:getEnemyLayer(),
        enemyMinY = self.m_mapConfig.enemyMinY,
        startPos = cc.p(0, 0),
        index = 1
    }
    return param
end

-- 血条

function PaoKuGameController:addHpBar(obj, index)
    local config = self.m_hpSystem:getHpBarConfig(index)
    config.parentNode = self.m_view:getHpBarLayer()
    self.m_hpSystem:addHpBar(obj, config)
end

function PaoKuGameController:showHpBar(obj, isDead)
    self.m_hpSystem:showHpBar(obj, isDead)
end

function PaoKuGameController:recycleHpBar(obj)
    self.m_hpSystem:recycleHpBarByObj(obj)
end

-- 玩家逻辑

function PaoKuGameController:initSoldier()
    local num = self.m_curentLevelCtrl:getInitPlayerNum()
    local level = self.m_curentLevelCtrl:getInitWeaponLevel()
    self.m_playerSystem:setWeaponLevel(level)
    self.m_playerSystem:setBulletData(self:getBulletData(level))
    self:addSoldier(num)
end

function PaoKuGameController:addSoldier(num, opts)
    local config = {
        parentNode = self.m_view:getPlayerLayer(),
    }
    self.m_playerSystem:addSoldier(num, config, opts)
end

function PaoKuGameController:getPlayerY()
    return self.m_mapConfig.bottom_y
end

function PaoKuGameController:getSoldierList()
    return self.m_playerSystem:getSoldierList()
end

function PaoKuGameController:getSoldierById(id)
    local list = self.m_playerSystem:getSoldierList()
    local target = nil
    list:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Live) and value:getId() == id then
            target = value
            return true
        end
    end)
    return target
end

function PaoKuGameController:getPlayerPos()
    return self.m_playerSystem:getPlayerPos()
end

-- 地图相关

function PaoKuGameController:setMapConfig(config)
    self.m_mapConfig = config
end

function PaoKuGameController:getMapConfig()
    return self.m_mapConfig
end

function PaoKuGameController:setView(view)
    self.m_view = view
end

function PaoKuGameController:getView()
    return self.m_view
end

function PaoKuGameController:getSidePos(posY)
    local data = {}
    local config = self.m_mapConfig
    local winSize = self:getViewSize()
    local height = winSize.height - posY
    local x,y = self.m_view:getLeftBorderPosition()
    y = height - math.abs(y)
    local side = y / math.sin((90 - config.leftRotation) * math.pi / 180)
    local x_side = side * math.cos((90 - config.leftRotation) * math.pi / 180)
    data.leftPos = cc.p(x - x_side, posY)

    height = winSize.height - posY
    x,y = self.m_view:getRightBorderPosition()
    y = height - math.abs(y)
    side = y / math.cos(math.abs(config.rightRotation) * math.pi / 180)
    x_side = side * math.sin(math.abs(config.rightRotation) * math.pi / 180)
    data.rightPos = cc.p(x + x_side, posY)
    return data
end

function PaoKuGameController:calculateAngleFromStartToTarget(startPos, targetPos)
    -- 计算向量差
    local dx = targetPos.x - startPos.x;
    local dy = targetPos.y - startPos.y;
    
    -- 计算弧度（atan2(dy, dx)：y在前，x在后，适配Cocos坐标系）
    local radians = math.atan2(dy, dx);
    
    -- 转换为角度（弧度 × (180/π)）
    local degrees = radians * (180 / math.pi);

    -- if degrees < 0 then
    --     degrees = degrees + 360
    -- end
    
    return degrees
end

-- 地图层级

function PaoKuGameController:getUpEffectLayer()
    return self.m_view:getUpEffectLayer()
end

function PaoKuGameController:getDownEffectLayer()
    return self.m_view:getDownEffectLayer()
end

-- 飞字

function PaoKuGameController:showNumber(value, pos, isCrit, isPlayer)
    self.m_numberSystem:showNumber(value, pos, isCrit, isPlayer)
end

-- block 逻辑

function PaoKuGameController:createBlock(pos, value)
    local param = {
        startPos = pos,
        parentNode = self.m_view:getBarrierLayer(),
        value = value,
    }
    self.m_blockSystem:addBlock(1, param)
end

-- Barrel 逻辑

function PaoKuGameController:createBarrel(barrelType, pos, value, weaponLevel, soldierNumber)
    local param = {
        startPos = pos,
        parentNode = self.m_view:getBarrierLayer(),
        value = value,
        -- barrelType = barrelType,
        weaponLevel = weaponLevel,
        soldierNumber = soldierNumber,
    }
    self.m_barrelSystem:addBarrel(barrelType, param)
end

function PaoKuGameController:brokenBarrel(type, config)
    if type == PaoKuCommon.BarrelType.Weapon then
        local level = self.m_playerSystem:getWeaponLevel()
        local showAnimation = false
        if config.weaponLevel > level then
            level = config.weaponLevel
            showAnimation = true
        end
        self.m_playerSystem:setWeaponLevel(level, showAnimation)
        self.m_playerSystem:setBulletData(self:getBulletData(level))
    elseif type == PaoKuCommon.BarrelType.People then
        local soldierNumber = config.soldierNumber or 1
        self:addSoldier(soldierNumber, {
            showAppearEffect = true,
        })
    end
end

-- 系统相关

function PaoKuGameController:getEnemySystem()
    return self.m_enemySystem
end

function PaoKuGameController:getSoldierSystem()
    return self.m_playerSystem
end

function PaoKuGameController:getHpBarSystem()
    return self.m_hpSystem
end

-- 读取配置

function PaoKuGameController:getConfigByType(type)
    if not self.m_config then
        self.m_config = {}
        local xmlData = luaXmlController:getGroupByKey("luaxml_parkour_game_base")
        local config = luaXmlController:getCloneLuaXml(xmlData)
        for key, value in pairs(config) do
            local configType = tonumber(value.type)
            if not self.m_config[configType] then
                self.m_config[configType] = {}
            end
            self.m_config[configType][tonumber(value.index)] = value
        end
    end
    return self.m_config[type]
end

function PaoKuGameController:setConfig(config)
    self.m_config = {}
    for key, value in pairs(config) do
        local configType = tonumber(value.type)
        if not self.m_config[configType] then
            self.m_config[configType] = {}
        end
        self.m_config[configType][tonumber(value.index)] = value
    end

    self.m_barrelSystem:updateConfig()
    self.m_blockSystem:updateConfig()
    self.m_enemySystem:updateConfig()
    self.m_playerSystem:updateConfig()
    self.m_bulletSystem:updateConfig()

    local config = self:getConfigByType(PaoKuCommon.ConfigurationType.Map)
    if config and config[1] then
        self.m_mapConfig.bottom_y = tonumber(config[1].bottom_y)
        self.m_mapConfig.collisionStartDistance = tonumber(config[1].collisionStartDistance)
    end
end

function PaoKuGameController:loadResource()
    local resArr = {
        "PaoKuGame_face",
        "Shitouren",
        "Shitouren2",
        "Banrenma",
        "Banrenma2",
        "Yeren",
        "Bullet",
        "PaoKuMoster_1",
        "BlueSoldier"
    }

    local resConfig = CCCommonUtilsForLua:getPropByIdGroup("parkour_game", "parkour_game", "k1")
    local arr = string.split(resConfig, ";")
    for _, res in ipairs(arr) do
        if not string.isNilOrEmpty(res) then
            table.insert(resArr, res)
        end
    end

    local function localLocalRes(res)
        local path = "Paoku/"..res..".plist"
        cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
    end
    
    for _, res in ipairs(resArr) do
        if DynamicResourceController2:call("checkDynamicResource", "Paoku_face") and false then
            local bLoad = CCLoadSprite:call("loadDynamicResourceByName", res)
            if not bLoad then
                localLocalRes(res)
            end
        else
            localLocalRes(res)
        end
    end
end

function PaoKuGameController:getSizeWithStr(str)
    local vec = string.split(str, ",")
    if #vec == 2 then
        return cc.size(tonumber(vec[1]), tonumber(vec[2]))
    end
    return cc.size(0, 0)
end

function PaoKuGameController:getCcpWithStr(str)
    local vec = string.split(str, ",")
    if #vec == 2 then
        return cc.p(tonumber(vec[1]), tonumber(vec[2]))
    end
    return cc.p(0, 0)
end

--- 敌人移动新逻辑------------------------------

function PaoKuGameController:addNewEnemyLine()
    self.m_enemySystem:addNewEnemyLine()
end

function PaoKuGameController:getPlayerCenter()
    return self.m_playerSystem:getSoldierCenterPos().x
end

--- 读取关卡数据------------------------------

function PaoKuGameController:getFileData(fileName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. fileName .. ".json"
    if cc.FileUtils:getInstance():isFileExist(rootPath) then
        local levelStr = cc.FileUtils:getInstance():getStringFromFile(rootPath)
        return levelStr
    else
        local json = "lua_static/paokuFile/"..fileName..".json"
        if cc.FileUtils:getInstance():isFileExist(json) then
            local levelStr = cc.FileUtils:getInstance():getStringFromFile(json)
            return levelStr
        end
    end
end

function PaoKuGameController:getJsonDataAndTotalNum(fileName)
    local levelStr = self:getFileData(fileName)
    local enemyArray = utils.jsonDecode(levelStr)
    local total = 0
    for index, value in ipairs(enemyArray) do
        for index2, value2 in pairs(PaoKuCommon.LevelItemPosType) do
            local temp = value[index2]
            if temp then
                if PaoKuCommon.LevelItemType[temp.type] == PaoKuCommon.LevelItemType.Enemy then
                    total = total + temp.enemyNumber
                end
            end
        end
    end
    self.m_enemyArray = enemyArray
    self.m_enemyTotal = total
    -- 敌方预加载改到 PaoKuGameView:showGuideView 弹出引导后再 scheduleEnemyPreload
    -- soldier / bullet 仍在此处预热（与引导并行，不阻塞首屏）
    self.m_playerSystem:schedule()
    self.m_bulletSystem:schedule()
end

--- 引导界面显示后再调：按关卡敌人总数分 tick 预填 enemy 对象池。
function PaoKuGameController:scheduleEnemyPreload()
    local total = self.m_enemyTotal or 0
    if not self.m_enemySystem then
        return
    end
    if total <= 0 then
        self:addEnemyCachOver()
        return
    end
    self.m_enemySystem:schedule(total)
end

function PaoKuGameController:getViewSize()
    if not self.m_view then
        return cc.Director:getInstance():getIFWinSize()
    end
    if CCCommonUtilsForLua:isPad() then
        return self.m_view:getContentSize()
    end
    return cc.Director:getInstance():getIFWinSize()
end

return PaoKuGameController
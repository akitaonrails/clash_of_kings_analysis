local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuLevelCtrl = class("PaoKuLevelCtrl")

function PaoKuLevelCtrl:create(config, ctrl, view)
    local enemy = PaoKuLevelCtrl.new()
    enemy:init(config, ctrl, view)
    return enemy
end

function PaoKuLevelCtrl:init(config, ctrl, view)
    self.m_ctrl = ctrl
    self.m_start = false
end

function PaoKuLevelCtrl:startWithLevel(level)
    local levelPath = string.format("dresource/PaoKuWaveData_%d.json", level)
    local levelStr = cc.FileUtils:getInstance():getStringFromFile(levelPath)
    self:start(levelStr)
end

function PaoKuLevelCtrl:startWithFileName(fileName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. fileName .. ".json"
    if cc.FileUtils:getInstance():isFileExist(rootPath) and false then
        local levelStr = cc.FileUtils:getInstance():getStringFromFile(rootPath)
        self:start(levelStr)
    else
        local json = "Spine/Paoku/"..fileName..".json"
        if cc.FileUtils:getInstance():isFileExist(json) then
            local levelStr = cc.FileUtils:getInstance():getStringFromFile(json)
            self:start(levelStr)
            return
        end
    end
end

function PaoKuLevelCtrl:start(levelStr, configStr)
    self.m_start = true
    self.m_index = 1
    self.m_t = 0
    self.m_total = 0

    self.m_enemyArray = utils.jsonDecode(levelStr)
    if self.m_enemyArray[1] then
        if self.m_enemyArray[1].playerNum then
            self.m_initPlayerNum = tonumber(self.m_enemyArray[1].playerNum)
        end
        if self.m_enemyArray[1].weaponLevel then
            self.m_initWeaponLevel = tonumber(self.m_enemyArray[1].weaponLevel)
        end
    end

    if configStr and configStr ~= "" then
        self.m_configStr = utils.jsonDecode(configStr)
        self.m_ctrl:setConfig(self.m_configStr)
    end

    for index, value in ipairs(self.m_enemyArray) do
        for index2, value2 in pairs(PaoKuCommon.LevelItemPosType) do
            local temp = value[index2]
            if temp then
                if PaoKuCommon.LevelItemType[temp.type] == PaoKuCommon.LevelItemType.Enemy then
                    self.m_total = self.m_total + temp.enemyNumber
                end
            end
        end
    end
    self.m_current = self.m_total
end

function PaoKuLevelCtrl:startWithJsonData(enemyArray, total, configStr)
    self.m_start = true
    self.m_index = 1
    self.m_t = 0
    self.m_enemyArray = enemyArray
    self.m_total = total

    if self.m_enemyArray[1] then
        if self.m_enemyArray[1].playerNum then
            self.m_initPlayerNum = tonumber(self.m_enemyArray[1].playerNum)
        end
        if self.m_enemyArray[1].weaponLevel then
            self.m_initWeaponLevel = tonumber(self.m_enemyArray[1].weaponLevel)
        end
    end

    if configStr and configStr ~= "" then
        self.m_configStr = utils.jsonDecode(configStr)
        self.m_ctrl:setConfig(self.m_configStr)
    end

    self.m_current = self.m_total
end

function PaoKuLevelCtrl:getInitPlayerNum()
    return self.m_initPlayerNum and self.m_initPlayerNum or 1
end

function PaoKuLevelCtrl:getInitWeaponLevel()
    return self.m_initWeaponLevel and self.m_initWeaponLevel or 1
end

function PaoKuLevelCtrl:update(dt)
    if not self.m_start then
        return
    end
    self.m_t = self.m_t + dt
    if self.m_index <= #self.m_enemyArray then
        local config = self.m_enemyArray[self.m_index]
        if config.posY and config.posY ~= -1 then
            self:createEnemys(config)
            self.m_index = self.m_index + 1
        elseif self.m_t >= config.time then
            self.m_t = 0
            self:createEnemys(config)
            self.m_index = self.m_index + 1
        end
    end
end

function PaoKuLevelCtrl:createEnemys(config)
    for index, value in pairs(PaoKuCommon.LevelItemPosType) do
        local temp = config[index]
        if temp then
            local posY = config.posY ~= -1 and tonumber(config.posY) or nil
            local pos, width = self:getStartPos(index, posY, PaoKuCommon.LevelItemType[temp.type])
            if PaoKuCommon.LevelItemType[temp.type] == PaoKuCommon.LevelItemType.Enemy then
                self.m_ctrl:createEnemyWithFormation(
                    {pos=pos, width=width}, 
                    temp.enemyType, 
                    temp.enemyFormation, 
                    temp,
                    config.index,
                    value
                )
            elseif PaoKuCommon.LevelItemType[temp.type] == PaoKuCommon.LevelItemType.Barrel then
                self.m_ctrl:createBarrel(
                    PaoKuCommon.BarrelType[temp.barrelType], 
                    pos, 
                    temp.number,
                    temp.weaponIndex,
                    temp.soldierNumber
                )
            elseif PaoKuCommon.LevelItemType[temp.type] == PaoKuCommon.LevelItemType.Block then
                self.m_ctrl:createBlock(pos, -math.abs(temp.number))
            end
        end
    end
    self.m_ctrl:addNewEnemyLine()
end

function PaoKuLevelCtrl:getStartPos(type, posY, itemType)
    local mapConfig = self.m_ctrl:getMapConfig()
    local temp = self.m_ctrl:getSidePos(mapConfig.enemyBirthPos.y)
    local leftPos = temp.leftPos
    local targetY = leftPos.y
    if posY then
        targetY = (temp.leftPos.y - mapConfig.bottom_y) * posY + mapConfig.bottom_y       
    end

    -- 根据最终的targetY获取左右边界
    local temp = self.m_ctrl:getSidePos(targetY)
    local leftPos = temp.leftPos
    local rightPos = temp.rightPos
    
    -- 计算水平位置
    local width = rightPos.x - leftPos.x
    local array = {1/7, 1/2, 6/7}
    if itemType ~= PaoKuCommon.LevelItemType.Enemy  then
        array = {1/8, 1/2, 7/8}
    end
    local x = leftPos.x + width * array[PaoKuCommon.LevelItemPosType[type]]
    
    return cc.p(x, targetY), width / #array
end

function PaoKuLevelCtrl:updateNum(num)
    self.m_current = self.m_current - num
end

function PaoKuLevelCtrl:getNum()
    return self.m_current, self.m_total
end

function PaoKuLevelCtrl:checkOver()
    return self.m_current <= 0
end

return PaoKuLevelCtrl
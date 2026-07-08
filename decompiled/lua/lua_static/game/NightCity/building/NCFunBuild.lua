-- @Author: yanwei
-- @Date: 2021-05-13 15:53:47
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-13 15:53:47
-- 永夜城功能建筑
local NightCityScene = require('game.NightCity.NightCityScene')
local NCFunBuild = class('NCFunBuild', cc.Node)

function NCFunBuild:ctor(buildingKey)
    self.m_buildingKey = buildingKey
    self:initBuild(buildingKey)
end

function NCFunBuild:initBuild(buildingKey)
    -- buildingKey id*1000+pos;
    self.m_buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    local ccbPath = 'NCFunBuild'
    local pic = 'pic450000_2'
    if self.m_buildInfo then
        ccbPath = string.format('NCFunBuild_%d', tonumber(buildingKey)/1000)
        pic = self.m_buildInfo:getProperty('pic')
        local resType = GlobalData:call("shared"):getProperty("contryResType")
        pic = pic..'_'..resType..'.png'
    end
    CCBLoadFile(ccbPath, self)
    self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
    registerNodeEventHandler(self)
    self.m_nightCityScene = NightCityScene:getInstance()
    self:setUnselect()

    self.upEffectNode = cc.Node:create()
    self:addChild(self.upEffectNode)

    self:checkBuildRes()
    self:updateBuildItem()
    self:checkBuildItem()
    self:checkBuildUnlock()
    self:checkUpdateIcon()
end

function NCFunBuild:onEnterFrame(dt)
    if self.m_buildState then
        self.m_buildState:onEnterFrame(dt)
    end
end

function NCFunBuild:checkBuildRes()
    self.m_resOk = true

    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Silver, buildInfo:getProperty("silver_need")) == false
        or CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Wood, buildInfo:getProperty("wood_need")) == false
        or CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Food, buildInfo:getProperty("food_need")) == false
        or CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Stone, buildInfo:getProperty("stone_need")) == false
        or CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Iron, buildInfo:getProperty("iron_need")) == false then
        self.m_resOk = false
    end
end

function NCFunBuild:checkBuildItem()
    self.m_itemOk = true

    for _, item in ipairs(self.toolItems) do
        local info = ToolController:call("getToolInfoForLua", atoi(item[1]))
        if info and atoi(item[2]) > info:call("getCNT") then
            self.m_itemOk = false
            break
        end
    end
end

function NCFunBuild:updateBuildItem()
    self.toolItems = {}
    
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    local tool_need = buildInfo:getProperty("tool_need")
    if not string.isNilOrEmpty(tool_need) then
        local toolItems = splitString(tool_need, "|")
        for i = 1, #toolItems do
            local item = splitString(toolItems[i], ";")
            if #item == 2 then
                table.insert(self.toolItems, item)
            end
        end
    end
end

function NCFunBuild:checkBuildUnlock(buildingKey)
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    self.m_buildUnlock = buildInfo:call("isUnLock")

    if buildingKey == self.m_buildingKey then
        self:updateBuildItem()
        self:checkBuildItem()
        self:checkUpdateIcon()
    end
end

function NCFunBuild:checkUpdateIcon()
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    local maxLv = buildInfo:getProperty("maxLv")
    local level = buildInfo:getProperty("level")
    if maxLv <= level then 
        self.m_arrSpr:setVisible(false)
        return 
    end
    
    local state = buildInfo:getProperty("state")
    if state == FUN_BUILD_NORMAL and self.m_buildUnlock then
        self.m_arrSpr:setVisible(self.m_resOk and self.m_itemOk)
    else
        self.m_arrSpr:setVisible(false)
    end
end

function NCFunBuild:updateView()
    -- 更新建筑信息
    self.m_arrStar:setVisible(false)

    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    local lv = buildInfo:getProperty('level')
    if lv > 30 then
        lv = buildInfo:getProperty('starNum')
        self.m_arrStar:setVisible(true)
    end
    self.m_buildLV:setString(lv)
end

function NCFunBuild:setSelect()
    -- 选中
    self.m_spr:setOpacity(255)
end

function NCFunBuild:setUnselect()
    -- 取消选中
    self.m_spr:setOpacity(0)
end

function NCFunBuild:playShadow()
    self:setUnselect()
    local fadeIn = cc.FadeIn:create(0.5)
    local fadeOut = cc.FadeOut:create(0.5)
    
    local seq = cc.Sequence:create(fadeIn, fadeOut)
    if self.m_spr then
        self.m_spr:runAction(CCRepeatForever:create(seq))
    end
end

function NCFunBuild:stopShadow()
    if self.m_spr then
        self.m_spr:stopAllActions()
    end
    self:setUnselect()
end

function NCFunBuild:getMainSize()
    -- 建筑真正的size
    return self.m_mainNode:getContentSize()
end

function NCFunBuild:addFunBuildLV()
    -- 建筑等级
    if not self.m_buildLV then
        self.m_buildLV = cc.LabelBMFont:create("1", "Arial_Bold.fnt")
        self.m_buildLV:setScale(0.6)
        self.m_buildLV:setAnchorPoint(ccp(0.5,0.5))
        self.m_buildLV:setColor(cc.c3b(255, 255, 0))
        self.m_buildLV:setSkewY(22.5)
        local parent = self.m_nightCityScene:getBuildNameBgLayer()
        parent:addChild(self.m_buildLV)
        local px1,py1 = self:getParent():getPosition()
        local px2,py2 = self.m_lvNode:getPosition()
        self.m_buildLV:setPosition(ccp(px1 + px2, py1 + py2))
    end
end

function NCFunBuild:addFunBuildName()
    -- 建筑名字
    if self.m_buildName then
        self.m_buildName:removeFromParent()
        self.m_buildName = nil
    end
    local name = self.m_buildInfo:getProperty('name')

    local NCFunBuildName = Drequire('game.NightCity.building.NCFunBuildName')
    self.m_buildName = NCFunBuildName:create(getLang(name))
    local parent = self.m_nightCityScene:getBuildNameBgLayer()
    parent:addChild(self.m_buildName)

    local x, y = self:getParent():getPosition()
    local size = self:getMainSize()
    self.m_buildName:setPosition(x, y + size.height / 2 + 88)
end

function NCFunBuild:showName(show)
    if self.m_buildName then
        self.m_buildName:setVisible(show)
    end
end

function NCFunBuild:addFunBuildState()
    -- 建筑状态
    self:removeFunBuildState()
    self.m_buildState = NCFunBuildController:getInstance():createBuildState(self.m_buildingKey, self)
    local parent = self.m_nightCityScene:getBuildStateLayer()
    parent:addChild(self.m_buildState)
    self.m_buildState:setPosition(self:getParent():getPosition())
end

function NCFunBuild:removeFunBuildState()
    if self.m_buildState then
        self.m_buildState:removeFromParent()
        self.m_buildState = nil
    end
end

function NCFunBuild:onTouchBegan(x, y)
    -- 判断点击
    if isTouchInside(self.m_touchNode, x, y) then
        return true
    end
end

function NCFunBuild:onTouchMoved(x, y)
end

function NCFunBuild:onTouchEnded(x, y)
    -- 判断点击
    if isTouchInside(self.m_touchNode, x, y) then
        if self.m_buildState and self.m_buildState:isCanClick() then
            self.m_buildState:onClickState()
            return
        end
        
        self:onClickSelf()
    end
end

function NCFunBuild:onClickSelf()
    self:playShadow()
    NightCityController:getInstance():trigger(NightCityEvents.TouchEndBuild, ccp(self:getParent():getPosition()), self.m_buildingKey)
end

function NCFunBuild:onShowBuildState(paras)
    -- 建筑状态变化
    local buildingKeyObj = tolua.cast(paras, "CCInteger")
    local buildingKey = buildingKeyObj:getValue()
    if buildingKey ~= self.m_buildingKey then
        return
    end
    if not self.m_buildState then
        return
    end
end

function NCFunBuild:onEnter()
    -- registerScriptObserver(self, self.onShowBuildState, MSG_SHOW_TIME_BAR)
    self:addFunBuildLV()
    self:addFunBuildName()
    self:addFunBuildState()
    self:updateView()
end

function NCFunBuild:onExit()
    -- unregisterScriptObserver(self, MSG_SHOW_TIME_BAR)
end

function NCFunBuild:onPlayUpEnd()
    self:updateView()
    -- self:removeFunBuildState()
    self:addUpEffect()

    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    local name = buildInfo:getProperty('name')
    local level = buildInfo:getProperty('level')

    local para1 = getLang(name)
    local para2 = string.join("", " Lv", level, " ")

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("137480", para1, para2), 2, 0, true)

    local function callback() self:onStopUpEffect() end
    performWithDelay(self, callback, 0.6)
end

function NCFunBuild:addUpEffect()
    for i = 1, 9 do
        local path = string.format("%s%d", "CollectionOut_", i)
        local particle = ParticleController:call("createParticle", path)
        particle:setPosition(0, 0)
        self.upEffectNode:addChild(particle)
    end
end

function NCFunBuild:onStopUpEffect()
    self.upEffectNode:removeAllChildren()

    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if not buildInfo then return end

    local addPower = 0
    local level = buildInfo:getProperty("level")
    local starNum = buildInfo:getProperty("starNum")
    local starRate = buildInfo:getProperty("starRate")

    if level <= 30 and starNum == 0 and starRate == 0 then
        local mapPower = buildInfo:getProperty("mapPower")
        addPower = mapPower[level]
    else
        addPower = buildInfo:call("getStarPower", starNum, starRate)
    end

    UIComponent:call("showFlyCBView", buildInfo:getProperty("oldExp"), addPower)

    local function callback() self:onPlayBall() end 
    performWithDelay(self, callback, 1)
end

function NCFunBuild:onPlayBall()
    CCSafeNotificationCenter:postNotification("msg_flyball_effect", CCInteger:create(self.m_buildingKey))
end

function NCFunBuild:onCleanUp()
    -- 销毁建筑管理的节点
end

return NCFunBuild
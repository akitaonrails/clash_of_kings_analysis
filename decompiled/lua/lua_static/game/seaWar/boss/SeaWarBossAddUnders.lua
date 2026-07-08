local SeaWarBossAddUnders = class("SeaWarBossAddUnders", cc.Layer)

local ShowAttackTimes = 4 --boss攻击动画播放4次

function SeaWarBossAddUnders:create(cityInfo, index, luaType)
    local node = SeaWarBossAddUnders.new()
    Drequire("game.seaWar.boss.SeaWarBossAddUnders_ui"):create(node, 0)
    if node:initNode(cityInfo, index, luaType) then return node end
end

function SeaWarBossAddUnders:initNode(cityInfo, index, luaType)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    local luaMap = cityInfo:call("getLuaMap")
    self.swCtrl:setPointLuaMap(index, luaMap)
    self.luaMap = luaMap
    self.cityIndex = index
    self.ui.m_stateNode:setVisible(luaType == WorldCityType.SA_KVK_BOSS)
    -- local aniStr = atoi(self.luaMap.hp) == 0 and "sw" or "dj"
    local aniStr = "dj"
    local isLoop = true

    self.attackCount = 0
    local wpath = cc.FileUtils:getInstance():getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", luaMap.id, "monster_update") .. ".json"
    local atlas = dpath .. CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", luaMap.id, "atlas") .. ".atlas"
   
    if cc.FileUtils:getInstance():isFileExist(json) == false
        or cc.FileUtils:getInstance():isFileExist(atlas) == false then
        json = "Spine/World/rm.json"
        atlas = "World/World_3.atlas"
    end
    self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if self.animationObj then 
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, aniStr, isLoop)

        --显示6次攻击动画
        local function CallBack(event)
            if event.animation == "gj" and event.type == "complete" then
                self.attackCount = self.attackCount + 1
                if self.attackCount == ShowAttackTimes then
                    self.attackCount = 0
                    self.animationObj:setAnimation(0, aniStr, true)
                end
            end
        end
        self.animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
        self.animationObj:setScale(1.5)
        self:addChild(self.animationObj)
    end

    self.bossName = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", luaMap.id, "name")
    self.ui.m_nameTxt:setString(getLang(self.bossName))

    --boss信息节点层级修改
    local batchNode = WorldMapView:call("getUnBatchLabelNode")
    if batchNode then
        local pos = cityInfo:call("GetPositionInMap") 
        self.ui.m_nameNode:retain()
        self.ui.m_nameNode:removeFromParent()
        self.ui.m_nameNode:setPosition(pos.x, pos.y + 18)
        batchNode:addChild(self.ui.m_nameNode)
        self.ui.m_nameNode:release()
    end

    self:onEnterFrame()
    return true
end

function SeaWarBossAddUnders:setBossStatus()
    if self.state ~= 1 then
        if not self.sprProtect then
            if CCCommonUtilsForLua:isFunOpenByKey("rainbow_cover") then
                self.sprProtect = CCLoadSprite:createSprite("protect.png")
            else
                self.sprProtect = CCLoadSprite:createSprite("ek_protect.png")
            end
            if self.sprProtect then
                self:addChild(self.sprProtect)
                self.sprProtect:setPositionY(430)
            end
        else
            self.sprProtect:setVisible(true)
        end
    else
        if self.sprProtect then
            self.sprProtect:setVisible(false)
        end
    end
    
    self.ui.m_attackBar:setVisible(true)
    local percent = atoi(self.luaMap.hp) / atoi(self.luaMap.maxHp)
    percent = percent > 1 and 1 or percent
    self.ui.m_processTxt:setString(string.format("%.2f%%", percent*100))
    self.ui.m_attackBar:setScaleX(percent)

    if self.isWeak then
        local str = string.format("%s(%s)", getLang(self.bossName), getLang("623016"))
        self.ui.m_nameTxt:setString(str)
    else
        self.ui.m_nameTxt:setString(getLang(self.bossName))
    end

    self.ui.m_nodeCd:setVisible(false)

    if atoi(self.luaMap.st) > 0 
    and atoi(self.luaMap.et) > 0 then
        local now = GlobalData:call("getTimeStamp")
        if now < atoi(self.luaMap.st) then
            self.ui.m_nodeCd:setVisible(true)
            self.ui.m_lblCd:setString(getLang("105804", CC_SECTOA(atoi(self.luaMap.st) - now)))
        elseif now < atoi(self.luaMap.et) then
            self.ui.m_nodeCd:setVisible(true)
            self.ui.m_lblCd:setString(getLang("105805", CC_SECTOA(atoi(self.luaMap.et) - now)))
        end
    end
end

function SeaWarBossAddUnders:onEnterFrame()
    local now = GlobalData:call("getTimeStamp")
    self.isWeak = false
    if now < atoi(self.luaMap.st) then
        self.state = 0 -- 未开始
    elseif now >= atoi(self.luaMap.et) then
        self.state = 2 -- 已结束
    else
        if atoi(self.luaMap.hp) <=0 then
            self.state = 2 -- 已结束
        else
            self.state = 1 -- 可以攻击
        end
        
        if now < atoi(self.luaMap.wet) then
            self.isWeak = true -- 虚弱状态
        end
    end
    self:setBossStatus()
end

function SeaWarBossAddUnders:updateBoss(param)
    local data = dictToLuaTable(param)
    if atoi(data.index) == self.cityIndex then 
        if data.st then self.luaMap.st = data.st end
        if data.et then self.luaMap.et = data.et end
        if data.hp then self.luaMap.hp = data.hp end
        if data.wet then self.luaMap.wet = data.wet end
        if data.wea then self.luaMap.wea = data.wea end
        self.swCtrl:setPointLuaMap(self.cityIndex, self.luaMap)
        self:onEnterFrame()
    end
end

function SeaWarBossAddUnders:onEnter()
    registerScriptObserver(self, self.updateBoss, "SeaWarBossChange")
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

function SeaWarBossAddUnders:onExit()
    unregisterScriptObserver(self, "SeaWarBossChange")
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function addSeaWarBossUnders( index )
	local world = WorldMapView:call("instance")
    if world == nil then return end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if cityInfo == nil then return end
    local luaType = cityInfo:getProperty("luaType")
    if  luaType~= WorldCityType.SA_KVK_BOSS 
    and luaType ~= WorldCityType.SA_PVE_BOSS then 
        return 
    end

    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = SeaWarBossAddUnders:create(cityInfo, index, luaType)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return SeaWarBossAddUnders
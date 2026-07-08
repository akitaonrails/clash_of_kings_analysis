local WorldBossAddUnders = class("WorldBossAddUnders", cc.Layer)

local BossState = 
{
    Sleep = 0, --休眠中
    Attack = 1, --战斗中
}

local WeakC3B = cc.c3b(255, 35, 35)
local SleepC3B = cc.c3b(255, 255, 255)
local ShowAttackTimes = 4 --boss攻击动画播放4次

function WorldBossAddUnders:create(cityInfo, index)
    local node = WorldBossAddUnders.new()
    Drequire("game.NationalWar.WorldBoss.WorldBossAddUnders_ui"):create(node, 0)
    if node:initNode(cityInfo, index) then return node end
end

function WorldBossAddUnders:initNode(cityInfo, index)
    local luaMap = cityInfo:call("getLuaMap")
    self.luaMap = luaMap
    self.cityIndex = index
    self.attackCount = 0
    local wpath = cc.FileUtils:getInstance():getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", luaMap.id, "monster_update") .. ".json"
    local atlas = dpath .. CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", luaMap.id, "atlasName") .. ".atlas"
    -- local json = dpath .. "worldboss_santoulong" .. ".json"
    -- local atlas = dpath .. "worldboss_santoulong" .. ".atlas"
    Dprint("json, atlas", json, atlas)
    if cc.FileUtils:getInstance():isFileExist(json) == false
        or cc.FileUtils:getInstance():isFileExist(atlas) == false then
        json = "Spine/World/rm.json"
        atlas = "World/World_3.atlas"
    end
    self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if self.animationObj then 
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, "dj", true)

        --显示6次攻击动画
        local function CallBack(event)
            if event.animation == "gj" and event.type == "complete" then
                self.attackCount = self.attackCount + 1
                if self.attackCount == ShowAttackTimes then
                    self.attackCount = 0
                    self.animationObj:setAnimation(0, "dj", true)
                end
            end
        end
        self.animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
        self.animationObj:setScale(1.5)
        self:addChild(self.animationObj)
    end

    local lv = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", luaMap.id, "level")
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", luaMap.id, "name")
    self.ui.m_lvTxt:setString(lv)
    self.ui.m_nameTxt:setString(getLang(name))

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

function WorldBossAddUnders:attack(param)
    local data = dictToLuaTable(param)

    if atoi(data.index) == self.cityIndex then 
        if data.state then self.luaMap.state = data.state end
        if data.stateEndtime then self.luaMap.stateEndtime = data.stateEndtime end
        if data.weakEndTime then self.luaMap.weakEndTime = data.weakEndTime end
        if data.attackTimes then self.luaMap.attackTimes = data.attackTimes end
        self:onEnterFrame()
    end
end

function WorldBossAddUnders:attackByMarchWinPush(param)
    local intObj = tolua.cast(param, "CCInteger")
    if intObj and param then
        local index = intObj:getValue()
        if index == self.cityIndex then 
            if self.animationObj then
                self.attackCount = 0
                self.animationObj:setAnimation(0, "gj", true)
            end
        end
    end
end

function WorldBossAddUnders:onEnterFrame()
    local now = GlobalData:call("getTimeStamp")
    if atoi(self.luaMap.state) == BossState.Sleep then
        self.ui.m_stateNode:setVisible(true)

        local remain = atoi(self.luaMap.stateEndtime) - now
        remain = remain < 0 and 0 or remain
        self.ui.m_timeTxt:setString(format_time(remain))
        self.ui.m_timeTxt:setColor(SleepC3B)
        self.ui.m_weakBar:setVisible(false)
        self.ui.m_attackBar:setVisible(false)
    elseif atoi(self.luaMap.state) == BossState.Attack then
        if atoi(self.luaMap.weakEndTime) > now then
            self.ui.m_weakBar:setVisible(true)
            self.ui.m_attackBar:setVisible(false)
            self.ui.m_timeTxt:setColor(WeakC3B)

            local remain = atoi(self.luaMap.weakEndTime) - now
            local percent = remain / atoi(self.luaMap.weakDuration)
            percent = percent > 1 and 1 or percent
            self.ui.m_weakBar:setScaleX(percent)
            self.ui.m_timeTxt:setString(format_time(remain))
        else
            self.ui.m_weakBar:setVisible(false)
            self.ui.m_attackBar:setVisible(true)
            self.ui.m_timeTxt:setColor(SleepC3B)
            self.ui.m_timeTxt:setString(self.luaMap.attackTimes .. "/" .. self.luaMap.attackWeakTimes)

            local percent = atoi(self.luaMap.attackTimes) / atoi(self.luaMap.attackWeakTimes)
            percent = percent > 1 and 1 or percent
            self.ui.m_attackBar:setScaleX(percent)
        end
        self.ui.m_stateNode:setVisible(true)
    else
        self.ui.m_stateNode:setVisible(false)
    end
end

function WorldBossAddUnders:onEnter()
    registerScriptObserver(self, self.attack, "WorldBossStateChange")
    registerScriptObserver(self, self.attackByMarchWinPush, "WorldBossMarchWinPush")
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

function WorldBossAddUnders:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "WorldBossStateChange")
    unregisterScriptObserver(self, "WorldBossMarchWinPush")
end

function addWorldBossUnders( index )
	local world = WorldMapView:call("instance")
    if world == nil then return end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if cityInfo == nil then return end
    if cityInfo:getProperty("luaType") ~= WorldCityType.nationalwar_boss then 
        return 
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = WorldBossAddUnders:create(cityInfo, index)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return WorldBossAddUnders
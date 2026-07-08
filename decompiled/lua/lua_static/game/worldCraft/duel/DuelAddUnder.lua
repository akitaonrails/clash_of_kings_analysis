local DuelAddUnder = class("DuelAddUnder", cc.Layer)

function DuelAddUnder:ctor(cityInfo, luaMap, cityIndex)
    self.luaMap = luaMap

    self.apply = (self.luaMap.apply == "1")
    -- 开启时间
    self.openTime = atoi(self.luaMap.st) / 1000
    -- 报名结束时间
    self.applyEndTime = atoi(self.luaMap.t2) / 1000
    -- 选人结束时间
    self.selectEndTime = atoi(self.luaMap.t3) / 1000
    -- 战斗结束时间(配兵结束时间)
    self.endTime = atoi(self.luaMap.et) / 1000

    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()

    -- CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_building")
    
    local build = self.ctrl:getBuildConfig(cityIndex)
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(build.icon .. ".png")
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        local position = splitString(build.iconPos, "|")
        icon:setPosition(atoi(position[1]), atoi(position[2]))

        local scale = 1
        if position[3] then scale = atoi(position[3]) end
        icon:setScale(scale)
        
        self:addChild(icon)
    else
        local icon = CCLoadSprite:call("createSprite", "dragon_b130.png")
        icon:setPositionY(68)
        self:addChild(icon)
    end

    registerNodeEventHandler(self)

    self.timeBg = CCLoadSprite:call("createSprite", "name_bg.png")
    self.timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
   
    self.unBatchNode = cc.Node:create()
    self.unBatchNode:addChild(self.timeBg)
    self.unBatchNode:addChild(self.timeLabel)
    
    self.againstNode = Drequire("game.worldCraft.duel.AgainistNode"):create(self.luaMap.ready)
    self.againstNode:setPositionY(_tile_height * 1.5)
    self.unBatchNode:addChild(self.againstNode)

    --boss信息节点层级修改
    local batchNode = WorldMapView:call("getUnBatchLabelNode")
    if batchNode then
        local pos = cityInfo:call("GetPositionInMap") 
        self.unBatchNode:setPosition(ccp(pos.x, pos.y))
        batchNode:addChild(self.unBatchNode)
    end
end

function DuelAddUnder:onEnterFrame()
    self.againstNode:setVisible(false)

    local now = GlobalData:call("getTimeStamp")
    if now < self.openTime then
        self.timeLabel:setString(getLang("45000230"))
    elseif self.openTime <= now and now < self.applyEndTime then
        local remain = self.applyEndTime - now
        self.timeLabel:setString(getLang("45000216", format_time(remain)))
    elseif self.applyEndTime <= now and now < self.selectEndTime then
        local remain = self.selectEndTime - now
        self.timeLabel:setString(getLang("45000221", format_time(remain)))
    elseif self.selectEndTime <= now and now < self.endTime then
        local remain = self.endTime - now
        self.againstNode:setVisible(true)
        self.timeLabel:setString(getLang("45000231", format_time(remain)))
    else
        self.timeLabel:setString(getLang("45000230"))
    end
end

function DuelAddUnder:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

function DuelAddUnder:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function addDuelUnder( index )
	local world = WorldMapView:call("instance")
    if nil == world then return end

    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then return end
    
    if cityInfo:getProperty("luaType") ~= WorldCityType.craft_duel then return end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = DuelAddUnder.new(cityInfo, luaMap, index)
    under:setTag(index)
    under:setPosition(ccp(pos.x, pos.y))
    ret:addObject(under)
    ret:addObject(under.unBatchNode)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret
end

return DuelAddUnder
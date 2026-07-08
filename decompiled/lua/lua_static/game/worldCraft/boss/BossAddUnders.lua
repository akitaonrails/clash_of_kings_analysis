local BossAddUnders = class("BossAddUnders", cc.Layer)

local ShowAttackTimes = 4

function BossAddUnders:create(cityInfo, index)
    local node = BossAddUnders.new(cityInfo, index)
    if node:initNode() then return node end
end

function BossAddUnders:ctor(cityInfo, index)
    self.cityInfo = cityInfo
    self.cityIndex = index
    self.attackCount = 0
    self.luaMap = cityInfo:call("getLuaMap")
end

function BossAddUnders:initNode(cityInfo, index)
    self:initIdleSkeletonNode()
    self.nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        
    self.unBatchNode = cc.Node:create()
    local bossMiniNode = Drequire("game.worldCraft.boss.MiniNode").new(self.luaMap)
    bossMiniNode:setPositionY(_tile_height)
    bossMiniNode:setScale(1.4)
    self.unBatchNode:addChild(bossMiniNode)
    
    --boss信息节点层级修改
    local batchNode = WorldMapView:call("getUnBatchLabelNode")
    if batchNode then
        local pos = self.cityInfo:call("GetPositionInMap") 
        self.unBatchNode:setPosition(ccp(pos.x, pos.y))
        batchNode:addChild(self.unBatchNode)
    end
    
    self:onEnterFrame()
    registerNodeEventHandler(self)

    return true
end

function BossAddUnders:initIdleSkeletonNode()
    local monster_update = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.luaMap.id, "monster_update")
    local jsonArr = string.split(monster_update, "|")

    local atlasName = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.luaMap.id, "atlasName")
    local atlasArr = string.split(atlasName, "|")

    if self.idleAnimArr then
        for index, value in ipairs(self.idleAnimArr) do
            value:removeFromParent()
        end
    end

    -- 待机动画
    self.idleAnimArr = {}
    local tempJsons = string.split(jsonArr[1], ";")
    local tempAtlas = string.split(atlasArr[1], ";")
    for index, jsonStr in ipairs(tempJsons) do
        local wpath = cc.FileUtils:getInstance():getWritablePath()
        local dpath = wpath .. "dresource/"
        local json = dpath .. jsonStr .. ".json"
        local atlas = dpath .. tempAtlas[index] .. ".atlas"

        if cc.FileUtils:getInstance():isFileExist(json) == false
            or cc.FileUtils:getInstance():isFileExist(atlas) == false then
            json = "Spine/World/rm.json"
            atlas = "World/World_3.atlas"
        end
        
        self.idleAnimArr[index] = IFSkeletonAnimation:call("create", json, atlas)
        if self.idleAnimArr[index] then 
            self.idleAnimArr[index]:setToSetupPose()
            self.idleAnimArr[index]:setAnimation(0, "dj", true)
            self.idleAnimArr[index]:setScale(1)
            self:addChild(self.idleAnimArr[index])
        end
    end
end

function BossAddUnders:initAttackSkeletonNode()
    local monster_update = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.luaMap.id, "monster_update")
    local jsonArr = string.split(monster_update, "|")

    local atlasName = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.luaMap.id, "atlasName")
    local atlasArr = string.split(atlasName, "|")

    if self.attackAnimArr then
        for index, value in ipairs(self.attackAnimArr) do
            value:removeFromParent()
        end
    end

    -- 攻击动画
    self.attackAnimArr = {}
    local tempJsons = string.split(jsonArr[2], ";")
    local tempAtlas = string.split(atlasArr[2], ";")
    for index, jsonStr in ipairs(tempJsons) do
        local wpath = cc.FileUtils:getInstance():getWritablePath()
        local dpath = wpath .. "dresource/"
        local json = dpath .. jsonStr .. ".json"
        local atlas = dpath .. tempAtlas[index] .. ".atlas"

        if cc.FileUtils:getInstance():isFileExist(json) == false
            or cc.FileUtils:getInstance():isFileExist(atlas) == false then
            json = "Spine/World/rm.json"
            atlas = "World/World_3.atlas"
        end
        
        self.attackAnimArr[index] = IFSkeletonAnimation:call("create", json, atlas)
        if self.attackAnimArr[index] then 
            self.attackAnimArr[index]:setToSetupPose()
            self.attackAnimArr[index]:setAnimation(0, "gj", true)

            --boss攻击动画播放4次
            local function CallBack(event)
                if event.animation == "gj" and event.type == "complete" then
                    self.attackCount = self.attackCount + 1
                    if self.attackCount == ShowAttackTimes then
                        self.attackCount = 0
                        -- self.idleAnimArr[index]:setAnimation(0, "dj", true)
                        for index, value in ipairs(self.attackAnimArr) do
                            value:setVisible(false)
                        end

                        for index, value in ipairs(self.idleAnimArr) do
                            value:setVisible(true)
                        end
                    end
                end
            end

            if index == 1 then
                self.attackAnimArr[index]:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
            end

            self.attackAnimArr[index]:setScale(1)
            self:addChild(self.attackAnimArr[index])
            -- self.attackAnimArr[index]:setVisible(false)
        end
    end
end

function BossAddUnders:attackByMarchWinPush(param)
    local intObj = tolua.cast(param, "CCInteger")
    if intObj and param then
        local index = intObj:getValue()
        if index == self.cityIndex then 
            for index, value in ipairs(self.idleAnimArr) do
                value:setVisible(false)
            end
            
            self.attackCount = 0
            if not self.attackAnimArr or #self.attackAnimArr == 0  then
                self:initAttackSkeletonNode()
            else
                for index, value in ipairs(self.attackAnimArr) do
                    value:setVisible(true)
                    value:setAnimation(0, "gj", true)
                end
            end
        end
    end
end

function BossAddUnders:onEnterFrame()

end

function BossAddUnders:onEnter()
    registerScriptObserver(self, self.attackByMarchWinPush, "WorldBossMarchWinPush")
end

function BossAddUnders:onExit()
    unregisterScriptObserver(self, "WorldBossMarchWinPush")
end

function addBossUnders( index )
	local world = WorldMapView:call("instance")
    if world == nil then return end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if cityInfo == nil then return end
    if cityInfo:getProperty("luaType") ~= WorldCityType.craft_boss then return end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = BossAddUnders:create(cityInfo, index)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    ret:addObject(under.unBatchNode)
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return BossAddUnders
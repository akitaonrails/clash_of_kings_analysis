-- 联盟神像世界地图点

local TerrioryStatueTile = class("TerrioryStatueTile", function (  )
    return cc.Layer:create()
end)

local aniTbl = {
    {pos=cc.p(40,60), ani="dj_0", scaleX=1},   -- 1
    {pos=cc.p(40,75), ani="dj_0", scaleX=1},   -- 2
    {pos=cc.p(40,90), ani="dj_1", scaleX=1},   -- 3
    {pos=cc.p(35,50), ani="dj_7", scaleX=1},   -- 4
    {pos=cc.p(20,45), ani="dj_7", scaleX=1},   -- 5
    {pos=cc.p(0,40), ani="dj_7", scaleX=1},   -- 6
    {pos=cc.p(-15,40), ani="dj_7", scaleX=-1},   -- 7
    {pos=cc.p(-30,40), ani="dj_7", scaleX=-1},   -- 8

    {pos=cc.p(65,60), ani="dj_0", scaleX=1},   -- 1
    {pos=cc.p(65,75), ani="dj_0", scaleX=1},   -- 2
    {pos=cc.p(55,90), ani="dj_1", scaleX=1},   -- 3
    {pos=cc.p(50,30), ani="dj_7", scaleX=1},   -- 4
    {pos=cc.p(35,30), ani="dj_7", scaleX=1},   -- 5
    {pos=cc.p(15,25), ani="dj_7", scaleX=1},   -- 6
    {pos=cc.p(-30,25), ani="dj_7", scaleX=-1},   -- 7
    {pos=cc.p(-45,25), ani="dj_7", scaleX=-1},   -- 8

    {pos=cc.p(90,60), ani="dj_0", scaleX=1},   -- 1
    {pos=cc.p(90,75), ani="dj_0", scaleX=1},   -- 2
    {pos=cc.p(70,90), ani="dj_1", scaleX=1},   -- 3
    {pos=cc.p(65,15), ani="dj_7", scaleX=1},   -- 4
    {pos=cc.p(50,15), ani="dj_7", scaleX=1},   -- 5
    {pos=cc.p(30,10), ani="dj_7", scaleX=1},   -- 6
    {pos=cc.p(-45,10), ani="dj_7", scaleX=-1},   -- 7
    {pos=cc.p(-60,10), ani="dj_7", scaleX=-1},   -- 8
}

function TerrioryStatueTile:ctor(index,luaMap,pos)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.index = index
    self.pos = pos
    self.state = atoi(luaMap.state)
    self.visitPeople = atoi(luaMap.visitNum)
    self.aniPeopleNum = math.ceil(self.visitPeople/5)
    self.spr = CCLoadSprite:call("createSprite", "1800.png")
    if CCLoadSprite:call("loadDynamicResourceByName", "AllianceTerritory_face") then
        self.spr = CCLoadSprite:call("createSprite", self:getSprStr())
        self.spr:setPosition(ccp(0,140))
        self.spr:setScale(1)
        self.spr:setAnchorPoint(ccp(0.5, 0.5))
        self:addChild(self.spr)
    else
        self.spr = CCLoadSprite:call("createSprite", "1800.png")
        self.spr:setPosition(ccp(0, 140))
        self:addChild(self.spr)
    end
    self.isMyAlliance = false
    self.m_aArea_simpleName = ""
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil ~= cityInfo then
        local areaAid = cityInfo:getProperty("m_aArea_id")
        self.m_aArea_simpleName = cityInfo:getProperty("m_aArea_simpleName")
        local m_allianceId = PlayerInfoController:getAllianceId() 
        if areaAid ~= "" and areaAid == m_allianceId then
            self.isMyAlliance = true
        end
    end
    
    self.aniNode = cc.Node:create()
    self:addChild(self.aniNode)
    self:addLabel()
end

function TerrioryStatueTile:addLabel()
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        nameBg:setPosition(cc.p(0, 0))
        nameBg:setScale(1)
        self:addChild(nameBg)

        local nameStr = self:getNameStr()

        self.nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
        self.nameLabel:setColor(cc.c3b(242, 237, 222))
        self.nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(self.nameLabel, self.index)
        self.nameLabel:setPosition(self.pos.x, self.pos.y )
        if self.isMyAlliance then
            self.nameLabel:setColor(cc.c3b(0, 253, 255))
        end
    end
    self:updateInfo(1)
    -- self:setVisitAni()
end

function TerrioryStatueTile:updateInfo()
    local cityInfo = WorldController:call("getCityInfoByIndex", self.index)
    if nil == cityInfo then
        return 
    end
    local luaMap = cityInfo:call("getLuaMap")
    if self.state ~= atoi(luaMap.state) and self.nameLabel then
        self.state = atoi(luaMap.state)
        self.nameLabel:setString(self:getNameStr())
        local sf = CCLoadSprite:call("getSF", self:getSprStr())
        if sf and self.spr then
            self.spr:setSpriteFrame(sf)
        end
    end
    if self.aniPeopleNum ~= math.ceil(atoi(luaMap.visitNum)/5) then
        self.aniPeopleNum = math.ceil(atoi(luaMap.visitNum)/5)
        -- self:setVisitAni()
    end
end

-- 参拜动画暂时屏蔽
function TerrioryStatueTile:setVisitAni()
    if self.state ~= AAreaState.Astate_BeforeBuild and 
    self.state ~=  AAreaState.Astate_Building then
        self.aniNode:removeAllChildren()
        local json = "at_chaobai.json"
        local atlas = "sk_at_chaobai.atlas"
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local jsonFile = rootPath .. json
        local atlasFile = rootPath .. atlas
        if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
            for k=1, self.aniPeopleNum do
                local config = aniTbl[k]
                local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
                if animationObj then
                    animationObj:setToSetupPose()
                    animationObj:setAnimation(0, config.ani, true)
                    animationObj:setPosition(config.pos)
                    animationObj:setScaleX(config.scaleX)
                    self.aniNode:addChild(animationObj)
                end
            end
        end
    else
        self.aniNode:removeAllChildren()
    end
end

function TerrioryStatueTile:getSprStr()
    local state = self.state
    local str = "AT_build_statue.png"
    if state == AAreaState.Astate_Damaged 
        or state == AAreaState.Astate_FixIng 
        or state == AAreaState.Astate_Destroy then
            str = "AT_build_statue_1.png"
    else
    end
    return str
end

function TerrioryStatueTile:getNameStr()
    local finalStr = ""
    local nameStr = getLang("624856")
    if self.m_aArea_simpleName ~= "" then
        nameStr = string.format("(%s)%s", self.m_aArea_simpleName, getLang("624856"))
    end
    local state = self.state

    local str_map = {"115305", "115306", "624873"}
    if str_map[state+1] then
        finalStr = string.format("%s(%s)", nameStr, getLang(str_map[state+1]))
    else
        if self.visitPeople > 0 then
            finalStr = string.format("%s(%s)", nameStr, getLang("624873")) --参拜中
        else
            finalStr = string.format("%s", nameStr)
        end
    end
    return finalStr
end

function TerrioryStatueTile:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = scheduleLuaScriptFunc(self,self.updateInfo)
    
end

function TerrioryStatueTile:onExit()
    if self.entery then
        unscheduleLuaScriptFunc(self.entery)
        self.entery = nil
    end
    if self.nameLabel then
        self.nameLabel:removeFromParent()
    end
end

function addTerrioryStatueTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.tile_statue then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = TerrioryStatueTile.new(index,luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret

end

return TerrioryStatueTile
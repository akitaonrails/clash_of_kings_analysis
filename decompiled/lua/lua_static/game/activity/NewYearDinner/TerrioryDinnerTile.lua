-- 年夜饭地图建筑
local TerrioryDinnerTile = class('TerrioryDinnerTile', cc.Layer)
local Utils = Drequire('game.formationTrain.utils.Utils')

function TerrioryDinnerTile:create(index,luaMap, pos)
    CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    local view = TerrioryDinnerTile.new()
    if view:initView(index,luaMap, pos) then
        return view
    end
end

function TerrioryDinnerTile:initView(index,luaMap, pos)
    self.control = require('game.activity.NewYearDinner.NewYearDinnerController'):getInstance()
    -- body
    registerNodeEventHandler(self)
    self.m_cityIndex = index
    self.m_luaMap = luaMap
    self.m_pos = pos
    self.m_isMyAlliance = false
    self.m_aArea_simpleName = ""
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil ~= cityInfo then
        local areaAid = cityInfo:getProperty("m_aArea_id")
        self.m_aArea_simpleName = cityInfo:getProperty("m_aArea_simpleName")
        local m_allianceId = PlayerInfoController:getAllianceId() 
        if areaAid ~= "" and areaAid == m_allianceId then
            self.m_isMyAlliance = true
        end
    end
    --图片
    self.spr = nil

    local actId = self.control:getActivityId()
    local buildSpine = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "build_spine")
    local bLoadSpine = false
    if not string.isNilOrEmpty(buildSpine) then
        local animation = Utils.createSpine(buildSpine, 'animation')
        if animation then
            self:addChild(animation)
            bLoadSpine = true
        end
    end
     
    if not bLoadSpine then
        local buildIcon = "nianyefan_build.png"
        if CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face") then
            self.spr = CCLoadSprite:call("createSprite", buildIcon) 
            self.spr:setPosition(ccp(0, 140))
            self.spr:setScale(1)
            self.spr:setAnchorPoint(ccp(0.5, 0.5))
            self:addChild(self.spr)
            --例子效果
            -- local parNode = cc.Node:create()
            -- self:addChild(parNode)
            -- parNode:setPositionY(190)
            -- utils.createParByIndex('9', parNode)
        else
            self.spr = CCLoadSprite:call("createSprite", "1800.png")
            self.spr:setPosition(ccp(0, 140))
            self:addChild(self.spr)
        end
    end
    
    self:addLabel()
    return true
end

function TerrioryDinnerTile:addLabel()
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        nameBg:setPosition(cc.p(0, 0))
        nameBg:setScale(1)
        self:addChild(nameBg)

        --52512545=年夜饭
        local nameStr = self.control:isDinnerNewYear() and getLang('52512593') or getLang('80000475') 
        if self.m_aArea_simpleName ~= "" then
            nameStr = string.format("(%s)%s", self.m_aArea_simpleName, nameStr)
        end
        self.nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
        self.nameLabel:setColor(cc.c3b(242, 237, 222))
        self.nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(self.nameLabel, self.m_cityIndex)
        self.nameLabel:setPosition(self.m_pos.x, self.m_pos.y )
        if self.m_isMyAlliance then
            self.nameLabel:setColor(cc.c3b(0, 253, 255))
        end
    end
end

function TerrioryDinnerTile:onEnter()
    
end

function TerrioryDinnerTile:onExit()
    if self.nameLabel then
        self.nameLabel:removeFromParent()
    end
end


function AddTerrioryDinnerTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.TERRITORY_DINNER_TABLE then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = TerrioryDinnerTile:create(index,luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret

end

return TerrioryDinnerTile
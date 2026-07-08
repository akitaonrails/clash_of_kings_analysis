
-- 联盟神像放置界面
local TerrioryStatuePlaceView = class('TerrioryStatuePlaceView',
    Drequire("game.allianceTerritory.TerrioryBuildingPlaceBaseView")
)
TerrioryStatuePlaceView.__index = TerrioryStatuePlaceView

local TILE_PIC_ID = 44981

function TerrioryStatuePlaceView:create(params)
    params.tileIdx = params.index
    params.grid = 2
    local ret = TerrioryStatuePlaceView.new(params)
    if ret and ret:setView(params) then
        return ret
    end
    return nil
end

function TerrioryStatuePlaceView:setView(params)
    self.m_itemId = params.id
    self:setCityNode()
    return true
end

function TerrioryStatuePlaceView:setCityNode()
    local mapIndex = 3
    local dresourceOk = CCLoadSprite:call("loadDynamicResourceByName", "AllianceTerritory_face")
    if dresourceOk then
        local posX = _tile_width / 2
        local posY = _tile_height / 2
        
        local under = CCLoadSprite:createSprite("AT_build_statue.png")
        under:setAnchorPoint(ccp(0, 0))
        under:setScale(0.75)
        under:setPosition(ccp(posX, posY))
        self.m_picNode:addChild(under)
    else
        WorldMapView:call('createCityNode', self.m_picNode, self.m_cityNode, mapIndex, TILE_PIC_ID)
    end
end

return TerrioryStatuePlaceView
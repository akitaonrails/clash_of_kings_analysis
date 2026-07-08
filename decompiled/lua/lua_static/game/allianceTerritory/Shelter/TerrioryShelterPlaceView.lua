
-- 联盟庇护所放置界面
local TerrioryShelterPlaceView = class('TerrioryShelterPlaceView',
    Drequire("game.allianceTerritory.TerrioryBuildingPlaceBaseView")
)
TerrioryShelterPlaceView.__index = TerrioryShelterPlaceView

local TILE_PIC_ID = 44981

function TerrioryShelterPlaceView:create(params)
    params.tileIdx = params.index
    params.grid = 2
    local ret = TerrioryShelterPlaceView.new(params)
    if ret and ret:setView(params) then
        return ret
    end
    return nil
end

function TerrioryShelterPlaceView:setView(params)
    self.m_itemId = params.id
    self:setCityNode()
    return true
end

function TerrioryShelterPlaceView:setCityNode()
    local mapIndex = 3
    local dresourceOk = CCLoadSprite:call("loadDynamicResourceByName", "AllianceTerritory_face")
    if dresourceOk then
        local posX = _tile_width / 2
        local posY = _tile_height / 2
        
        local under = CCLoadSprite:createSprite("AT_build_shelter.png")
        under:setAnchorPoint(ccp(0, 0))
        under:setScale(0.75)
        under:setPosition(ccp(posX-100, posY-30))
        self.m_picNode:addChild(under)
    else
        WorldMapView:call('createCityNode', self.m_picNode, self.m_cityNode, mapIndex, TILE_PIC_ID)
    end
end

return TerrioryShelterPlaceView
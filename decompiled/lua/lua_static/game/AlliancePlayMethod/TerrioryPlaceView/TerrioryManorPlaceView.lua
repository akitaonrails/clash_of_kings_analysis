-- 年夜饭放置
local BaseView = Drequire("game.allianceTerritory.TerrioryBuildingPlaceBaseView")
local TerritoryManorController = require('game.AlliancePlayMethod.buildingCtl.TerritoryManorController')
local TerrioryManorPlaceView = class('TerrioryManorPlaceView', BaseView)
local TILE_PIC_ID = 44981

function TerrioryManorPlaceView:create(params)
    params.tileIdx = params.index
    params.grid = 2
    local ret = TerrioryManorPlaceView.new(params)
    if ret and ret:setView(params) then
        return ret
    end
    return nil
end

function TerrioryManorPlaceView:setView(params)
    self.m_itemId = params.id
    self.control = TerritoryManorController:getInstance()
    self:setCityNode()
    return true
end

function TerrioryManorPlaceView:setCityNode()
    local mapIndex = 3
    local dresourceOk = CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    if dresourceOk then
        local posX = _tile_width / 2
        local posY = _tile_height / 2
        
        local under = CCLoadSprite:createSprite("nianyefan_build.png")
        under:setAnchorPoint(ccp(0, 0))
        under:setScale(0.75)
        under:setPosition(ccp(posX, posY))
        self.m_picNode:addChild(under)
    else
        WorldMapView:call('createCityNode', self.m_picNode, self.m_cityNode, mapIndex, TILE_PIC_ID)
    end
end

function TerrioryManorPlaceView:doBuy()
    local idx = WorldController:call('getIndexByPoint', self.currentCenterPt)
    self.control:reqManorCreate(idx)
    self:call('closeSelf')
end

return TerrioryManorPlaceView
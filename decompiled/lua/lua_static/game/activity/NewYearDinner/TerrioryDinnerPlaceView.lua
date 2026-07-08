-- 年夜饭放置
local BaseView = Drequire("game.allianceTerritory.TerrioryBuildingPlaceBaseView")
local NewYearDinnerController = require('game.activity.NewYearDinner.NewYearDinnerController')
local TerrioryDinnerPlaceView = class('TerrioryDinnerPlaceView', BaseView)
local TILE_PIC_ID = 44981

function TerrioryDinnerPlaceView:create(params)
    params.tileIdx = params.index
    params.grid = 2
    local ret = TerrioryDinnerPlaceView.new(params)
    if ret and ret:setView(params) then
        return ret
    end
    return nil
end

function TerrioryDinnerPlaceView:setView(params)
    self.m_itemId = params.id
    self.control = NewYearDinnerController:getInstance()
    self:setCityNode()
    return true
end

function TerrioryDinnerPlaceView:setCityNode()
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

function TerrioryDinnerPlaceView:doBuy()
    local idx = WorldController:call('getIndexByPoint', self.currentCenterPt)
    self.control:reqDinnerTableCreate(idx)
    self:call('closeSelf')
end

return TerrioryDinnerPlaceView
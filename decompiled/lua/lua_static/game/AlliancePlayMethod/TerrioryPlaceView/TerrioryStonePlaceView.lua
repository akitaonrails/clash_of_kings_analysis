-- 年夜饭放置
local BaseView = Drequire("game.allianceTerritory.TerrioryBuildingPlaceBaseView")
local TerritoryBuildController = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController')
local TerrioryStonePlaceView = class('TerrioryStonePlaceView', BaseView)
local TILE_PIC_ID = 44981

function TerrioryStonePlaceView:create(params)

    loadCommonResource(504, true) 
    params.tileIdx = params.index
    params.grid = 2

    self.params = params
    local ret = TerrioryStonePlaceView.new(params)
    if ret and ret:setView(params) then
        return ret
    end
    return nil
end

function TerrioryStonePlaceView:setView(params)
    self.m_itemId = params.id
    self.control = TerritoryBuildController:getInstance()
    self.level = params.level
    self:setCityNode()
    return true
end

function TerrioryStonePlaceView:setCityNode()
    local mapIndex = 3
    local dresourceOk = true
    -- CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    if dresourceOk then
        local posX = _tile_width / 2
        local posY = _tile_height / 2

     
        local  picName = "territory_stone.png"
        local under = CCLoadSprite:createSprite(picName)
        under:setAnchorPoint(ccp(0, 0))
        under:setScale(0.75)
        under:setPosition(ccp(posX, posY))
        self.m_picNode:addChild(under)
    else
        WorldMapView:call('createCityNode', self.m_picNode, self.m_cityNode, mapIndex, TILE_PIC_ID)
    end
    
end

function TerrioryStonePlaceView:doBuy()
    local idx = WorldController:call('getIndexByPoint', self.currentCenterPt)
    self.control:reqStoneCreate(idx,self.params.uid)
    self:call('closeSelf')
end

function TerrioryStonePlaceView:isCanRelocationTile (pt)
    local ctl = WorldController:call('getInstance')
    local index = WorldController:call('getIndexByPoint', pt)
    if not ctl:call('isInMap', pt.x, pt.y) then
        return false
    end
    
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return false
    end
    
    local tempAaid = cityInfo:getProperty('m_aArea_id')
    local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
    local allianceInfo = playerInfo:getProperty('allianceInfo')
    if  tempAaid ~= allianceInfo:getProperty('uid') then
        return false
    end
    
    if cityInfo:getProperty('cityType') ~= WorldCityType.OriginTile then
        return false
    end
    
    local cityOriginType = cityInfo:getProperty('cityOriginType')
    if cityOriginType == 'stop' then
        return false
    end
    if cityOriginType == 'neutrally' then
        return false
    end

    -- -- 建筑不能放在旗帜扩展的区域
    -- if not cityInfo:getProperty('m_isMyAArea') then
    --     return false
    -- end
    
    return true
end


return TerrioryStonePlaceView

-- 年夜饭放置
local BaseView = Drequire("game.allianceTerritory.TerrioryBuildingPlaceBaseView")

local TerritoryTreeV2PlaceView = class('TerritoryTreeV2PlaceView', BaseView)
local TILE_PIC_ID = 44981

local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()

function TerritoryTreeV2PlaceView:create(params)

    loadCommonResource(504, true) 
    params.tileIdx = params.index
    params.grid = 2

    self.params = params
    local ret = TerritoryTreeV2PlaceView.new(params)
    if ret and ret:setView(params) then
        return ret
    end
    return nil
end

function TerritoryTreeV2PlaceView:setView(params)
    self.m_itemId = params.id
    self.control = require('game.TerritoryTtreeV2.TerritoryTreeV2Ctl'):getInstance()
    self:setCityNode()
    return true
end

function TerritoryTreeV2PlaceView:setCityNode()

  
     
    local treeLv = 0
    local treeSt = 1
--   -- local hasTree = AllianceManager:call("getInstance"):getProperty("needRefresh")
--     AllianceManager:call("getInstance"):call("setAllianceTreeState",2)
    local hasTree = AllianceManager:call("getInstance"):call("getAllianceTreeState")
    if self.params.hasTree then 
        treeLv =  AllianceManager:call("getInstance"):call("getAllianceTreeLevel")
		treeSt =  AllianceManager:call("getInstance"):call("getAllianceTreeState")
    end 
  
    local animationObj = treeCtr:getTreePic(tonumber(treeLv),tonumber(treeSt))
     
    if animationObj then 
        local posX = _tile_width 
        local posY = _tile_height
        animationObj:setPosition(ccp(posX, posY))
        self.m_picNode:addChild(animationObj) 
    end 

    -- local mapIndex = 3
    -- local dresourceOk = true
    -- -- CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    -- if dresourceOk then
    --     local posX = _tile_width / 2
    --     local posY = _tile_height / 2

     
    --     local  picName = "territory_stone.png"
    --     local under = CCLoadSprite:createSprite(picName)
    --     under:setAnchorPoint(ccp(0, 0))
    --     under:setScale(0.75)
    --     under:setPosition(ccp(posX, posY))
    --     self.m_picNode:addChild(under)
    -- else
    --     WorldMapView:call('createCityNode', self.m_picNode, self.m_cityNode, mapIndex, TILE_PIC_ID)
    -- end
    
end

function TerritoryTreeV2PlaceView:doBuy()

    local idx = WorldController:call('getIndexByPoint', self.currentCenterPt)
    local hasTree = AllianceManager:call("getInstance"):call("getHaveAllianceTree")
    if hasTree then
        self.control:reqTerritoryTreeMove(idx)
    else 
        self.control:reqTerritoryTreeCreate(idx)
    end 
    
    self:call('closeSelf')
end

function TerritoryTreeV2PlaceView:isCanRelocationTile(pt)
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
    
    if not cityInfo:getProperty('m_isInAArea') then
        return 
    end 

    -- -- 建筑不能放在旗帜扩展的区域
    if not cityInfo:getProperty('m_isMyAArea') then
        return false
    end

    if not cityInfo:getProperty('m_forceActive') then
      
        return false
    end
     
    
    return true
end


return TerritoryTreeV2PlaceView

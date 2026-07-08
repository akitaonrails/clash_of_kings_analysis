--[[********************************************************************************************
 ***                                        联盟玩法建筑                                 ***
 ***********************************************************************************************
 *                                                                                             *
 *                 资源点，根据地块信息 从联盟allianceBuildingCtl 中获取相应的建筑模型                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function createAllianceResBuildingTile(cityIndex) 
   
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end
    
	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		return false
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return false
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return false
	end

	local ret = {}

    local  ctl = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()

     local node =  ctl:createResBuilding(cityInfo,cityIndex)
	 local m_allianceResInfo  = cityInfo:getProperty("m_allianceResourceTileInfo")
	 local  mBLevel = m_allianceResInfo:getProperty("lv")
	 WorldMapView:call("addBatchItem", 1, cityIndex)
	local labelBatch = WorldMapView:call("getLabelNode")
    local lv = CCLabelBatch:call("create", tostring(mBLevel), labelBatch)
    lv:setScale(0.6*0.8);
    lv:setSkewY(22.5);
    lv:setPosition(cc.p(30 + x, -27 + y));
	ret[#ret + 1] = lv

    if node then 
		
		ret[#ret + 1] = node
		local arr  = luaTableToArray(ret)
	    return arr
	end 
   
    return nil
end

function createAllianceVillageTile(cityIndex)
   
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return false
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return false
	end


    local ret = {}
    local  ctl = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()
     local node =  ctl:createVillage(cityInfo,cityIndex)
	


	local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
	 local  mBLevel = m_allianceVillageInfo:getProperty("buildingLevel")
	 WorldMapView:call("addBatchItem", 1, cityIndex)
	local labelBatch = WorldMapView:call("getLabelNode")
    local lv = CCLabelBatch:call("create", tostring(mBLevel), labelBatch)
    lv:setScale(0.6*0.8);
    lv:setSkewY(22.5);
    lv:setPosition(cc.p(30 + x, -27 + y));
	ret[#ret + 1] = lv

    if node then 
		
		ret[#ret + 1] = node
		local arr  = luaTableToArray(ret)
	    return arr
	end 
   
    return nil
end

function createAllianceStoneTile(cityIndex)
   
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return false
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return false
	end

	
    local ret = {}

    local  ctl = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()
    local node =  ctl:createStrone(cityInfo,cityIndex)


 
	 local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
	  local  mBLevel = m_allianceVillageInfo:getProperty("buildingLevel")
	  WorldMapView:call("addBatchItem", 1, cityIndex)
	 local labelBatch = WorldMapView:call("getLabelNode")
	 local lv = CCLabelBatch:call("create", tostring(mBLevel), labelBatch)
	 lv:setScale(0.6*0.8);
	 lv:setSkewY(22.5);
	 lv:setPosition(cc.p(30 + x, -27 + y));


	 ret[#ret + 1] = lv

    if node then 
		ret[#ret + 1] = node
		local arr  = luaTableToArray(ret)
	    return arr
	end 
   
    return nil
end


function createNeverlaRanchTile(cityIndex)
   
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return false
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return false
	end

	
    local ret = {}

    local  ctl = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()
    local node =  ctl:createNeverlaRanch(cityInfo,cityIndex)


 
	 local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
	  local  mBLevel = m_allianceVillageInfo:getProperty("buildingLevel")
	  WorldMapView:call("addBatchItem", 1, cityIndex)
	 local labelBatch = WorldMapView:call("getLabelNode")
	 local lv = CCLabelBatch:call("create", tostring(mBLevel), labelBatch)
	 lv:setScale(0.6*0.8);
	 lv:setSkewY(22.5);
	 lv:setPosition(cc.p(30 + x, -27 + y));


	 ret[#ret + 1] = lv

    if node then 
		ret[#ret + 1] = node
		local arr  = luaTableToArray(ret)
	    return arr
	end 
   
    return nil
end

function createAllianceSmallTownTile(cityIndex)
   
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end
    
    local  ctl = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()
     local node =  ctl:createSmallTown(cityInfo,cityIndex)
    if node then 
		local ret = {}
		ret[#ret + 1] = node
		local arr  = luaTableToArray(ret)
	    return arr
	end 
   
    return nil
end

function createNewAllianceBossTile(cityIndex)
   
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    if nil == cityInfo then
        return nil 
    end

    local pos = cityInfo:call("GetPositionInMap")
    if nil == pos then
        return false
    end

    local x = pos.x
    local y = pos.y
    if x == nil or y == nil then
        return false
    end

    
    local ret = {}

    local  ctl = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()
    local node =  ctl:createNewAllianceBossBuild(cityInfo,cityIndex)


 
     local m_newAllianceBossInfo  = cityInfo:getProperty("m_newAllianceBossInfo") 
      --local  mBLevel = m_newAllianceBossInfo:getProperty("buildingLevel")
      WorldMapView:call("addBatchItem", 1, cityIndex)
     local labelBatch = WorldMapView:call("getLabelNode")
     local lv = CCLabelBatch:call("create", tostring(1), labelBatch)
     lv:setScale(0.6*0.8);
     lv:setSkewY(22.5);
     lv:setPosition(cc.p(30 + x, -27 + y));


     ret[#ret + 1] = lv

    if node then 
        ret[#ret + 1] = node
        local arr  = luaTableToArray(ret)
        return arr
    end 
   
    return nil
end
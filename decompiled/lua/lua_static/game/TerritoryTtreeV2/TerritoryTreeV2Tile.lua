--[[********************************************************************************************
 ***                                        联盟玩法建筑                                 ***
 ***********************************************************************************************
 *                                                                                             *
 *                 资源点，根据地块信息 从联盟allianceBuildingCtl 中获取相应的建筑模型                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function createTreeTile(cityIndex) 
   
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

    local node =  Drequire("game.TerritoryTtreeV2.TerritoryTreeV2Build"):create(cityInfo,cityIndex) 
	WorldMapView:call("addBatchItem", 1, cityIndex)
	
	-- local labelBatch = WorldMapView:call("getLabelNode")
	 --labelBatch:setVisible(false)
    -- local lv = CCLabelBatch:call("create", tostring(mBLevel), labelBatch)
    -- lv:setScale(0.6*0.8);
    -- lv:setSkewY(22.5);
    -- lv:setPosition(cc.p(30 + x, -27 + y));
	-- ret[#ret + 1] = lv

    if node then 
		
		ret[#ret + 1] = node
		local arr  = luaTableToArray(ret)
	    return arr
	end 
   
    return nil
end



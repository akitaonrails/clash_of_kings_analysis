-- 地块数据结构：
-- state       A/D建筑状态 对应KingdomMiracleManager的KingdomMiracleState
-- owner       A/D建筑归属方服务器id
-- grid        A/D建筑地格范围
-- updatetime  A/D建筑值增减结束时间戳

require("game.KingdomMiracle.KingdomMiracleManager")

function createKingdomBuildingCity(cityIndex)
	MyPrint("KingdomBuilding:createKingdomBuildingCity")
	CCLoadSprite:call("loadDynamicResourceByName", "kingdomMiracle")

	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("KingdomBuilding:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getBatchNode")
	if batchNode == nil then
		MyPrint("KingdomBuilding:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("KingdomBuilding:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("KingdomBuilding: x or y is nil")
		return nil
	end
	MyPrint("KingdomBuilding:createKingdomBuildingCity x : "..tostring(x))
	MyPrint("KingdomBuilding:createKingdomBuildingCity y : "..tostring(y))

	MyPrint("KingdomBuilding:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	local luaType = cityInfo:getProperty("luaType")
	local attack = luaType == WorldCityType.KingdomAttBuilding
	dump(dataMap, "KingdomBuilding dump dataMap")
	-- 添加图片
	local node = cc.Node:create()
	local pic = "kingdomBuilding.png"
	if attack then
		pic = "kingdomBuilding.png"
	end
	if dataMap ~= nil and dataMap.state ~= nil then
		local state = tonumber(dataMap.state)
		if state ~= KingdomMiracleState.Initing and state ~= KingdomMiracleState.Creating then
			if attack then
				pic = "kingdomBuilding.png"
			else
				pic = "kingdomBuilding.png"
			end
		end
    end
    local range = 1
    if dataMap ~= nil and dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
    end
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(range * _tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(range * -0.5 * _tile_width, 0))
    node:addChild(spr)
    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)
	ret[#ret + 1] = node

	-- 添加文本
	local labelBatch = WorldMapView:call("getUnBatchLabelNode")
	if labelBatch then
		local owner = cityInfo:getProperty("tileServerId")
		if dataMap ~= nil and dataMap.owner ~= nil then
			owner = dataMap.owner
		end
		local nameStr = "#"..tostring(owner)
		if attack then
			nameStr = nameStr..getLang("190500")
		else
			nameStr = nameStr..getLang("190501")
		end
		local nameBgPic = "name_bg.png"
		local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
		nameBg:setPosition(cc.p(0, 20))
		node:addChild(nameBg)
		local name = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
  		name:setColor(cc.c3b(242, 237, 222))
  		name:setAnchorPoint(cc.p(0.5, 0.5))
  		labelBatch:addChild(name, cityIndex)
  		name:setPosition(x, y + 20)
  		ret[#ret + 1] = name
	end

	local arr = luaTableToArray(ret)
    return arr
end
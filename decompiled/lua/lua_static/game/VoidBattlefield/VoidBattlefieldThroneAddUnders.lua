function createVoidThroneTileCity(cityIndex)
	MyPrint("VoidBattlefieldThroneTile:createVoidThroneTileCity")
	CCLoadSprite:call("loadDynamicResourceByName", "kingdomMiracle")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_301")
	
	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("VoidBattlefieldThroneTile:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("VoidBattlefieldThroneTile:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("VoidBattlefieldThroneTile:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("VoidBattlefieldThroneTile: x or y is nil")
		return nil
	end
	MyPrint("VoidBattlefieldThroneTile:createVoidThroneTileCity x : "..tostring(x))
	MyPrint("VoidBattlefieldThroneTile:createVoidThroneTileCity y : "..tostring(y))

	MyPrint("VoidBattlefieldThroneTile:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	-- 添加图片
	local node = cc.Node:create()
	pic = "throne_301.png"
	picTower = "throne_tower_301.png"
	
    local range = 1
    if dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
	end
	
	-- dump(dataMap, "gggggtt", 10)

	local posyEy = -110
	local posyEx = 30
	local s = 1.2
    local spr = CCLoadSprite:call("createSprite", pic)
	spr:setScale(s)
    spr:setAnchorPoint(cc.p(0 , 0))
    spr:setPosition(cc.p(range * -0.5 * _tile_width + posyEx, -0.5 * _tile_height + posyEy))
	node:addChild(spr)
	
    local dy = (236 - 48) * s;
	local towerSpr = CCLoadSprite:call("createSprite", picTower)
	towerSpr:setScale(s)
    towerSpr:setAnchorPoint(cc.p(0 , 0))
    towerSpr:setPosition(cc.p(range * -0.5 * _tile_width + posyEx, -0.5 * _tile_height + dy + posyEy))
	node:addChild(towerSpr)

    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)
	ret[#ret + 1] = node
	
	local arr = luaTableToArray(ret)
    return arr
end
function createNationalWarHospitalTile(cityIndex)
	MyPrint("NationalWarHospitalTile:createNationalWarHospitalTile")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	
	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("NationalWarHospitalTile:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("NationalWarHospitalTile:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("NationalWarHospitalTile:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("NationalWarHospitalTile: x or y is nil")
		return nil
	end
	MyPrint("NationalWarHospitalTile:createNationalWarHospitalTile x : "..tostring(x))
	MyPrint("NationalWarHospitalTile:createNationalWarHospitalTile y : "..tostring(y))

	MyPrint("NationalWarHospitalTile:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	-- 添加图片
	local node = cc.Node:create()
	pic = "ek_spring.png"
	
    local range = 1
    if dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
	end

	local posyEy = 0
	local posyEx = 0
	local s = 2
    local spr = CCLoadSprite:call("createSprite", pic)
	spr:setScale(s)
    spr:setAnchorPoint(cc.p(0 , 0))
    spr:setPosition(cc.p(range * -0.5 * _tile_width + posyEx, -0.5 * _tile_height + posyEy))
	node:addChild(spr)

    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)
	ret[#ret + 1] = node
	
	local arr = luaTableToArray(ret)
    return arr
end
function createNationalWarStatueTile(cityIndex)
	MyPrint("NationalWarStatueTile:createNationalWarStatueTile")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	
	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("NationalWarStatueTile:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("NationalWarStatueTile:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("NationalWarStatueTile:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("NationalWarStatueTile: x or y is nil")
		return nil
	end
	MyPrint("NationalWarStatueTile:createNationalWarStatueTile x : "..tostring(x))
	MyPrint("NationalWarStatueTile:createNationalWarStatueTile y : "..tostring(y))

	MyPrint("NationalWarStatueTile:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	-- 添加图片
	local node = cc.Node:create()
	pic = "ek_king_statue.png"

	-- dump(dataMap, "dataMapdataMap", 10)
	
    local range = 1
    local name = ""
    local serverId = 0
    if dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
    end
    
    if dataMap.name ~= nil then
    	name = tostring(dataMap.name)
    end

    if dataMap.serverId ~= nil then
    	serverId = tonumber(dataMap.serverId)
    end

	local posyEy = 0
	local posyEx = 280
	local s = 1
    local spr = CCLoadSprite:call("createSprite", pic)
	spr:setScale(s)
    spr:setAnchorPoint(cc.p(0.5 , 0.5))
	-- spr:setPosition(cc.p(range * -0.5 * _tile_width + posyEx, -0.5 * _tile_height + posyEy))
	spr:setPosition(cc.p(posyEy, posyEx))
	node:addChild(spr)

    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(20)
    node:addChild(nameBg)

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(255,53,53))
    nameLabel:setPositionY(20)
    node:addChild(nameLabel)

    if serverId > 0 and name ~="" then 
        nameLabel:setString("#" .. serverId .. " " .. name)
    else
        nameLabel:setString(getLang("140257"))
    end

    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)
    ret[#ret + 1] = node
	
	local arr = luaTableToArray(ret)
    return arr
end
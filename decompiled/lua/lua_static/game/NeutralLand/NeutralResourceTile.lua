-- 地块数据结构：

function createNeutralResourceTileCity(cityIndex)
	MyPrint("NeutralResourceTile:createNeutralResourceTileCity")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("NeutralResourceTile:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("NeutralResourceTile:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("NeutralResourceTile:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("NeutralResourceTile: x or y is nil")
		return nil
	end
	MyPrint("NeutralResourceTile:createNeutralResourceTileCity x : "..tostring(x))
	MyPrint("NeutralResourceTile:createNeutralResourceTileCity y : "..tostring(y))

	MyPrint("NeutralResourceTile:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	if dataMap.id == nil then
		return nil
	end
	-- 添加图片
	local node = cc.Node:create()
	local pic = "0017.png"
	local picAdd = ""
    local range = 1
    if dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
    end
    local resId = tostring(dataMap.id)
    local resType = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "type"))
    local itemId = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "goods"))
    local level = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "level"))
    if resType == 2 then -- 资源矿
    	if itemId == WorldResourceType.Wood then
    		pic = "0017.png"
    	elseif itemId == WorldResourceType.Stone then
    		pic = "0018.png"
    	elseif itemId == WorldResourceType.Iron then
    		pic = "0019.png"
    	elseif itemId == WorldResourceType.Food then
    		pic = "0020.png"
    	elseif itemId == WorldResourceType.Gold then
    		pic = "0021.png"
    	end
    elseif resType == 1 then -- 道具矿
    	pic = "goodsResBg.png"
    	picAdd = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
    	MyPrint("picAdd is "..tostring(picAdd))
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(range * _tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0 , 0))
    spr:setPosition(cc.p(range * -0.5 * _tile_width, -0.5 * _tile_height))
    node:addChild(spr)
    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)
	ret[#ret + 1] = node

	if picAdd ~= "" then -- 道具矿添加道具图片
		local sprAdd = CCLoadSprite:call("createSprite", picAdd, CCLoadSpriteType.CCLoadSpriteType_GOODS)
		sprAdd:setScale(0.7)
		sprAdd:setAnchorPoint(cc.p(0.5, 0.5))
		sprAdd:setPosition(cc.p(-10, 50))
		node:addChild(sprAdd)
	end

	if resType == 1 then -- 道具矿添加特效
		for i=0,3 do
			local par = ParticleController:call("createParticle", string.format("PVPmineral_%d", i))
			WorldMapView:call("addParticleToBatch", par, 200, cityIndex)
			par:setPosition(cc.p(x - 10, y + 30))
			ret[#ret + 1] = par
		end
	end
	
	WorldMapView:call("addBatchItem", 1, cityIndex)
	local labelBatch = WorldMapView:call("getLabelNode")
    local lv = CCLabelBatch:call("create", tostring(level), labelBatch)
    lv:setScale(0.6*0.8);
    lv:setSkewY(22.5);
    lv:setPosition(cc.p(30 + x, -30 + y));
	ret[#ret + 1] = lv
	
	local arr = luaTableToArray(ret)
    return arr
end
-- 地块数据结构：

function createNationalWarResourceTileCity(cityIndex)
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("NationalWarResourceTile:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("NationalWarResourceTile:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("NationalWarResourceTile:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("NationalWarResourceTile: x or y is nil")
		return nil
	end

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	-- 添加图片
	local node = cc.Node:create()
	local pic = "0017.png"
	local picAdd = ""
	local range = 1
	local level = 1
    if dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
	end

	local nwCtl = require("game.NationalWar.NationalWarController").getInstance()
	local useTable = nwCtl:replaceStringBySeaType("ek_resource_base")
	
	if dataMap.configId ~=nil then
		level = CCCommonUtilsForLua:call("getPropByIdGroup", useTable, tostring(dataMap.configId), "level")
		pic = CCCommonUtilsForLua:call("getPropByIdGroup", useTable, tostring(dataMap.configId), "pic")
		local itemId = CCCommonUtilsForLua:call("getPropByIdGroup", useTable, tostring(dataMap.configId), "goods_id")
		picAdd = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
		-- 测试
		pic = "ek_resoucre_bottom.png"
	end

	local spr = CCLoadSprite:call("createSprite", pic)
	range = 1.2
	spr:setScale(range)
    spr:setAnchorPoint(cc.p(0 , 0))
    spr:setPosition(cc.p(range * -0.28 * _tile_width, range * -0.40 * _tile_height))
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
		sprAdd:setPosition(cc.p(0, 60))
		node:addChild(sprAdd)

		-- 道具矿添加特效
		for i=0,3 do
			local par = ParticleController:call("createParticle", string.format("PVPmineral_%d", i))
			WorldMapView:call("addParticleToBatch", par, 200, cityIndex)
			par:setPosition(cc.p(x, y + 30))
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
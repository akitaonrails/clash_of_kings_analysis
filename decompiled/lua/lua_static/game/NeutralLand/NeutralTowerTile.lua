-- 地块数据结构：
-- owner       哨塔归属方服务器id
-- allianceid  哨塔归属方联盟id
-- grid        哨塔占地格数
-- itemid      哨塔配置表id
-- point       哨塔index
-- uuid        哨塔uuid
-- worldid     中立地带最初归属
-- configId    哨塔NPC配置ID(如果为空则表明哨塔内没有NPC)

function createNeutralTowerTileCity(cityIndex)
	MyPrint("NeutralTowerTile:createNeutralTowerTileCity")
	CCLoadSprite:call("loadDynamicResourceByName", "kingdomMiracle")
	
	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("NeutralTowerTile:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("NeutralTowerTile:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("NeutralTowerTile:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("NeutralTowerTile: x or y is nil")
		return nil
	end
	MyPrint("NeutralTowerTile:createNeutralTowerTileCity x : "..tostring(x))
	MyPrint("NeutralTowerTile:createNeutralTowerTileCity y : "..tostring(y))

	MyPrint("NeutralTowerTile:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	-- 添加图片
	local node = cc.Node:create()
	local itemId = ""
	if dataMap.itemid ~= nil then
		itemId = dataMap.itemid
	end

	local pic = CCCommonUtilsForLua:call("getPropById", itemId, "model")
	pic = pic..".png"
	local sf = CCLoadSprite:call("getSF",pic);
	if sf == nil then
		pic = "dragon_b30.png"
	end

	local armyPic = CCCommonUtilsForLua:call("getPropById", itemId, "armyPic")
	armyPic = armyPic..".png"
	
    local range = 1
    if dataMap.grid ~= nil then
    	range = tonumber(dataMap.grid)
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

	local armySpr = CCLoadSprite:call("createSprite", armyPic)
	armySpr:setPosition(cc.p(-50, -25))
	node:addChild(armySpr)

	local owner = 0
	if dataMap ~= nil and dataMap.owner ~= nil then
		owner = tonumber(dataMap.owner)
	end

	if owner ~= 0 then
		local picOccupy = "world_occupy_self.png"
		local playerInfo = GlobalData:call("getPlayerInfo")
	  	local selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
	  	if selfSrcServerId ~= owner then
	  		picOccupy = "world_occupy_other.png"
	  	end
	  	local sprOccupy = CCLoadSprite:call("createSprite", picOccupy)
	  	sprOccupy:setPosition(cc.p(0, 150))
	  	node:addChild(sprOccupy)
	end
	
	-- 添加文本
	local labelBatch = WorldMapView:call("getUnBatchLabelNode")
	if labelBatch then
		

		local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", itemId, "name"))
		if owner ~= 0 then
			nameStr = nameStr.."#"..tostring(owner)
		end

		local nameBgPic = "name_bg.png"
		local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
		nameBg:setPosition(cc.p(0, -65))
		node:addChild(nameBg)
		local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
  		nameLabel:setColor(cc.c3b(242, 237, 222))
  		nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
  		labelBatch:addChild(nameLabel, cityIndex)
  		nameLabel:setPosition(x, y - 65)

  		ret[#ret + 1] = nameLabel
	end

	local arr = luaTableToArray(ret)
    return arr
end
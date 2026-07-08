-- 地块数据结构：
-- name        奇迹名字 默认为空
-- level       奇迹等级
-- maxdef      奇迹最大建筑值
-- curdef      奇迹当前建筑值
-- state       奇迹状态 对应KingdomMiracleManager的KingdomMiracleState
-- skin        奇迹皮肤 默认为空
-- speed       奇迹建筑值增减速度
-- updatetime  奇迹建筑值增减结束时间戳
-- starttime   奇迹建筑值增减开始时间戳
-- owner       奇迹归属方服务器id
-- occupy      奇迹占领方服务器id
-- maxcontains 奇迹可容纳兵力最大上限
-- grid        奇迹地格范围
-- worldid     奇迹的最初归属方

require("game.KingdomMiracle.KingdomMiracleManager")

function createKingdomMiracleCity(cityIndex)
	MyPrint("KingdomMiracle:createKingdomMiracleCity")
	CCLoadSprite:call("loadDynamicResourceByName", "kingdomMiracle")

	cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		MyPrint("KingdomMiracle:cityInfo is nil") 
		return nil 
	end

	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		MyPrint("KingdomMiracle:getBatchNode is nil")
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		MyPrint("KingdomMiracle:GetPositionInMap is nil")
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		MyPrint("KingdomMiracle: x or y is nil")
		return nil
	end
	MyPrint("KingdomMiracle:createKingdomMiracleCity x : "..tostring(x))
	MyPrint("KingdomMiracle:createKingdomMiracleCity y : "..tostring(y))

	MyPrint("KingdomMiracle:cityIndex is "..tostring(cityIndex))

	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")

	-- 添加图片
	local node = cc.Node:create()
	local pic = "kingdomMiracle_created.png"
	if dataMap ~= nil and dataMap.state ~= nil then
		local state = tonumber(dataMap.state)
		if state ~= KingdomMiracleState.Initing and state ~= KingdomMiracleState.Creating then
			if dataMap.skin ~= nil and dataMap.skin ~= "" then
				pic = dataMap.skin..".png"
			end
		end
    end
    local range = 4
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
		local occupy = cityInfo:getProperty("tileServerId")
		if dataMap ~= nil and dataMap.occupy ~= nil then
			occupy = dataMap.occupy
		end
		local state = KingdomMiracleState.Initing
		if dataMap ~= nil and dataMap.state ~= nil then
			state = tonumber(dataMap.state)
		end
		local nameStr = ""
		if dataMap ~= nil and dataMap.name ~= nil and dataMap.name ~= "" then
			nameStr = nameStr..dataMap.name
		else
			nameStr = nameStr..getLang("165009")
		end
		nameStr = nameStr.."#"..tostring(owner)
		local stateStr = ""
		local nameBgPic = "name_bg.png"
		local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
		nameBg:setPosition(cc.p(0, 20))
		node:addChild(nameBg)
		local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
  		nameLabel:setColor(cc.c3b(242, 237, 222))
  		nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
  		labelBatch:addChild(nameLabel, cityIndex)
  		nameLabel:setPosition(x, y + 20)
  		local stateLabel = cc.Label:createWithSystemFont(stateStr, "Helvetica", 20, cc.size(0.0,0))
  		stateLabel:setColor(cc.c3b(242, 237, 222))
  		stateLabel:setAnchorPoint(cc.p(0.5, 0.5))
  		labelBatch:addChild(stateLabel, cityIndex)
  		stateLabel:setPosition(x, y + 20)

  		if state == KingdomMiracleState.Protecting then
			stateStr = getLang("165081")
			stateLabel:setString(stateStr)
			nameBg:setScaleY(2.0)
			nameLabel:setAnchorPoint(cc.p(0.5, 0))
			stateLabel:setAnchorPoint(cc.p(0.5, 1))
			stateLabel:setColor(cc.c3b(108, 203, 15))
		elseif state == KingdomMiracleState.Defending then
			stateStr = getLang("110078")
			if CCCommonUtilsForLua:isFunOpenByKey('neutral_defend_charge') then
				stateStr = getLang("9201166")
			end
			stateLabel:setString(stateStr)
			nameBg:setScaleY(2.0)
			nameLabel:setAnchorPoint(cc.p(0.5, 0))
			stateLabel:setAnchorPoint(cc.p(0.5, 1))
			stateLabel:setColor(cc.c3b(108, 203, 15))
		elseif state == KingdomMiracleState.Fixing then
			stateStr = getLang("165044")
			stateLabel:setString(stateStr)
			nameBg:setScaleY(2.0)
			nameLabel:setAnchorPoint(cc.p(0.5, 0))
			stateLabel:setAnchorPoint(cc.p(0.5, 1))
			stateLabel:setColor(cc.c3b(108, 203, 15))
		elseif state == KingdomMiracleState.Destroying then
			stateStr = "#"..tostring(occupy)..getLang("165043")
			stateLabel:setString(stateStr)
			nameBg:setScaleY(2.0)
			nameLabel:setAnchorPoint(cc.p(0.5, 0))
			stateLabel:setAnchorPoint(cc.p(0.5, 1))
			stateLabel:setColor(cc.c3b(216, 12, 12))
		end

  		ret[#ret + 1] = nameLabel
  		ret[#ret + 1] = stateLabel
	end

	local arr = luaTableToArray(ret)
    return arr
end
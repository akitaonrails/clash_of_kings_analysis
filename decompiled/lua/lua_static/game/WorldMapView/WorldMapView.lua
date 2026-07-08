local cityItem = {}
function WorldMapView:createCityInLua( cityInfo )
	 --MyPrint("WorldMapView:createCityInLua", cityInfo)

	self:addMergeServerViewBtn(cityInfo)
	if CCCommonUtilsForLua:isFunOpenByKey("festival_fireworks") then
		local cityIndex = cityInfo:getProperty("cityIndex")
        require("game.FestivalActivities.SixAnniversary.FestivalActFireworksCtr").getInstance():fireOutCityPoint(cityIndex)
	end
end

function WorldMapView:releaseCityInLua( cityInfo )
	-- MyPrint("WorldMapView:releaseCityInLua", cityInfo)
	
	local cityIndex = cityInfo:getProperty("cityIndex")
	if cityItem[cityIndex] ~= nil then
		for i=1,#cityItem[cityIndex] do
			--cityItem[cityIndex][i]:removeFromParent()
		end
		cityItem[cityIndex] = nil
	end
end

function WorldMapView:addOverLapPlusLabel( cityIndex )
	-- MyPrint("addOverLapPlusLabel", cityIndex)
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	-- MyPrint("cityInfo", cityInfo)
	if nil == cityInfo then
		return
	end
	local pos = cityInfo:call("GetPositionInMap")
	-- MyPrint("pos", pos)
	if nil == pos then
		return
	end

	local node = self:call("getOverLapNode")
	-- MyPrint("node", node)
	if nil == node then
		return
	end

	local label = cc.Label:create()
	label:setString("+1")
	label:setColor(cc.c3b(255, 255, 255))
	label:setSystemFontSize(70)
	label:setAnchorPoint(cc.p(0.5, 0.5))
	label:setPosition(cc.p(pos.x + 50, pos.y + 25))
	node:addChild(label, 100)

	local sc1 = cc.ScaleTo:create(0.3, 1.3, 1.3)
	local sc2 = cc.ScaleTo:create(0.3, 1, 1)
	local fadeout = cc.FadeOut:create(0.5)
	local fun = function ()
		label:removeFromParent()
	end
	local call = cc.CallFunc:create(fun)
	label:runAction(cc.Sequence:create(sc1, sc2, fadeout, call))
end

function WorldMapView:addDespotBuildSwitch(cityIndex, switch)
	-- Dprint("addDespotBuildSwitch")
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	-- MyPrint("cityInfo", cityInfo)
	if nil == cityInfo then
		return
	end
	local pos = cityInfo:call("GetPositionInMap")
	-- MyPrint("pos", pos)
	if nil == pos then
		return
	end

	local node = self:call("getOverLapNode")
	-- MyPrint("node", node)
	if nil == node then
		return
	end

	node:removeChildByTag(cityIndex)

	local snode = cc.Node:create()
	local bg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_bai.png")
	bg:setScale(0.7)
	snode:addChild(bg)

	local sicon = switch and "crossThroneActive" or "crossThroneUnActive"
	local ssp = CCLoadSprite:createSprite(sicon .. ".png")
	snode:addChild(ssp)
	local cityType = cityInfo:getProperty("cityType")
	if cityType == WorldCityType.Trebuchet then --投石机2*2 祝福塔和诅咒塔1*1
		snode:setPosition(ccp(pos.x, pos.y + 220))
	else
		snode:setPosition(ccp(pos.x, pos.y + 200))
	end
	snode:setTag(cityIndex)
	node:addChild(snode)

	local fadeIn = cc.FadeIn:create(0.8)
	snode:runAction(fadeIn)
end

function WorldMapView:addMergeServerViewBtn(cityInfo)
	-- MyPrint("WorldMapView:addMergeServerViewBtn")
	if cityInfo == nil then
		return
	end
	local cityIndex = cityInfo:getProperty("cityIndex")
	-- MyPrint("WorldMapView:addMergeServerViewBtn cityIndex is "..tostring(cityIndex))
	local cityType = cityInfo:getProperty("cityType")
	-- MyPrint("WorldMapView:addMergeServerViewBtn cityType is "..tostring(cityType))
	if cityType ~= WorldCityType.Throne then
		return
	end

	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
		return
	end

	local tileServerId = cityInfo:getProperty("tileServerId")
	-- MyPrint("WorldMapView:addMergeServerViewBtn tileServerId is "..tostring(tileServerId))
	local selfServerId = playerInfo:getProperty("selfServerId")
    if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        selfServerId = playerInfo:getProperty("crossFightSrcServerId")
    end
    -- MyPrint("WorldMapView:addMergeServerViewBtn selfServerId is "..tostring(selfServerId))
    if selfServerId ~= tileServerId then
    	return
    end

	local batchNode = WorldMapView:call("getUnBatchLabelNode")
	if batchNode == nil then
		return
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return
	end

	if cityItem[cityIndex] == nil then
		cityItem[cityIndex] = {}
	end

	if getMergeServerState(true) then
		local mergeBtn = cc.ControlButton:create(getLang("167051"), "Helvetica", 22)
		mergeBtn:setPreferredSize(cc.size(200, 70))
        CCCommonUtilsForLua:call("setButtonSprite", mergeBtn, "btn_gold.png")
        batchNode:addChild(mergeBtn)
        mergeBtn:setPosition(cc.p(x, y - _tile_height * 3 / 2 - 150))
        table.insert(cityItem[cityIndex], mergeBtn)
        mergeBtn:addHandleOfControlEvent(function(eventName,sender)
        	-- MyPrint("MergeserverBtnClick")
        	local officer = 0
		    if playerInfo:getProperty("officer") ~= "" then
		        officer = tonumber(playerInfo:getProperty("officer"))
		    end
		    -- MyPrint("MergeServerManager:getMergeServerState officer is "..tostring(officer))

		    if officer ~= 216000 then
		    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("167074"))
		    	return
		    end

		    local lua_path = "game.MergeServer.MergeServerView"
			package.loaded[lua_path] = nil
			require(lua_path)
			local view = MergeServerView:create()
			PopupViewController:call("addPopupInView", view)
        end, CCControlEventTouchUpInside)
    end
end

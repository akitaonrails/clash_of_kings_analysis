local HighTechUpCell = class("HighTechUpCell", function (  )
	return cc.TableViewCell:create()
end)

local HighTechUpCellLuckyEffect = class("HighTechUpCellLuckyEffect", function (  )
	return cc.Node:create()
end)
-------------------------HighTechUpCellLuckyEffect-----------------------------------
-------------------------------------------------------------------------------------
function HighTechUpCellLuckyEffect:ctor( originNum, curNum, curColor )
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechUpCellLuckyEffect.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end

    self:addChild(node)

    local isDifferent = originNum ~= curNum

    --self.m_originLabel:setString(CC_CMDITOA(originNum))
	self.m_originLabel:setString(CC_ITOA_K(originNum))
    if isDifferent == false then
    	self.m_line:setVisible(false)
    else
    	self.m_line:setVisible(true)
    	local width = self.m_originLabel:getContentSize().width
    	self.m_line:setScaleX(width / self.m_line:getContentSize().width)
    	--self.m_realLabel:setString(CC_CMDITOA(curNum))
		self.m_realLabel:setString(CC_ITOA_K(curNum))
    	self.m_realLabel:setColor(curColor)
    	self.m_realLabel:setPositionX(width - 8)
    end
end


function HighTechUpCell.create(data, scienceId,from_view)
	local ret = HighTechUpCell.new(data, scienceId,from_view)
	return ret
end

function HighTechUpCell:ctor( data, scienceId ,from_view)
	self.scienceId = scienceId
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechUpCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)
    self.ccbnode = node
    self.from_view = from_view
	self:setData(data)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

end

function HighTechUpCell:onEnter(  )
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))
end

function HighTechUpCell:onExit(  )
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function HighTechUpCell:setData(data)
	self.data = data
	if nil == self.data then
		return
	end

	self.ccbnode:removeChildByTag(123456)
	self.m_iconNode:removeAllChildren()
	self.m_btn:setEnabled(true)
	self.m_btn:setVisible(false)
	self.m_btnLabel:setString("")
	self.m_titleLabel:setColor(cc.c3b(84, 50, 3))
	self.m_titleLabel:setDimensions(275, 0)
	self.m_reduceLabel:setString("")
	self.m_reduceLabel:setColor(cc.c3b(84, 50, 3))

    self.m_addBtn:setVisible(false)     
	local picName = ""
	if self.data.type == HighTechUpCellType.QUEUE then
		picName = "icon_time.png"
	elseif self.data.type == HighTechUpCellType.SCIENCE then
		picName = "book.png"
		local scienceId = self.data.scienceId
		local level = self.data.level
		local str = getLang("146511")	-- 146511=需要研习：
		local sdata = HighTechController.getInstance():getScienceDataById(scienceId)
		if sdata then
			local percent = tonumber(level) / sdata:getMaxLv() * 100
			percent = math.floor(percent + 0.5)
			str = string.format("%s%s %.f%%", str, getLang(sdata:getName()), percent)
			picName = sdata:getIconName()
		end
		self.m_titleLabel:setString(str)
		if HighTechController.getInstance():isHaveScienceByScienceIdLevel(scienceId, level) == true then
			self.m_yesSprite:setVisible(true)
			self.m_noSprite:setVisible(false)
			self.m_titleLabel:setColor(cc.c3b(84, 50, 3))
		else
			self.m_yesSprite:setVisible(false)
			self.m_noSprite:setVisible(true)
			self.m_btn:setVisible(true)
			self.m_btnLabel:setString(getLang("103658"))
			self.m_titleLabel:setColor(cc.c3b(217, 15, 12))
		end
	elseif self.data.type == HighTechUpCellType.BUILDING then
		local buildingType = self.data.buildingType
		local buildingLevel = self.data.buildingLevel
		local buildingStarpro = self.data.buildingStarpro
		buildingLevel = tonumber(buildingLevel)
		local buildingName = CCCommonUtilsForLua:getPropById(tostring(buildingType), "name")
		buildingName = getLang(buildingName)
		picName = CCCommonUtilsForLua:getPropById(tostring(buildingType), "pic")
		picName = picName .. "_2.png"
		MyPrint("picName", picName)
		if NCFunBuildController:getInstance():checkNightCityBuild(buildingType) then
			CCLoadSprite:call("loadDynamicResourceByName", "NightCityScene_face")
		end
		local isBuildingOk = false
		local titleName = ""
		if buildingLevel > GlobalData:call("shared"):getProperty("MaxBuildLv") or buildingStarpro>0 then
			local honorlv = buildingLevel - GlobalData:call("shared"):getProperty("MaxBuildLv")
			titleName = buildingName .. " " .. getLang("160001") .. " " .. tostring(honorlv)
			if FunBuildController:call("isExistBuildByTypeStarnum", tonumber(buildingType), buildingLevel, buildingStarpro) then
				isBuildingOk = true
			end
			if buildingStarpro>0 then
				titleName = titleName .. " " .. getLang("160022")..tostring(buildingStarpro).."%"
			end
		else
			titleName = buildingName .. " " .. getLang("102272", tostring(buildingLevel))
			if FunBuildController:call("isExistBuildByTypeLv", tonumber(buildingType), buildingLevel) then
				isBuildingOk = true
			end
		end
		self.m_titleLabel:setString(titleName)
		if isBuildingOk then
			self.m_yesSprite:setVisible(true)
			self.m_noSprite:setVisible(false)
			self.m_titleLabel:setColor(cc.c3b(84, 50, 3))
		else
			self.m_yesSprite:setVisible(false)
			self.m_noSprite:setVisible(true)
			self.m_btn:setVisible(true)
			self.m_btnLabel:setString(getLang("103658"))
			self.m_titleLabel:setColor(cc.c3b(217, 15, 12))
		end
	elseif self.data.type == HighTechUpCellType.RESOURCE then
		self.m_titleLabel:setDimensions(0, 0)
		local resourceType = self.data.resourceType
		local resourceCnt = self.data.resourceCnt
		local resourceCntWithoutLuckyDay = self.data.resourceCntWithoutLuckyDay
		picName = CCCommonUtilsForLua:call("getResourceIconByType", resourceType)
		local resCntNow = CCCommonUtilsForLua:call("getCurResourceByType", resourceType)
		--local titleName = CC_CMDITOA(resCntNow) .. "/" --.. CC_CMDITOA(resourceCnt)
		local titleName = CC_ITOA_K(resCntNow).."/"
		self.m_titleLabel:setString(titleName)
		local luckyDayEffectColor = cc.c3b(7, 202, 6)
		if resCntNow >= resourceCnt then
			self.m_yesSprite:setVisible(true)
			self.m_noSprite:setVisible(false)
			self.m_titleLabel:setColor(cc.c3b(84, 50, 3))
			luckyDayEffectColor = cc.c3b(7, 202, 6)
		else
			self.m_titleLabel:setColor(cc.c3b(217, 15, 12))
			luckyDayEffectColor = cc.c3b(217, 15, 12)
			self.m_yesSprite:setVisible(false)
			self.m_noSprite:setVisible(true)
			self.m_btn:setVisible(true)
			-- 102153=获得更多
			self.m_btnLabel:setString(getLang("102153"))
		end
		local luckyDayNode = HighTechUpCellLuckyEffect.new(resourceCntWithoutLuckyDay, resourceCnt, luckyDayEffectColor)
		print("my log resourceCntWithoutLuckyDay: "..resourceCntWithoutLuckyDay.." ,resourceCnt: "..resourceCnt)
		self.ccbnode:addChild(luckyDayNode)
		luckyDayNode:setTag(123456)
		luckyDayNode:setPositionX(self.m_titleLabel:getPositionX() + self.m_titleLabel:getContentSize().width)
		luckyDayNode:setPositionY(self.m_titleLabel:getPositionY())
		if resourceCntWithoutLuckyDay > resourceCnt then
			local percentReduce = (resourceCntWithoutLuckyDay - resourceCnt) / resourceCntWithoutLuckyDay
			self.m_reduceLabel:setString("-" .. tostring(math.floor(100 * percentReduce)) .. "%")
		end
	elseif self.data.type == HighTechUpCellType.GOODS then
		local goodsId = self.data.goodsId
		local goodsCnt = self.data.goodsCnt
		local isGoodsOk = false
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
		if tinfo then
			local nowCnt = tinfo:call("getCNT")
			if nowCnt >= tonumber(goodsCnt) then
				isGoodsOk = true
			end
			print("my log nowCnt: "..CC_CMDITOA(nowCnt).." , goodsCnt: "..CC_CMDITOA(goodsCnt))
			self.m_titleLabel:setString(tinfo:call("getName") .. "  " .. CC_ITOA_K(nowCnt) .. "/" .. CC_ITOA_K(goodsCnt))
			picName = tinfo:getProperty("icon") .. ".png"
		end
		if isGoodsOk then
			self.m_yesSprite:setVisible(true)
			self.m_noSprite:setVisible(false)
			self.m_titleLabel:setColor(cc.c3b(84, 50, 3))
		else
			self.m_yesSprite:setVisible(false)
			self.m_noSprite:setVisible(true)
			self.m_btn:setVisible(true)
			-- 102153=获得更多
			self.m_btnLabel:setString(getLang("102153"))
			self.m_titleLabel:setColor(cc.c3b(217, 15, 12))
		end
       
        --贤者卷轴 足够  时显示加号按钮
          self.m_addBtn:setVisible(goodsId == 213075 and isGoodsOk)        
        
	end

	local pic = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true)
	pic:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_iconNode:addChild(pic)

	self:onEnterFrame()
end

function HighTechUpCell:onEnterFrame(  )
	if nil == self.data then
		return
	end

	if self.data.type == HighTechUpCellType.QUEUE then
		self.m_btn:setVisible(false)
		self.m_btnLabel:setString("")
		self.m_titleLabel:setString("")
		self.m_yesSprite:setVisible(true)
		self.m_noSprite:setVisible(false)
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
		local qinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid < QID_MAX and qinfo then
			local ssid = qinfo:getProperty("itemId")
			local ssdata = HighTechController.getInstance():getScienceDataById(ssid)
			if nil ~= ssdata then
				-- 146509={0}正在研习！
				local str = getLang("146509", getLang(ssdata:getName()))
				local lefttime = qinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
				lefttime = math.max(lefttime, 0)
				lefttime = format_time(lefttime)
				self.m_titleLabel:setString(str .. " " .. lefttime)
				self.m_btn:setVisible(true)
				-- 104903=加速
				self.m_btnLabel:setString(getLang("104903"))
				self.m_yesSprite:setVisible(false)
				self.m_noSprite:setVisible(true)
				self.m_titleLabel:setColor(cc.c3b(217, 15, 12))
			end
		end
	else
	end
end

function HighTechUpCell:onClickBtn(  )
	if self.data.type == HighTechUpCellType.QUEUE then
		local qid = self.data.qid
		local queueinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid == QID_MAX then
			return
		end

		local function cdQueueSelf(  )
			local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
			local queueinfo = QueueController:call("getQueueInfoByQid", qid)
			if qid == QID_MAX then
				return
			end
			if nil == queueinfo then
				return
			end
			local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
			if tmpTime < 0 then
				return
			end
			local gold = CCCommonUtilsForLua:call("getGoldByTime", tmpTime)
			if gold <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
				QueueController:call("startCCDQueue", qid, "", false, 1, "", 1)
				self.m_goldCDBtn:setEnabled(false)
			else
				YesNoDialog:call("gotoPayTips")
			end
		end

		local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		-- 146508=您一次只能研习一种秘术，花费一定的金币可以使正在研习的秘术立即完成研习！
		YesNoDialog:call("showTime", getLang("146508"), cc.CallFunc:create(cdQueueSelf), tmpTime, getLang("104903"), false)
	elseif self.data.type == HighTechUpCellType.SCIENCE then
		local scienceId = self.data.scienceId
		local HighTechUpView = Drequire("game.HighTech.HighTechUpView")
		local view = HighTechUpView.create(scienceId)
		if nil ~= view then
			PopupViewController:call("removeLastPopupView")
			PopupViewController:call("addPopupView", view)
		end
	elseif self.data.type == HighTechUpCellType.BUILDING then
		local buildingType = self.data.buildingType
		local scene = ImperialScene:call("getInstance")
		MyPrint("scene", scene)
		if nil ~= scene then
			local bid = FunBuildController:call("getMaxLvBuildByType", tonumber(buildingType))
			if bid > 0 then
				local info = FunBuildController:call("getFunbuildForLua", bid)
				CCCommonUtilsForLua.jumpBuild(info)

				-- scene:call("onMoveToBuildAndPlay", bid)
				-- PopupViewController:call("removeAllPopupView")
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("133250"))
			end
		end
	elseif self.data.type == HighTechUpCellType.RESOURCE then
		local resourceType = self.data.resourceType
	    HighTechController.getInstance().cachedUpHighTechId = self.scienceId
	    PopupViewController:call("removeLastPopupView")

    	local view = require("game.CommonPopup.UseResToolView"):create(resourceType)
		PopupViewController:addPopupInView(view)
	elseif self.data.type == HighTechUpCellType.GOODS then
		local goodsId = self.data.goodsId
		goodsId = tonumber(goodsId)
		local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(goodsId,nil,self.from_view)

		PopupViewController:call("addPopupView", view)
	end
end

-----------------------------------------------------------------------------------

return HighTechUpCell
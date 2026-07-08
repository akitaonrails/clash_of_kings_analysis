-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 升级页面cell

local ForeignCiviTechUpCell = class("ForeignCiviTechUpCell", cc.TableViewCell)

function ForeignCiviTechUpCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechUpCell.ccbi",0,nil,true,
    {'onClickBtn'})
end

function ForeignCiviTechUpCell:onEnter(  )
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))
end

function ForeignCiviTechUpCell:onExit(  )
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function ForeignCiviTechUpCell:refreshCell( info, idx )
    self.m_info = info
    self.m_idx = idx
    self.m_scienceId = info.scienceId
    self.from_view = info.parIns
    self:setData(info.conditionData)
end

function ForeignCiviTechUpCell:setData(data)
    if table.isNilOrEmpty(data) then
        return
    end
	self.data = data

	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_btn:setEnabled(true)
	self.ui.m_btn:setVisible(false)
	self.ui.m_btnLabel:setString("")
	self.ui.m_titleLabel:setColor(cc.c3b(179, 207, 254))
	self.ui.m_titleLabel:setDimensions(275, 0)
	self.ui.m_reduceLabel:setString("")
	self.ui.m_reduceLabel:setColor(cc.c3b(179, 207, 254))

    self.ui.m_addBtn:setVisible(false)     
	local picName = ""
	if self.data.type == ForeignCiviTechUpCellType.QUEUE then
		picName = "icon_time.png"
	elseif self.data.type == ForeignCiviTechUpCellType.SCIENCE then
		picName = "book.png"
		local scienceId = self.data.scienceId
		local level = self.data.level
		local str = getLang("146511")	-- 146511=需要研习：
		local sdata = ForeignCiviTechController:getScienceDataById(scienceId)
		if sdata then
			str = string.format("%s%s Lv.%s", str, getLang(sdata:getName()), level)
			picName = sdata:getIconName()
		end
		self.ui.m_titleLabel:setString(str)
		if ForeignCiviTechController:isHaveScienceByScienceIdLevel(scienceId, level) == true then
			self.ui.m_yesSprite:setVisible(true)
			self.ui.m_noSprite:setVisible(false)
			self.ui.m_titleLabel:setColor(cc.c3b(179, 207, 254))
		else
			self.ui.m_yesSprite:setVisible(false)
			self.ui.m_noSprite:setVisible(true)
			self.ui.m_btn:setVisible(true)
			self.ui.m_btnLabel:setString(getLang("103658"))
			self.ui.m_titleLabel:setColor(cc.c3b(217, 15, 12))
		end
	elseif self.data.type == ForeignCiviTechUpCellType.BUILDING then
		local buildingType = self.data.buildingType
		local buildingLevel = self.data.buildingLevel
		local buildingStarpro = self.data.buildingStarpro
		buildingLevel = tonumber(buildingLevel)
		local buildingName = CCCommonUtilsForLua:getPropById(tostring(buildingType), "name")
		buildingName = getLang(buildingName)
		picName = CCCommonUtilsForLua:getPropById(tostring(buildingType), "pic")
		picName = picName .. "_2.png"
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
		self.ui.m_titleLabel:setString(titleName)
		if isBuildingOk then
			self.ui.m_yesSprite:setVisible(true)
			self.ui.m_noSprite:setVisible(false)
			self.ui.m_titleLabel:setColor(cc.c3b(179, 207, 254))
		else
			self.ui.m_yesSprite:setVisible(false)
			self.ui.m_noSprite:setVisible(true)
			self.ui.m_btn:setVisible(true)
			self.ui.m_btnLabel:setString(getLang("103658"))
			self.ui.m_titleLabel:setColor(cc.c3b(217, 15, 12))
		end
	elseif self.data.type == ForeignCiviTechUpCellType.RESOURCE then
		self.ui.m_titleLabel:setDimensions(0, 0)
		local resourceType = self.data.resourceType
		local resourceCnt = self.data.resourceCnt
		local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 5632)
		local cityType = self.m_info.cityType
        if  fix > 0 and tonumber(cityType) == 1 then
            local baseValue = resourceCnt
            local checkValue = math.max(0, baseValue * (1 - fix/100))
            resourceCnt = math.floor(checkValue)
        end
		picName = CCCommonUtilsForLua:call("getResourceIconByType", resourceType)
		local resCntNow = CCCommonUtilsForLua:call("getCurResourceByType", resourceType)
		local titleName = CC_ITOA_K(resCntNow) .. "/" .. CC_ITOA_K(resourceCnt)
		self.ui.m_titleLabel:setString(titleName)
		if resCntNow >= resourceCnt then
			self.ui.m_yesSprite:setVisible(true)
			self.ui.m_noSprite:setVisible(false)
			self.ui.m_titleLabel:setColor(cc.c3b(179, 207, 254))
		else
			self.ui.m_titleLabel:setColor(cc.c3b(217, 15, 12))
			self.ui.m_yesSprite:setVisible(false)
			self.ui.m_noSprite:setVisible(true)
			self.ui.m_btn:setVisible(true)
			-- 102153=获得更多
			self.ui.m_btnLabel:setString(getLang("102153"))
		end
	elseif self.data.type == ForeignCiviTechUpCellType.GOODS then
		local goodsId = self.data.goodsId
		local goodsCnt = self.data.goodsCnt
		local isGoodsOk = false
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
		if tinfo then
			local nowCnt = tinfo:call("getCNT")
			if nowCnt >= tonumber(goodsCnt) then
				isGoodsOk = true
			end
			self.ui.m_titleLabel:setString(tinfo:call("getName") .. "  " .. CC_ITOA_K(nowCnt) .. "/" .. CC_ITOA_K(goodsCnt))
			picName = tinfo:getProperty("icon") .. ".png"
		end
		if isGoodsOk then
			self.ui.m_yesSprite:setVisible(true)
			self.ui.m_noSprite:setVisible(false)
			self.ui.m_titleLabel:setColor(cc.c3b(179, 207, 254))
		else
			self.ui.m_yesSprite:setVisible(false)
			self.ui.m_noSprite:setVisible(true)
			self.ui.m_btn:setVisible(true)
			-- 102153=获得更多
			self.ui.m_btnLabel:setString(getLang("102153"))
			self.ui.m_titleLabel:setColor(cc.c3b(217, 15, 12))
		end    
	end
	
	if tonumber(self.m_info.cityType) == 3 then
		self.ui.m_titleLabel:setColor(cc.c3b(236,220,170))
		self.ui.m_lineBg:setOpacity(50)
	end

	local pic = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true)
	pic:setAnchorPoint(cc.p(0.5, 0.5))
	self.ui.m_iconNode:addChild(pic)

	self:onEnterFrame()
end

function ForeignCiviTechUpCell:onClickBtn(  )
	if self.data.type == ForeignCiviTechUpCellType.QUEUE then
		local qid = self.data.qid
		local queueinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid == QID_MAX then
			return
		end
		local function cdQueueSelf(  )
			local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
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
			else
				YesNoDialog:call("gotoPayTips")
			end
		end
		local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		-- 52247195=领主大人，当前没有可使用的队列！花费一定金币即可加速正在研究的队列！
		YesNoDialog:call("showTime", getLang("52247195"), cc.CallFunc:create(cdQueueSelf), tmpTime, getLang("104903"), false)
	elseif self.data.type == ForeignCiviTechUpCellType.SCIENCE then
		local scienceId = self.data.scienceId
        local view = Drequire("game.ForeignCiviTech.ForeignCiviTechUpView"):create(scienceId,self.m_info.cityType)
		if nil ~= view then
			PopupViewController:call("removeLastPopupView")
			PopupViewController:call("addPopupView", view)
			
		end
	elseif self.data.type == ForeignCiviTechUpCellType.BUILDING then
		local buildingType = self.data.buildingType
		local scene = ImperialScene:call("getInstance")
		if nil ~= scene then
			local bid = FunBuildController:call("getMaxLvBuildByType", tonumber(buildingType))
			if bid > 0 then
				local info = FunBuildController:call("getFunbuildForLua", bid)
				CCCommonUtilsForLua.jumpBuild(info)
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("133250"))
			end
		end
	elseif self.data.type == ForeignCiviTechUpCellType.RESOURCE then
		local resourceType = self.data.resourceType
	    PopupViewController:call("removeLastPopupView")
    	local view = require("game.CommonPopup.UseResToolView"):create(resourceType)
		PopupViewController:addPopupInView(view)
	elseif self.data.type == ForeignCiviTechUpCellType.GOODS then
		local goodsId = self.data.goodsId
		goodsId = tonumber(goodsId)
		local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(goodsId,nil,self.from_view)
		PopupViewController:call("addPopupView", view)
	end
end

function ForeignCiviTechUpCell:onEnterFrame(  )
	if table.isNilOrEmpty(self.data) then
		return
	end
	if self.data.type == ForeignCiviTechUpCellType.QUEUE then
		self.ui.m_btn:setVisible(false)
		self.ui.m_btnLabel:setString("")
		self.ui.m_titleLabel:setString("")
		self.ui.m_yesSprite:setVisible(true)
		self.ui.m_noSprite:setVisible(false)
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
		local qinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid < QID_MAX and qinfo then
			local ssid = qinfo:getProperty("itemId")
			local ssdata = ForeignCiviTechController:getScienceDataById(ssid)
			if nil ~= ssdata then
				-- 146509={0}正在研习！
				local str = getLang("146509", getLang(ssdata:getName()))
				local lefttime = qinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
				lefttime = math.max(lefttime, 0)
				lefttime = format_time(lefttime)
				self.ui.m_titleLabel:setString(str .. " " .. lefttime)
				self.ui.m_btn:setVisible(true)
				-- 104903=加速
				self.ui.m_btnLabel:setString(getLang("104903"))
				self.ui.m_yesSprite:setVisible(false)
				self.ui.m_noSprite:setVisible(true)
				self.ui.m_titleLabel:setColor(cc.c3b(217, 15, 12))
			end
		end
	end
end

return ForeignCiviTechUpCell
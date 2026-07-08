local AllianceLegendMainView = class("AllianceLegendMainView", function() return PopupBaseView:call("create") end)
AllianceLegendMainView.__index = AllianceLegendMainView


function AllianceLegendMainView:create()
	local view = AllianceLegendMainView.new()
    Drequire("game.AllianceLegend.AllianceLegendMainView_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
  	return view
end

function AllianceLegendMainView:initView(  )
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local uid = playerInfo:getProperty("uid")
	-- local winsize = cc.Director:getInstance():getIFWinSize()
	-- self.ui.m_viewBg:setContentSize(cc.size(640, winsize.height))
	self.isOver = false
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	--local winsize = cc.Director:getInstance():getIFWinSize()
	--self.ui.m_questList:setViewSize(cc.size(winsize.width, winsize.height - 540))
	--self.ui.m_questList:setPositionY(self.ui.m_questList:getPositionY()-winsize.height+840)
	
end

function AllianceLegendMainView:refreshView(  )
	-- self:setTitleName(getLang("160636"))
	self.m_refreshTime = getTimeStamp() + 60
	AllianceLegendManager:getQuestListData()
end

function AllianceLegendMainView:setQuestData( params )
	local tbl = dictToLuaTable(params)
	dump(tbl, "AllianceLegendMainView:setQuestData tbl = ")
	-- self.m_questList = {}
	if tbl.switch == "1" then 
		local function fun(  )
	        self:call("closeSelf")
	    end
	    local alliLimit = AllianceLegendManager:getAllianceLegendAlliLimit(  ) or 0
		YesNoDialog:call("show", getLang("160638", alliLimit), cc.CallFunc:create(fun)) --160638=活动开启时，联盟人数未达到{0}人，本次无法开启
		return
	end
	self.m_curQuestId = ""
	self.m_curScore = tonumber(tbl.totalScore)
	self.m_curLevel = AllianceLegendManager:getAllianceLevel(self.m_curScore)
	local scoreLimit = AllianceLegendManager:getScoreLimit(self.m_curLevel)
	local lastScoreLimit = AllianceLegendManager:getScoreLimit(self.m_curLevel-1)
	self.ui.m_curLevelLabel:setString("Lv." .. tostring(self.m_curLevel))
	if self.m_curLevel == AllianceLegendManager:getConfigMaxLevel(  ) then  -- 如果达到最高等级
		local scoreLimit = AllianceLegendManager:getScoreLimit(self.m_curLevel-1)
		local lastScoreLimit = AllianceLegendManager:getScoreLimit(self.m_curLevel-2)
		self.ui.m_protext:setString(tostring(scoreLimit - lastScoreLimit) .. "/" .. scoreLimit - lastScoreLimit)
		self.ui.m_progress:setScaleX(math.min((self.m_curScore - lastScoreLimit) / (scoreLimit - lastScoreLimit),1))
	else
		local scoreLimit = AllianceLegendManager:getScoreLimit(self.m_curLevel)
		local lastScoreLimit = AllianceLegendManager:getScoreLimit(self.m_curLevel-1)
		self.ui.m_protext:setString(tostring(self.m_curScore - lastScoreLimit) .. "/" .. scoreLimit - lastScoreLimit)
		self.ui.m_progress:setScaleX(math.min((self.m_curScore - lastScoreLimit) / (scoreLimit - lastScoreLimit),1))
	end
	
	self.m_endTime = tonumber(tbl.endTime)/1000
	self.m_questListData = tbl.tasks
	self:setCurQuestData(tbl)
	self:setTimesInfo(tbl)
	local chanceSize = self.ui.m_chanceCountLabel:getContentSize()
	if tbl.selfObj then
		self.ui.m_chanceCountLabel:setAnchorPoint(cc.p(0, 0.5))
		self.ui.m_curNode:setPositionX(-130)
		self.ui.m_addNode:setPositionX(chanceSize.width+20)
	else
		self.ui.m_chanceCountLabel:setAnchorPoint(cc.p(0.5, 0.5))
		self.ui.m_curNode:setPositionX(0)
		self.ui.m_addNode:setPositionX(chanceSize.width/2+20)
	end
	for k, v in pairs(self.m_questListData or {}) do
		v.curTaskId = self.m_curQuestId
	end


	local mlv = FunBuildController:call("getMainCityLv") -- 玩家主城等级
	local memberLimit = tonumber(AllianceLegendManager:getAllianceLegendMemberLimit(  )) or 0
	if mlv < memberLimit then 
		self.ui.m_questList:setVisible(false)
		self.ui.m_noQuestText:setString(getLang("160641",memberLimit)) -- 160641=当您的城堡到达{0}以上时，才能看到、领取联盟竞技任务
	end
	dump(self.m_questListData,"12343243242")
	self.ui:setTableViewDataSource("m_questList", self.m_questListData)
end

function AllianceLegendMainView:setCurQuestData( tbl )
	if tbl.selfObj then
		self.m_selfObj = tbl.selfObj
		self.m_curQuestId = self.m_selfObj.taskId
		local selfProgressNum = self.m_selfObj.num 
		local selfReceiveTime = self.m_selfObj.receiveTime
		self.m_curQuestStatus = tonumber(self.m_selfObj.state) 
		local curQuestName = CCCommonUtilsForLua:getPropById(self.m_curQuestId, "name")
		self.ui.m_curRequestNameLabel:setString(getLang(curQuestName))
		--local curQuestDesc = CCCommonUtilsForLua:getPropById(self.m_curQuestId, "description")
		--self.ui.m_curRequestDescTxt:setString(getLang(curQuestDesc))
		local goal = CCCommonUtilsForLua:getPropById(self.m_curQuestId, "para2")
		self.ui.m_curProgressTxt:setString(selfProgressNum .. "/" .. goal)
		self.ui.m_selfProgress:setScaleX(tonumber(selfProgressNum) / tonumber(goal))
		-- if self.m_curQuestStatus == 3 then 
		-- 	self.ui.m_questStatusLabel:setString(getLang("160656")) -- 160656=已完成
		-- end
		local curQuestColor = CCCommonUtilsForLua:getPropById(self.m_curQuestId, "color")
		local frame = CCLoadSprite:call("getSF", self:getQualitySpPath(curQuestColor))
		if frame then
			self.ui.m_quality:setSpriteFrame(frame)
		end
		self:setNameTxtColor(curQuestColor)
		self.m_selfQuestTime = tonumber(CCCommonUtilsForLua:getPropById(self.m_curQuestId, "time"))*60
		local receiveTime = tonumber(self.m_selfObj.receiveTime) / 1000
		self.m_selfEndTime = receiveTime + self.m_selfQuestTime
		local now = getTimeStamp()
		if self.m_curQuestStatus == 2 or self.m_curQuestStatus == 3 or self.m_curQuestStatus == 4 or self.m_curQuestStatus == 5 then 
			self.ui.m_selfProgress:setScaleX(math.max(0, (self.m_selfEndTime-now)/self.m_selfQuestTime))
			self.ui.m_curProgressTxt:setString(CC_SECTOA(math.max(self.m_selfEndTime - now, 0)))
		end
		self.m_icon = CCCommonUtilsForLua:getPropById(self.m_curQuestId, "icon")
		local spr = CCLoadSprite:call("createSprite", self.m_icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_QUEST)
		self.ui.m_headNode:removeAllChildren()
		self.ui.m_headNode:addChild(spr)
		self.ui.m_haveCurNode:setVisible(true)
		self.ui.m_noCurNode:setVisible(false)
		self.ui.m_quality:setVisible(true)
	else
		self.ui.m_noCurLabel:setString(getLang("160657"))
		self.ui.m_haveCurNode:setVisible(false)
		self.ui.m_noCurNode:setVisible(true)
		self.ui.m_quality:setVisible(false)
	end

	if self.m_curQuestStatus == 0 then 
		-- self.ui.m_questStatusLabel:setString(getLang("160656")) -- 160656=已完成
	elseif self.m_curQuestStatus == 1 then 
		self.ui.m_questStatusLabel:setString(getLang("160659")) -- 160659=进行中
		self.ui.m_questStatusLabel:setColor(cc.c3b(123, 173, 10))
	elseif self.m_curQuestStatus == 2 then
		self.ui.m_questStatusLabel:setString(getLang("160656")) -- 160656=已完成
		self.ui.m_questStatusLabel:setColor(cc.c3b(248, 221, 80))
	elseif self.m_curQuestStatus == 3 then 
		self.ui.m_questStatusLabel:setString(getLang("160656")) -- 160656=已完成
		self.ui.m_questStatusLabel:setColor(cc.c3b(248, 221, 80))
	elseif self.m_curQuestStatus == 4 then 
		self.ui.m_questStatusLabel:setString(getLang("160660")) -- 160660=已失败
		self.ui.m_questStatusLabel:setColor(cc.c3b(207, 28, 27))
	elseif self.m_curQuestStatus == 5 then 
		self.ui.m_questStatusLabel:setString(getLang("160660")) -- 160660=已失败
		self.ui.m_questStatusLabel:setColor(cc.c3b(207, 28, 27))
	end

	
end

function AllianceLegendMainView:setTimesInfo( tbl ) -- 设置领取任务次数信息	
	local chanceLimit = AllianceLegendManager:getAllianceGetQuestNum(1) -- 最多接受任务次数 , 联赛为二期内容，目前写死默认等级1
	local receiveTimes = 0 -- 已接受任务次数
	self.m_buyChanceLock = false
	if tbl.timesInfo then 
		self.m_timesInfo = tbl.timesInfo
		receiveTimes = tonumber(self.m_timesInfo.receiveTimes)
		chanceLimit = chanceLimit + tonumber(self.m_timesInfo.incrTimes)
	end
	if AllianceLegendManager:getCanBuyChanceTimes( 1, tonumber(self.m_timesInfo.incrTimes)) <= 0 then -- 最多可购买的接受任务次数 , 联赛为二期内容，目前写死默认等级1
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_plusSprite, true)
		self.m_buyChanceLock = true
	end
	-- self.ui.m_chanceCountLabel:setString(tostring(chanceLimit - receiveTimes).."/"..tostring(chanceLimit))
	self.ui.m_chanceCountLabel:setString(getLang("160643", tostring(chanceLimit - receiveTimes), chanceLimit))
end

function AllianceLegendMainView:getQualitySpPath(color)
	if color == "2" then
		return "icon_kuang_lv.png"
	elseif color == "3" then
		return "icon_kuang_lan.png"
	elseif color == "4" then
		return "icon_kuang_zi.png"
	elseif color == "5" then
		return "icon_kuang_cheng.png"
	elseif color == "6" then
		return "icon_kuang_jin.png"
	else
		return "icon_kuang_lv.png"
	end
end

function AllianceLegendMainView:setNameTxtColor(color)
	if color == "1" then
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(184, 172, 132))
	elseif color == "2" then
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(124, 187, 148))
	elseif color == "3" then
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(61, 164, 198))
	elseif color == "4" then
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(156, 100, 174))
	elseif color == "5" then
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(208, 124, 68))
	elseif color == "6" then
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(237, 213, 56))
	else
		self.ui.m_curRequestNameLabel:setColor(cc.c3b(184, 172, 132))
	end
end

function AllianceLegendMainView:updateTime( dt )
	local now = getTimeStamp()
	if self.m_refreshTime then 
		if now <= self.m_refreshTime then 
			self.ui.m_refreshTimeLabel:setString(getLang("160644") .. CC_SECTOA(self.m_refreshTime-now))
		else
			self:refreshView()
		end
	end

	if self.m_curQuestStatus == 2 then 
		if now <= self.m_selfEndTime then 
			self.ui.m_curProgressTxt:setString(CC_SECTOA(math.max(self.m_selfEndTime - now, 0)))
			self.ui.m_selfProgress:setScaleX((self.m_selfEndTime - now) / self.m_selfQuestTime)
		else
			AllianceLegendManager:getQuestListData()
		end
	end


	if self.m_endTime then 
		if now <= self.m_endTime then
			self.ui.m_endTimeLabel:setString(getLang("160642", CC_SECTOA(self.m_endTime - now)))
		else
			local function fun(  )
		        PopupViewController:call("removeAllPopupView")
		    end
		    if self.isOver == false then
		    	self.isOver = true
				YesNoDialog:call("show", getLang("160727"), cc.CallFunc:create(fun)) -- 160727=联盟竞技赛活动已经结束
			end
	    end
	end
	    -- dia:call("showCancelButton")
	if self.curQuestEndTime then 
		if now <= self.curQuestEndTime then 
			self.ui.m_selfProgress:setScaleX(math.max(0, (self.m_selfEndTime-now)/self.m_selfQuestTime))
			self.ui.m_curProgressTxt:setString(CC_SECTOA(self.m_curQuestEndTime - now))
		else
			AllianceLegendManager:getQuestListData()
		end
	end
end

function AllianceLegendMainView:onRankButtonClick(  ) --全服排行榜
	local view = Drequire("game.rank.AllianceRankView"):create(3)
	PopupViewController:addPopupInView(view)
end

function AllianceLegendMainView:onMemberButtonClick(  ) -- 联盟内排行榜
	local view = Drequire("game.AllianceLegend.AllianceLegendMemberRankView"):create()
	PopupViewController:addPopupInView(view)
end

function AllianceLegendMainView:onRewardBtnClick(  ) -- 积分档位奖励展示界面
	local params = {
		curScore = self.m_curScore,
	}
	local view = Drequire("game.AllianceLegend.AllianceLegendRewardView"):create(params)
	PopupViewController:addPopupView(view)
end

function AllianceLegendMainView:onCurRequestBtnClick(  )
	local view = Drequire("game.AllianceLegend.AllianceLegendSubView"):create(self.m_selfObj)
	PopupViewController:addPopupView(view)
end

function AllianceLegendMainView:onTipBtnClick(  ) -- FAQ
	if (not isIOS()) then
		GlobalData:call("shared"):setProperty("isBind", true)
	end
	LuaController:call("showFAQ","45287")
end


function AllianceLegendMainView:onTouchBegan( x,y )
	self.m_touchPoint = ccp(x,y)
	return true
end

function AllianceLegendMainView:onTouchMoved( x,y )
	
end
function AllianceLegendMainView:onTouchEnded( x,y )
	if isTouchInside(self.ui.m_noTouchNode, x, y) and not self.m_selfObj and isTouchInside(self.ui.m_noTouchNode, self.m_touchPoint.x, self.m_touchPoint.y) then
		local function fun(  )
	    end
		YesNoDialog:call("show", getLang("160657"), cc.CallFunc:create(fun)) -- 160657=您尚未领取任务
	end
	
	if isTouchInside(self.ui.m_addTouchNode, x, y)   then 
		if self.m_buyChanceLock then 
			local function fun(  )
		        -- self:call("closeSelf")
		    end
			YesNoDialog:call("show", getLang("160666"), cc.CallFunc:create(fun)) -- 160666=您的额外获取次数已到达上线，无法购买
		else
			local gold = AllianceLegendManager:getBuyChanceGold( 1, self.m_timesInfo.incrTimes ) -- 购买的接受任务次数所需金币 , 联赛为二期内容，目前写死默认等级1
			local canBuyTimes = AllianceLegendManager:getCanBuyChanceTimes(1, self.m_timesInfo.incrTimes)
			local view = Drequire("game.AllianceLegend.AllianceLegendBuyChanceView"):create(gold, canBuyTimes)
			PopupViewController:addPopupView(view)
		end
	end

end

function AllianceLegendMainView:onEnter(  )
	UIComponent:call("getInstance"):call("showPopupView", 1)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	registerScriptObserver(self, self.setQuestData, "alliance_legend_quest_refresh")
	registerScriptObserver(self,self.refreshView,"alliance_legend_view_refresh")
	self:refreshView()
	AllianceLegendManager.getInstance().isViewOpen = true
end

function AllianceLegendMainView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "alliance_legend_quest_refresh")
	unregisterScriptObserver(self,"alliance_legend_view_refresh")
	AllianceLegendManager.getInstance().isViewOpen = false
end

return AllianceLegendMainView
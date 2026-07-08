local AllianceHelpViewNew = class("AllianceHelpViewNew", PopupBaseView)
local MSG_ALLIACNE_NEW_HELP = "msg_alliance_new_help"
local MSG_ALLIACNE_HELP_NUM_CHANGE = "msg_alliance_help_num_change"

function AllianceHelpViewNew:create()
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)

	local view = AllianceHelpViewNew.new()
    Drequire("game.alliance.AllianceHelp.AllianceHelpViewNew_ui"):create(view, 5)
	if view:initView() then
		return view
	end
end

function AllianceHelpViewNew:onEnter()
    registerScriptObserver(self, self.addOneHelp, MSG_ALLIACNE_NEW_HELP)
	gNotifierCenter:listen("AllianceHelpViewNew_updateData", self.updateData, self)
end

function AllianceHelpViewNew:onExit()
	unregisterScriptObserver(self, MSG_ALLIACNE_NEW_HELP)
	gNotifierCenter:ignore("AllianceHelpViewNew_updateData", self.updateData, self)

	self:endSchedule()
end

function AllianceHelpViewNew:initView()
	self:requestHelpData()
	
    self:setTitleName(getLang("115077"))

	self.ui.m_tipTxt:setString(getLang("115091"))
	local bid = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_STABLE)
	if bid == 0 then
		self.ui.m_tipTxt:setString(getLang("115676"))
	end
	self.ui.m_tipTxt:setVisible(false)
	
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo:call("isInAlliance") then
		self.ui.m_topNode:setVisible(true)
		self.ui.m_noAllianeNode:setVisible(false)
		self.ui.m_bottomNode:setVisible(true)
	else 
		self.ui.m_topNode:setVisible(false)
		self.ui.m_noAllianeNode:setVisible(true)
		self.ui.m_bottomNode:setVisible(false)
	end

	self.ui.m_autoHelpTipNode:setVisible(false)

	self.ui.m_tipBtn:setPositionX(self.ui.m_autoDes1:getPositionX() - self.ui.m_autoDes1:getContentSize().width / 2 - 20)
	self.ui.m_tipNode:setPositionX(self.ui.m_tipBtn:getPositionX())
	self.ui.m_tipNode:setVisible(false)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	return true
end

function AllianceHelpViewNew:requestHelpData()
	utils.requestServer("al.showhelp", nil, nil, function(tbl)
		gNotifierCenter:trigger("AllianceHelpViewNew_updateData", tbl)
    end)
end

function AllianceHelpViewNew:updateData(tbl)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if (not playerInfo:call("isInAlliance")) then return end

	self.m_allianceHelps = {}
	if tbl.helps and #tbl.helps > 0 then
		self.m_allianceHelps = tbl.helps
	end

	self.m_canHelpCount = 0
	for _, data in ipairs(self.m_allianceHelps) do
		if tonumber(data.stats) == 1 then
			self.m_canHelpCount = self.m_canHelpCount + 1
		end
	end

	self.ui.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)

	self.m_curNum = tonumber(tbl.todayGot)
	local maxNum = tonumber(tbl.maxNum)
	self.m_autoHelp = tonumber(tbl.autoHelp)
	self.m_autoHelpEndTime = tonumber(tbl.endTime) / 1000

	local now = getTimeStamp()

	self.ui.m_progressTxt:setString(tostring(self.m_curNum).."/"..tostring(maxNum))
	local scaleX = self.m_curNum / maxNum
	if scaleX > 1 then scaleX = 1 end
	self.ui.m_progress:setScaleX(scaleX)

	if self.m_autoHelp == 1 and self.m_autoHelpEndTime > now then
		self.ui.m_autoHelpTipNode:setVisible(true)
		self.ui.m_helpAllBtn:setVisible(false)
		self:startSchedule()
		local autoHelpCount = tonumber(tbl.autoHelpCount)
		self.ui.m_todayHelpTimes:setString(getLang("53142838", tostring(autoHelpCount)))
		self.ui.m_todayHelpTimes:setPositionX(self.ui.m_todayHelpDes:getPositionX() + self.ui.m_todayHelpDes:getContentSize().width / 2 + 10)
		self.ui.m_autoHelpGotoNode:setVisible(false)

		local size = cc.size(self.ui.m_infoList:getContentSize().width, self.ui.m_infoList:getContentSize().height + 140)
		self.ui.m_infoList:setContentSize(size)
		self.ui.m_tableView:setViewSize(size)

		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local helpcount = allianceInfo:getProperty("helpcount")
		allianceInfo:setProperty("helpcount", 0) -- 自动帮助直接把次数刷掉
	else
		self.ui.m_autoHelpTipNode:setVisible(false)
		self.ui.m_helpAllBtn:setVisible(true)
		self.ui.m_autoHelpGotoNode:setVisible(CCCommonUtilsForLua:isFunOpenByKey("auto_alliance_help"))
		local bHelp = #self.m_allianceHelps > 0
		self.ui.m_helpAllBtn:setEnabled(self.m_canHelpCount > 0)
	end

	self.ui:setTableViewDataSource("m_tableView", self.m_allianceHelps)
end

function AllianceHelpViewNew:startSchedule()
    if not self.entry then
        local function updateTime(dt) self:updateTime(dt) end 
        self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updateTime, 1.0, false)
    end
end

function AllianceHelpViewNew:endSchedule()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function AllianceHelpViewNew:updateTime(dt)
	local now = getTimeStamp()
	local leftTime = self.m_autoHelpEndTime - now
	if leftTime >= 0 then
		self.ui.m_autoTime:setString(CC_SECTOA(leftTime))	
	else 
		self:endSchedule()
		self.ui.m_autoHelpTipNode:setVisible(false)
		self.ui.m_helpAllBtn:setVisible(true)
		self.ui.m_helpAllBtn:setEnabled(self.m_canHelpCount > 0)
	end
end

function AllianceHelpViewNew:addOneHelp(param)
	if param == nil then return end

	self.m_canHelpCount = self.m_canHelpCount + 1
	local data = dictToLuaTable(param)
	table.insert(self.m_allianceHelps, data)
	
	self.ui:setTableViewDataSource("m_tableView", self.m_allianceHelps)
	self.ui.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)
	self.ui.m_helpAllBtn:setEnabled(self.m_canHelpCount > 0)
end

function AllianceHelpViewNew:onClickTip()
	self.ui.m_tipNode:setVisible(not self.ui.m_tipNode:isVisible())
end

function AllianceHelpViewNew:onClickGoto()
	-- 周卡
	PopupViewController:call("removeAllPopupView")
    local params = {}
	params.firstViewKey = "integrateMonthCard"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

function AllianceHelpViewNew:onClickHelpAll()
	utils.requestServer("al.helpall", nil, nil, function(tbl)
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		allianceInfo:setProperty("helpcount", 0)
		utils.requestServer("al.showhelp", nil, nil, function(param)
			local curNewNum = tonumber(param.todayGot)
			local disNum = curNewNum - self.m_curNum
			CCCommonUtilsForLua:call("flyHint", "Contribution_icon.png", "", getLang("53142839", tostring(disNum)))
			self:updateData(param)
		end)
    end)

	CCSafeNotificationCenter:postNotification(MSG_ALLIACNE_HELP_NUM_CHANGE)
	ActivityController:call("facebookPostMethod", "alliance_help_all")

	local param = {amount = #self.m_allianceHelps}
	sendAdjustStatistic("AllianceHelpAll", param)
end

function AllianceHelpViewNew:onTouchBegan()
	return true
end

function AllianceHelpViewNew:onTouchEnded( x, y )
	self.ui.m_tipNode:setVisible(false)
end

function AllianceHelpViewNew:onHelpBtnClick()
	local tbl = {}
	tbl.title = getLang("53142855")
    tbl.info = getLang("53142856")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function AllianceHelpViewNew:onClickBtnBack()
	PopupViewController:call("goBackPopupView")
end


return AllianceHelpViewNew
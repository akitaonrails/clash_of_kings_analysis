local NewKingdomWarView = class("NewKingdomWarView", function() return PopupBaseView:call("create") end)
NewKingdomWarView.__index = NewKingdomWarView


GET_NEW_KINGDOM_RANK = "Get.FightOfKing.Info"

function NewKingdomWarView:create(data)
    local ret = NewKingdomWarView.new()
    Drequire("game.NewKingdomWar.NewKingdomWarView_ui"):create(ret, 0)
    if ret:initView(data) == false then
        return nil
    end
    return ret
end

function NewKingdomWarView:initView( data )
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.m_pursueTime = 100 -- 当前占领联盟距离上一名的相差时间（为负值时请求刷新数据）(100为最低刷新频率)
    self.m_tblData = {}
    self.m_endTime = GlobalData:call("getTimeStamp")
    self.m_remainTime = 0 --王座战截止时间
    self.m_curAlliance = "" --当前占领联盟名字
    self.m_occupyTime = 0 --已占领时间
     -- 当前占领联盟所属server
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self.ui.m_warLogNode:setVisible(true)
	self.ui.m_explainNode:setVisible(false)
	self.ui.m_tabButton1:setEnabled(false)
	self.ui.m_tabButton2:setEnabled(true)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton1, getLang("138295"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton2, getLang("138294"))


	self.ui.m_titleLabel:setString(getLang("138293"))
	self.ui.m_desLabel:setString(getLang("138296"))

	-- self.ui.m_overTimeLabel:setString(getLang("138297", format_time(self.m_remainTime)))
	-- self.ui.m_nowLabel:setString(getLang("138298", self.m_curAlliance))
	-- self.ui.m_timeLabel:setString(getLang("138299", format_time(self.m_occupyTime)))
	self.ui.m_topLabel:setString(getLang("170008"))
	self.ui.m_allianceLabel:setString(getLang("102161"))
	self.ui.m_inTimeLabel:setString(getLang("138338"))

	-- local function laFunc(dictTable, dict)
 --        self:getDataBack(dictTable, dict)
	-- end
	-- MyPrint("PlayerSearchView:onOkBtnClick nickName", nickName)
	-- local cmd = Drequire("game.command.NewKingdonRankCmd").create(GET_NEW_KINGDOM_RANK, laFunc)
	local cmd = Drequire("game.command.NewKingdomRankCmd").create()
	cmd:send()
end

function NewKingdomWarView:onEnter(  )
	self:setTitleName(getLang("138293"))
	registerScriptObserver(self, self.getDataBack, "refresh.kingdomwar.info")
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
end

function NewKingdomWarView:onExit(  )
	unregisterScriptObserver(self, "refresh.kingdomwar.info")
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function NewKingdomWarView:onEnterFrame(  )
	self.m_pursueTime  = self.m_pursueTime - 1
	MyPrint("m_pursueTime", self.m_pursueTime)
	self.m_remainTime = self.m_endTime - GlobalData:call("getTimeStamp")
	self.m_occupyTime = self.m_occupyTime + 1
	if self.m_remainTime >= 0 then -- 到达刷新时间刷新数据
		self.ui.m_overTimeLabel:setString(getLang("138297", format_time(self.m_remainTime)))
		if self.m_curName then
			self.ui.m_timeLabel:setString(getLang("138299", format_time(self.m_occupyTime)))
		end 
		if self.m_pursueTime < 0 then 
			local cmd = Drequire("game.command.NewKingdomRankCmd").create()
			cmd:send()
		end
	end

end

function NewKingdomWarView:getDataBack( data )
	if nil == data then 
		return
	end
	local tbl = dictToLuaTable(data)
	dump(tbl, "NewKingdomWarView:getDataBack tbl~~~")
	self.m_endTime = tonumber(tbl.endTime) / 1000
	self.m_remainTime = self.m_endTime - GlobalData:call("getTimeStamp") -- 王座战结束时间
	self.m_curId = tbl.curId -- 当前占领的Id
	if tbl.curName then
		self.m_curName = tbl.curName -- 当前占领的联盟(个人)名称
	-- else
	-- 	self.m_curName = getLang("110090") --无人占领
	end
	if tbl.curTime then
		self.m_occupyTime = tbl.curTime/1000 -- 当前占领时间
	end
	if tbl.curServer then
		self.m_curServer = tbl.curServer -- 当前占领联盟所属server
	end
	self.m_curType = tbl.curType -- 当前占领类型：0个人，1联盟
	
	self.m_pursueTime = 100 
	self.m_listData = {}
	
	if tbl.list then
		for k,v in pairs(tbl.list) do

			if v.time - self.m_occupyTime > 0 then
				if v.time/1000 - self.m_occupyTime < self.m_pursueTime and (v.time/1000 - self.m_occupyTime) > 0 then --记录当前占领者超越上一顺位的时间
					self.m_pursueTime = v.time/1000 - self.m_occupyTime

				end
			end
			self.m_listData[#self.m_listData + 1] = {
				type = v.type,
				id = v.id,
				name = v.name,
				rank = v.rank,
				icon = v.icon,
				server = v.server,
				time = v.time,
				curId = self.m_curId,
				picVer = v.picVer,
			}
			
		end
	end
	
	self.ui.m_overTimeLabel:setString(getLang("138297", format_time(self.m_remainTime)))
	
	if nil == self.m_curName then
		self.ui.m_timeLabel:setString(getLang("138299", ""))
		self.ui.m_nowLabel:setString(getLang("138298", ""))
	else
		self.ui.m_timeLabel:setString(getLang("138299", format_time(self.m_occupyTime)))
		self.ui.m_nowLabel:setString(getLang("138298", self.m_curName))
	end
	
	-- self.ui.m_listTableView
	self.ui:setTableViewDataSource("m_listTableView", self.m_listData)
end

function NewKingdomWarView:onTabButton1Click(  )
	self.ui.m_warLogNode:setVisible(true)
	self.ui.m_explainNode:setVisible(false)
	self.ui.m_tabButton1:setEnabled(false)
	self.ui.m_tabButton2:setEnabled(true)
end

function NewKingdomWarView:onTabButton2Click(  )
	self.ui.m_warLogNode:setVisible(false)
	self.ui.m_explainNode:setVisible(true)
	self.ui.m_tabButton1:setEnabled(true)
	self.ui.m_tabButton2:setEnabled(false)
end

return NewKingdomWarView
local NewKingdomWarView_v2 = class("NewKingdomWarView_v2", function() return PopupBaseView:call("create") end)
NewKingdomWarView_v2.__index = NewKingdomWarView_v2


-- GET_NEW_KINGDOM_RANK = "Get.FightOfKing.Info"



local KINGDOMWAR_RANK_COMMAND = "Get.FightOfKing.Info2"
local NewKingdomRankCmd2 = class("NewKingdomRankCmd2", LuaCommandBase)

function NewKingdomRankCmd2.create()
	MyPrint("NewKingdomRankCmd2.create ")
	local ret = NewKingdomRankCmd2.new()
	ret:initWithName(KINGDOMWAR_RANK_COMMAND)
	return ret
end

function NewKingdomRankCmd2:handleReceive(dict)
	MyPrint("2133432434")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "Get.FightOfKing.Info2" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then 
		return true
	end
	if params:objectForKey("errorCode") ~= nil then 
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		MyPrint("NewKingdomRankCmd:handleReceive ... errorCode .." .. errorCode)
		return true
	end
	CCSafeNotificationCenter:call("postNotification", "refresh.kingdomwar.info", params)
	return true
end

function NewKingdomWarView_v2:create(data)
    local ret = NewKingdomWarView_v2.new()
    Drequire("game.NewKingdomWar.NewKingdomWarView_v2_ui"):create(ret, 0)
    if ret:initView(data) == false then
        return nil
    end
    return ret
end

function NewKingdomWarView_v2:initView( data )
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
	self.ui.m_allianceLabel:setString(getLang("138507"))
	self.ui.m_inTimeLabel:setString(getLang("138338"))

	-- local function laFunc(dictTable, dict)
 --        self:getDataBack(dictTable, dict)
	-- end
	-- MyPrint("PlayerSearchView:onOkBtnClick nickName", nickName)
	-- local cmd = Drequire("game.command.NewKingdonRankCmd").create(GET_NEW_KINGDOM_RANK, laFunc)
	local cmd = NewKingdomRankCmd2.create()
	cmd:send()
end

function NewKingdomWarView_v2:onEnter(  )
	self:setTitleName(getLang("138293"))
	registerScriptObserver(self, self.getDataBack, "refresh.kingdomwar.info")
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	local function updatefunc(dt) self:onEnterFrame2(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
	self.entry2 = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc2, 60.0, false))
end

function NewKingdomWarView_v2:onExit(  )
	unregisterScriptObserver(self, "refresh.kingdomwar.info")
	self:getScheduler():unscheduleScriptEntry(self.entry)
	self:getScheduler():unscheduleScriptEntry(self.entry2)

end


function NewKingdomWarView_v2:onEnterFrame(  )
	self.m_pursueTime  = self.m_pursueTime - 1
	MyPrint("m_pursueTime", self.m_pursueTime)
	self.m_remainTime = self.m_endTime - GlobalData:call("getTimeStamp")
	if self.m_remainTime >= 0 then -- 到达刷新时间刷新数据
		self.ui.m_overTimeLabel:setString(getLang("138297", format_time(self.m_remainTime)))
		if self.m_pursueTime < 0 then 
			local cmd = NewKingdomRankCmd2.create()
			cmd:send()
		end
	end

end

function NewKingdomWarView_v2:onEnterFrame2(  )
	local cmd = NewKingdomRankCmd2.create()
	cmd:send()
end

function NewKingdomWarView_v2:getDataBack( data )
	if nil == data then 
		return
	end
	local tbl = dictToLuaTable(data)
	dump(tbl, "NewKingdomWarView_v2:getDataBack tbl~~~")
	self.m_endTime = tonumber(tbl.endTime) / 1000
	self.m_remainTime = self.m_endTime - GlobalData:call("getTimeStamp") -- 王座战结束时间
	self.m_curId = tbl.curId -- 当前占领的Id


	if tbl.curServer then
		self.m_curServer = tbl.curServer -- 当前占领联盟所属server
	end
	self.m_curType = tbl.curType -- 当前占领类型：0个人，1联盟
	
	self.m_pursueTime = 100 
	self.m_listData = {}
	
	if tbl.list then
		for k,v in pairs(tbl.list) do
			self.m_listData[#self.m_listData + 1] = {
				type = v.type,
				id = v.id,
				name = v.name,
				rank = v.rank,
				icon = v.icon,
				server = v.server,
				score = v.score,
				curId = self.m_curId,
				picVer = v.picVer,
			}
			
		end
	end
	
	self.ui.m_overTimeLabel:setString(getLang("138297", format_time(self.m_remainTime)))
	if tbl.curName then
		self.m_curName = tbl.curName -- 当前占领的联盟(个人)名称
	-- else
	-- 	self.m_curName = getLang("110090") --无人占领
	end
	if nil == self.m_curName then
		self.ui.m_nowLabel:setString(getLang("138298", ""))
	else
		self.ui.m_nowLabel:setString(getLang("138298", self.m_curName))
	end
	
	-- self.ui.m_listTableView
	self.ui:setTableViewDataSource("m_listTableView", self.m_listData)
end

function NewKingdomWarView_v2:onTabButton1Click(  )
	self.ui.m_warLogNode:setVisible(true)
	self.ui.m_explainNode:setVisible(false)
	self.ui.m_tabButton1:setEnabled(false)
	self.ui.m_tabButton2:setEnabled(true)
end

function NewKingdomWarView_v2:onTabButton2Click(  )
	self.ui.m_warLogNode:setVisible(false)
	self.ui.m_explainNode:setVisible(true)
	self.ui.m_tabButton1:setEnabled(true)
	self.ui.m_tabButton2:setEnabled(false)
end

function NewKingdomWarView_v2:onTouchBegan(x,y)

end
function NewKingdomWarView_v2:onTouchEnded( x,y )
	
end
return NewKingdomWarView_v2
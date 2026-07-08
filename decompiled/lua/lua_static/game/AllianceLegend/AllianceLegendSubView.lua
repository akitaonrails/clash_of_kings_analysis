local AllianceLegendSubView = class("AllianceLegendSubView", function() return PopupBaseView:call("create") end)
AllianceLegendSubView.__index = AllianceLegendSubView

ViewStatus = { -- 界面所处状态
	Receive = 1, -- 未接受任务
	Abandon = 2, -- 任务进行中
	Deliver = 3, -- 任务已完成
	Failed = 4, -- 任务已过期
}
local AllianceLegendQuestCmd = class("AllianceLegendQuestCmd", LuaCommandBase)
function AllianceLegendQuestCmd:create(name, questId)
    MyPrint("AllianceLegendQuestCmd.create", name, questId)
    local ret = AllianceLegendQuestCmd.new()
    ret:initWithName(name)
    ret:putParam("taskId",CCString:create(questId))
    return ret
end

function AllianceLegendQuestCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("AllianceLegendQuestCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("alliance_legend_quest_refresh", params)
    return true
end



function AllianceLegendSubView:create(info)
	local view = AllianceLegendSubView.new()
	Drequire("game.AllianceLegend.AllianceLegendSubView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function AllianceLegendSubView:initView( info )
	-- dump(info, "AllianceLegendSubView:initView info = ")
	self.m_info = info
	self.m_questId = self.m_info.taskId
	self.m_status = ViewStatus.Receive
	-- if self.m_info.state == 0 then 
	if self.m_info.state == "0" then 
		self.m_status = ViewStatus.Receive
	elseif self.m_info.state == "1" then 
		self.m_status = ViewStatus.Abandon
	elseif self.m_info.state == "2" then
		self.m_status = ViewStatus.Deliver
	elseif self.m_info.state == "3" then 

	elseif self.m_info.state == "4" then 
		self.m_status = ViewStatus.Failed
	elseif self.m_info.state == "5" then 
		self.m_status = ViewStatus.Failed
	end
	self.m_icon = CCCommonUtilsForLua:getPropById(self.m_questId, "icon")
	local endTime = tonumber(CCCommonUtilsForLua:getPropById(self.m_questId, "time"))
	local curTime = getTimeStamp()
	local remainTime = endTime - curTime
    local spr = CCLoadSprite:call("createSprite", self.m_icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_QUEST)
	-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
	self.ui.m_headNode:removeAllChildren()
	self.ui.m_headNode:addChild(spr)
	local name = CCCommonUtilsForLua:getPropById(self.m_questId, "name")
	self.ui.m_questNameLabel:setString(getLang(name))
	local description = CCCommonUtilsForLua:getPropById(self.m_questId, "description")
	local goal = CCCommonUtilsForLua:getPropById(self.m_questId, "para2")
	self.ui.m_questDesLabel:setString(getLang(description, goal))
	self.ui.m_rewardLabel:setString(getLang("160672"))
	local score = CCCommonUtilsForLua:getPropById(self.m_questId, "score")
	self.ui.m_rewardNumLabel:setString("+"..tostring(score))


	if self.m_status == ViewStatus.Receive then 
		self.ui.m_protext:setString(CC_SECTOA(tonumber(CCCommonUtilsForLua:getPropById(self.m_questId, "time"))*60))
		self.ui.m_progress:setScaleX(1)
	elseif self.m_status ~= ViewStatus.Receive then 
		local receiveTime = tonumber(self.m_info.receiveTime)
		local now = getTimeStamp()
		self.m_questTime = tonumber(CCCommonUtilsForLua:getPropById(self.m_questId, "time"))*60
		if receiveTime and self.m_questTime then 
			self.m_endTime = receiveTime / 1000 + self.m_questTime
			if self.m_endTime - now > 0 then
				self.ui.m_protext:setString(CC_SECTOA(self.m_endTime - now))
				self.ui.m_progress:setScaleX((self.m_endTime - now) / self.m_questTime)
			else
				self.ui.m_protext:setString(CC_SECTOA(0))
				self.ui.m_progress:setScaleX(0)
			end
		end
		-- self.ui.m_protext:setString()
	end
	self.ui.m_titleLabel:setString(getLang("160684"))
	local progressNum = self.m_info.num
	if progressNum then
		self.ui.m_progressTxt:setString(progressNum .. "/" .. goal)
		self.ui.m_progress1:setScaleX(progressNum / goal)
	else 
		self.ui.m_progressTxt:setString("0" .. "/" .. goal)
		self.ui.m_progress1:setScaleX(0 / goal)
	end

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
	if eventType == "began" then
		return self:onTouchBegan(x, y)
	-- elseif eventType == "moved" then  
	-- 	return self:onTouchMoved(x, y)  
	else  
		return self:onTouchEnded(x, y)  
	end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self:refreshView()
end

function AllianceLegendSubView:refreshView()
	if self.m_status == ViewStatus.Receive then
		self.ui.m_receiveNode:setVisible(true)
		self.ui.m_failedNode:setVisible(false)
		self.ui.m_deliverNode:setVisible(false)
		self.ui.m_abandonNode:setVisible(false) 
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local memberRank = allianceInfo:getProperty("rank")
		-- MyPrint("234234234324", memberRank)
		if memberRank < 4 then 
			self.ui.m_startBtn:setPositionX(0)
			self.ui.m_removeBtn:setVisible(false)
		end
		if self.m_info.curTaskId ~= "" then 
			if self.m_info.curTaskId ~= self.m_questId then
				self.ui.m_startBtn:setEnabled(false)
			end
		end
	elseif self.m_status == ViewStatus.Abandon then 
		self.ui.m_receiveNode:setVisible(false)
		self.ui.m_failedNode:setVisible(false)
		self.ui.m_deliverNode:setVisible(false)
		self.ui.m_abandonNode:setVisible(true) 
	elseif self.m_status == ViewStatus.Deliver then 
		self.ui.m_receiveNode:setVisible(false)
		self.ui.m_failedNode:setVisible(false)
		self.ui.m_deliverNode:setVisible(true)
		self.ui.m_abandonNode:setVisible(false) 
	elseif self.m_status == ViewStatus.Failed then 
		self.ui.m_receiveNode:setVisible(false)
		self.ui.m_failedNode:setVisible(true)
		self.ui.m_deliverNode:setVisible(false)
		self.ui.m_abandonNode:setVisible(false) 
		self.ui.m_endTimeLabel2:setString(getLang("150889", CC_SECTOA(0)))
		self.ui.m_barNode:setVisible(false)
	end
end


function AllianceLegendSubView:onStartBtnClick( )
	local function fun(  )
		local cmd = AllianceLegendQuestCmd:create("alliancebounty.accept", self.m_questId)
		cmd:send()
		CCSafeNotificationCenter:postNotification("alliance_legend_view_refresh")
        self:call("closeSelf")
    end
    local dia = YesNoDialog:call("show", getLang("160649"), cc.CallFunc:create(fun))
    dia:call("showCancelButton")	
end

function AllianceLegendSubView:onRemoveBtnClick( )
	local function fun(  )
		local cmd = AllianceLegendQuestCmd:create("alliancebounty.del", self.m_questId)
		cmd:send()
        self:call("closeSelf")
    end
    local dia = YesNoDialog:call("show", getLang("160663"), cc.CallFunc:create(fun))
    dia:call("showCancelButton")
end

function AllianceLegendSubView:onRewardBtnClick( )
	-- local function fun(  )
	local cmd = AllianceLegendQuestCmd:create("alliancebounty.complete")
	cmd:send()
    self:call("closeSelf")
    --点击任务提交之后，角标取消显示
    GlobalData:call("shared"):setProperty("allianceLegendComplete", false)
    -- end
    -- local dia = YesNoDialog:call("show", getLang("160663"), cc.CallFunc:create(fun))
    -- dia:call("showCancelButton")
end

function AllianceLegendSubView:onAbandonBtnClick(  )
	local function fun(  )
		local cmd = AllianceLegendQuestCmd:create("alliancebounty.cancel", self.m_questId)
		cmd:send()
        self:call("closeSelf")
    end
    local dia = YesNoDialog:call("show", getLang("160726"), cc.CallFunc:create(fun))
    dia:call("showCancelButton")
end

function AllianceLegendSubView:onAbandonBtn2Click(  )
	local function fun(  )
		local cmd = AllianceLegendQuestCmd:create("alliancebounty.cancel", self.m_questId)
		cmd:send()
        self:call("closeSelf")
    end
    local dia = YesNoDialog:call("show", getLang("160726"), cc.CallFunc:create(fun))
    dia:call("showCancelButton")
end

function AllianceLegendSubView:updateTime( dt )
	local now = getTimeStamp()
	-- local receiveTime = tonumber(self.m_info.receiveTime)
	if self.m_status ~= ViewStatus.Receive or self.m_status ~= ViewStatus.Failed then 
		if self.m_endTime then 
			if self.m_endTime - now > 0 then
				self.ui.m_protext:setString(CC_SECTOA(self.m_endTime - now))
				self.ui.m_progress:setScaleX((self.m_endTime - now) / self.m_questTime)
			else
				self.ui.m_protext:setString(CC_SECTOA(0))
				self.ui.m_progress:setScaleX(0)
				self.ui.m_receiveNode:setVisible(false)
				self.ui.m_failedNode:setVisible(true)
				self.ui.m_deliverNode:setVisible(false)
				self.ui.m_abandonNode:setVisible(false) 
				self.ui.m_endTimeLabel2:setString(getLang("150889", CC_SECTOA(0)))
				self.ui.m_barNode:setVisible(false)
				self.m_status = ViewStatus.Failed
			end
		end
	end
end

function AllianceLegendSubView:onTouchBegan( x,y )
	return true
end

function AllianceLegendSubView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end


function AllianceLegendSubView:onEnter(  )
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function AllianceLegendSubView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

return AllianceLegendSubView

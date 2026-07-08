local AllianceLegendCell = class("AllianceLegendCell", function()
        return cc.Layer:create()
    end
)

AllianceLegendCell.__index = AllianceLegendCell


function AllianceLegendCell:create(idx)
	local cell = AllianceLegendCell.new()
	Drequire("game.AllianceLegend.AllianceLegendCell_ui"):create(cell)
	if cell:initView(idx) == false then
      return nil
    end
	return cell 
end

function AllianceLegendCell:initView( idx )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false) 
	return true
end

function AllianceLegendCell:refreshCell( info, idx )
	self.m_idx = idx
	self.m_info = info 
	self.m_requestId = self.m_info.taskId
	self.m_state = self.m_info.state
	self.m_receiveTime = self.m_info.receiveTime
	self.m_curScore = self.m_info.score
	self.m_color = CCCommonUtilsForLua:getPropById(self.m_requestId, "color")
	self.m_name = CCCommonUtilsForLua:getPropById(self.m_requestId, "name")
	
	self.m_status = tonumber(self.m_info.state)
	

	self.m_description = "+" .. CCCommonUtilsForLua:getPropById(self.m_requestId, "score")
	local questRefreshTime = AllianceLegendManager:getQuestRefreshTime()
	self.m_endTime = self.m_info.receiveTime/1000 + questRefreshTime * 60
	local remainTime = self.m_endTime - getTimeStamp()
	if remainTime > 0 then 
		self.ui.m_timeCountLabel:setString(getLang("115824", CC_SECTOA(remainTime)))
	end
	self.ui.m_descTxt:setString(self.m_description)

	if self.m_status ~= 0 then 
		self.ui.m_receiveNode:setVisible(false)
		self.ui.m_goingNode:setVisible(true)
		self.ui.m_quality:setVisible(false)
		self:setNameTxtColor("1")
		self.m_icon = "AlliancePoint_task_icon"
		self.ui.m_nameTxt:setString(getLang("160870"))
	else
		self.ui.m_receiveNode:setVisible(true)
		self.ui.m_goingNode:setVisible(false)
		self.ui.m_quality:setVisible(true)
		self:setNameTxtColor(self.m_color)
		local frame = CCLoadSprite:call("getSF", self:getQualitySpPath(self.m_color))
		if frame then
			self.ui.m_quality:setSpriteFrame(frame)
		end
		self.m_icon = CCCommonUtilsForLua:getPropById(self.m_requestId, "icon")
		self.ui.m_nameTxt:setString(getLang(self.m_name,CCCommonUtilsForLua:getPropById(self.m_requestId, "para2")))
	end

	
    local spr = CCLoadSprite:call("createSprite", self.m_icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_QUEST)
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_headNode:addChild(spr)
    self.ui.m_indexLabel:setString(tostring(self.m_idx)+1)
end

function AllianceLegendCell:onGoToBtnClick( )
	
end

function AllianceLegendCell:getQualitySpPath(color)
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

function AllianceLegendCell:setNameTxtColor(color)
	if color == "1" then
		self.ui.m_nameTxt:setColor(cc.c3b(184, 172, 132))
	elseif color == "2" then
		self.ui.m_nameTxt:setColor(cc.c3b(124, 187, 148))
	elseif color == "3" then
		self.ui.m_nameTxt:setColor(cc.c3b(61, 164, 198))
	elseif color == "4" then
		self.ui.m_nameTxt:setColor(cc.c3b(156, 100, 174))
	elseif color == "5" then
		self.ui.m_nameTxt:setColor(cc.c3b(208, 124, 68))
	elseif color == "6" then
		self.ui.m_nameTxt:setColor(cc.c3b(237, 213, 56))
	else
		self.ui.m_nameTxt:setColor(cc.c3b(184, 172, 132))
	end
end


function AllianceLegendCell:update( dt )
	-- MyPrint("AllianceLegendCell:update(", self.m_endTime, getTimeStamp())
	if self.m_status ~= 0 then 
		local remainTime = self.m_endTime - getTimeStamp()
		if remainTime > 0 then 
			self.ui.m_timeCountLabel:setString(getLang("115824", CC_SECTOA(remainTime)))
			self.ui.m_timeCountLabel:setVisible(true)
		else
			self.ui.m_timeCountLabel:setVisible(false)
			local cmd = Drequire("game.command.AllianceLegendListCmd"):create()
			cmd:send()
		end
	end
end

function AllianceLegendCell:onTouchBegan( x,y )
	self.m_touchPoint = ccp(x,y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return true
	end
end
function AllianceLegendCell:onTouchEnded( x,y )
	if math.abs(self.m_touchPoint.y - y) < 30 and isTouchInside(self.ui.m_touchNode, x, y)  then
		if self.m_status == 0 then 
			local view = Drequire("game.AllianceLegend.AllianceLegendSubView"):create(self.m_info)
			PopupViewController:addPopupView(view)
		else
			YesNoDialog:show(getLang("160653"))
		end
	end
end

function AllianceLegendCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function AllianceLegendCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end



return AllianceLegendCell
--英雄BP按钮
local HeroBPBtnCell = class("HeroBPBtnCell", function()
	return CCTableViewCell:new() 
end)

local default_ccb_ui = "game.HeroBP.HeroBPBtnCell_ui"
function HeroBPBtnCell:ctor(ccb_ui,size)
	local ccb_ui = ccb_ui or default_ccb_ui

	Drequire(ccb_ui):create(self, 0,size)
end

function HeroBPBtnCell:create(size)
	local view = HeroBPBtnCell.new(default_ccb_ui,size)
	if view:initView() then
		return view
	end
end

function HeroBPBtnCell:initView()

	self.ctrl = require("game.HeroBP.HeroBPController").getInstance()
  
	return true
end

function HeroBPBtnCell:onEnter( )
	

end

function HeroBPBtnCell:onExit()
	if self.entry then
	   self:getScheduler():unscheduleScriptEntry(self.entry)
	    self.entry = nil
	end
end

function HeroBPBtnCell:refreshCell(info, idx)
	self.info = info
	self.ui.m_activityTitle:setString(info.title)
    self.ui.m_selectSp:setVisible(info.isSelect)
	--self:refreshTime()
	self:updateRedDot()
end



function HeroBPBtnCell:select( ... )
	self.ui.m_selectSp:setVisible(true)
end


function HeroBPBtnCell:refreshTime()
	
	
	local now = getTimeStamp()
	local startTime = self.ctrl.startTime or 0
	local endTime = self.info.endTime or 0

	if startTime <= now and now < endTime then -- 进行中
	   ---开启倒计时
       if not self.entry then
         self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		         self:onUpdateTime(dt)
	        end, 1, false))
	     self:onUpdateTime(0)
	   end
	

	elseif startTime < endTime and endTime <= now then -- 已结束
		self.ui.m_activityTips:setString(getLang("4249604"))
	else -- 未开始或者没有数据
		if self.entry then
			 self:getScheduler():unscheduleScriptEntry(self.entry)
	        self.entry = nil
		end
	   
		self.ui.m_activityTips:setString(getLang("4249603"))
	end
	
end

function HeroBPBtnCell:onUpdateTime(dt)
	local leftTime = self.info.endTime - getTimeStamp()
	if leftTime > 0 then
		self.ui.m_activityTips:setString(CC_SECTOA(leftTime))
	else
		self.ui.m_activityTips:setString(getLang("4249604")) -- 已结束

	end
	
end

function HeroBPBtnCell:updateRedDot()
	local redDotNum = self.info.redDot
	if redDotNum > 0 then
		self.ui.m_redDotNode:setVisible(true)
		self.ui.m_redDotLabel:setString(tostring(redDotNum))
	else
		self.ui.m_redDotNode:setVisible(false)
	end
end

return HeroBPBtnCell

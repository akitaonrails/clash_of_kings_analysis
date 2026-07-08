---凯旋巡礼 buff提示
local FestivalActMatchTip = class("FestivalActMatchTip", function( )
	  return PopupBaseView:create()
end)

function FestivalActMatchTip:ctor(data)

  
	self.ctl = require("game.FestivalActivities.FestivalActMatchCtr").getInstance()
end

function FestivalActMatchTip:create(data)
	local view = FestivalActMatchTip.new(data)
	
	Drequire("game.FestivalActivities.FestivalActMatchTip_ui"):create(view, 0)
    if view:initNode(data) then return view end
end

function FestivalActMatchTip:initNode(data )
	self.data = data
	if data.title then
	   self.ui.m_titleTTF:setString(getLang(data.title))
	end
	if data.buffs then
		self.ui:setTableViewDataSource("m_tableView",  data.buffs)
	end
	
	if data.endTime then
		if  data.endTime >  getWorldTime() then
			if self.entry1 == nil then
				self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
					self:onUpdateTime(dt)
						end, 1, false))
			end
			self:onUpdateTime(0)
		else
			if self.entry1 then
				self:getScheduler():unscheduleScriptEntry(self.entry1)
				self.entry1 = nil
			end
		end
		
	end

	
	return true
end


function FestivalActMatchTip:onUpdateTime(dt)
	if self.data.endTime -  getWorldTime() > 0 then
		self.ui.m_lbTime:setString(getLang("671408").. CC_SECTOA(self.data.endTime - getWorldTime()) )
	else
		-- body
		self.ui.m_lbTime:setString("")
	end
end


function FestivalActMatchTip:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end
function FestivalActMatchTip:onCloseButtonClick( ... )
	 PopupViewController:call("removePopupView", self)
end
function FestivalActMatchTip:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end



function FestivalActMatchTip:onEnter( )
   
end
function FestivalActMatchTip:onExit( )
	if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end 
end


return FestivalActMatchTip
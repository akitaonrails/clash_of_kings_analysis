--[[ 
	战损玩家促活活动-抽奖记录界面
	2019.4.3	Awen
 ]]
local TurntableRecordView = class("TurntableRecordView",
    function()
        return PopupBaseView:create()
    end)
TurntableRecordView.__index = TurntableRecordView

function TurntableRecordView.create(data)
	local view = TurntableRecordView.new()
	Drequire("game.activity.Turntable.TurntableRecordView_ui"):create(view, 1)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function TurntableRecordView:initView(data)
	dump(data, "TurntableRecordView:initView")
	function onTouch(eventType, x, y)  
		if eventType == "began" then  
			return self:onTouchBegan(x, y)  
		elseif eventType == "moved" then  
			return self:onTouchMoved(x, y)  
		else
			return self:onTouchEnded(x, y)  
		end
	end
	self:setTouchEnabled(true)
	self:registerScriptTouchHandler(onTouch) 

	self.ui:setTableViewDataSource("m_tableView", data)
	return true
end

-- 点击关闭
function TurntableRecordView:onClickBtnClose( )
	self:closeSelf()
end

function TurntableRecordView:onTouchBegan(x, y)
	self.touch_x = x
	self.touch_y = y
	return true
end

function TurntableRecordView:onTouchMoved(x, y)
end

function TurntableRecordView:onTouchEnded(x, y)
	if (not touchInside(self.ui.m_bg, x, y)) and (not touchInside(self.ui.m_bg, self.touch_x, self.touch_y)) then
		self:onClickBtnClose()
	end
end

return TurntableRecordView
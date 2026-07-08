local NewDailyActiveFrameView = class("NewDailyActiveFrameView",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveFrameView.__index = NewDailyActiveFrameView

function NewDailyActiveFrameView:create()
	local view = NewDailyActiveFrameView.new()
	Drequire("game.NewDailyActive.NewDailyActiveFrameView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function NewDailyActiveFrameView:initView()
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		local view = Drequire("game.NewDailyActive.NewDailyActiveView"):create(self.ui.m_dailyListNode:getContentSize())
		self.ui.m_dailyListNode:addChild(view)

		return true
	end

	return false
end

return NewDailyActiveFrameView
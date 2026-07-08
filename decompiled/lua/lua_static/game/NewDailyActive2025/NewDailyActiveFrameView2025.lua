local NewDailyActiveFrameView2025 = class("NewDailyActiveFrameView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveFrameView2025.__index = NewDailyActiveFrameView2025

function NewDailyActiveFrameView2025:create()
	local view = NewDailyActiveFrameView2025.new()
	utils.getExtendClass( 'Template_ui' ):create(self,'NewDailyActiveFrameView2.ccbi',0,nil,true)
	if view:initView() then
		return view
	end
end

function NewDailyActiveFrameView2025:initView()
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		local view = Drequire("game.NewDailyActive2025.NewDailyActiveView2025"):create(self.ui.m_dailyListNode:getContentSize())
		self.ui.m_dailyListNode:addChild(view)

		return true
	end

	return false
end

return NewDailyActiveFrameView2025
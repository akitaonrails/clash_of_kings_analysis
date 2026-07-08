-- @Author: tangwen
-- @Date:   2019-06-06 17:11:57
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-24 11:09:22

local RaceInterduce = class("RaceInterduce", function()
    return PopupBaseView:create()
end)

function RaceInterduce:ctor()
end
   

function RaceInterduce:create()
    local view = RaceInterduce.new()
    Drequire("game.tournament.RaceInterduce_ui"):create(view, 0)
    if view:initView() then return view end
end

function RaceInterduce:onEnter()

end

function RaceInterduce:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RaceInterduce:onExit()
  
end

function RaceInterduce:initView()

	local stringTbl = TournamentControllerInst:getStringTbl()
	local staticTextArr = {
		{self.ui.m_titleTxt,stringTbl.GuiZeShuoming},
		{self.ui.m_contentTxt,stringTbl.GuiZeNeiRong},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	self:registerTouchFuncs()
    return true
end


function RaceInterduce:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function RaceInterduce:onTouchMoved(x, y)

end

function RaceInterduce:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

return RaceInterduce
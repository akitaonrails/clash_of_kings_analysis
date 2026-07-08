-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-28 16:12:35

local NaFuRecord = class("NaFuRecord", function()
    return PopupBaseView:create()
end)

function NaFuRecord:ctor()
end
   

function NaFuRecord:create(res)
    local view = NaFuRecord.new()
    Drequire("game.activity.GoldBasin.NaFuRecord_ui"):create(view, 0)
    if view:initView(res) then return view end
end

function NaFuRecord:onEnter()

end

function NaFuRecord:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NaFuRecord:onExit()
  
end

function NaFuRecord:initView(res)

	self.ui:setTableViewDataSource("m_contentTable", res.recordArray)


	self.ui.m_titleTxt:setString(getLang("176885"))

	self:registerTouchFuncs()
    return true
end

function NaFuRecord:onTouchBegan( x,y )
	if x < 1 and y < 1 then
		return
	end
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function NaFuRecord:onTouchMoved(x, y)

end

function NaFuRecord:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

return NaFuRecord
--远征结果玩家登陆领奖提示 当天首次登录弹
local FortressResultLoginPopView = class("FortressResultLoginPopView", function( )
	  return PopupBaseView:create()
end)

function FortressResultLoginPopView:create(isSelfWin)
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
	local view = FortressResultLoginPopView.new()
	Drequire("game.fortress.FortressResultLoginPopView_ui"):create(view, 0)
	
	if view:initNode(isSelfWin) then return view end
end

function FortressResultLoginPopView:initNode( isSelfWin)
    registerTouchHandler(self)	  
	self.ui.m_sprYin:setVisible(not isSelfWin)
	self.ui.m_sprJin:setVisible(isSelfWin)
	return true
end

function FortressResultLoginPopView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FortressResultLoginPopView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		self:onClickClose()
	end
end

function FortressResultLoginPopView:onClickGo( ... )
	ActivityController.getInstance():openActUI("57155")
	PopupViewController:call("removePopupView", self)
end 


function FortressResultLoginPopView:onClickClose( ... )
	-- body

   PopupViewController:call("removePopupView", self)
end

return FortressResultLoginPopView
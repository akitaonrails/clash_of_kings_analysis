---昔日巨龙王者界面 排行榜奖励界面
local FestivalActDragonRewardView = class("FestivalActDragonRewardView", function()
    return PopupBaseView:create()
end)

function FestivalActDragonRewardView:ctor(data, ccb_ui)
    ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActDragonRewardView_ui"
	Drequire(ccb_ui):create(self, 0)
	self.data = data
end

function FestivalActDragonRewardView:create(data,ccb_ui)
	local node = FestivalActDragonRewardView.new(data, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActDragonRewardView:initNode( )
    registerTouchHandler(self)	  
  
    if self.data.title then
        self.ui.m_lbTitle:setString(getLang(self.data.title))
    end
    if self.data.subTitle then
        self.ui.m_lbDesc:setString(getLang(self.data.subTitle))
    end
    if self.data.list then
        self.ui:setTableViewDataSource("m_listTableView", self.data.list)
    end
   
    return true
end
function FestivalActDragonRewardView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActDragonRewardView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end


function FestivalActDragonRewardView:onClickClose( ... )
	-- body
   PopupViewController:call("removePopupView", self)
end



return FestivalActDragonRewardView
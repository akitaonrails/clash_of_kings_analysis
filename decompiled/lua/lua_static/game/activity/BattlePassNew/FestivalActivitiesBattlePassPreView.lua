local FestivalActivitiesBattlePassPreView = class("FestivalActivitiesBattlePassPreView", function()
 return PopupBaseView:create() 
end)

local default_ccb_ui = "game.activity.BattlePassNew.FestivalActivitiesBattlePassPreView_ui"

function FestivalActivitiesBattlePassPreView:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller =  require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()

end

function FestivalActivitiesBattlePassPreView:create(actId, ccb_ui)

	self.actId = actId
	  CCLoadSprite:call("loadDynamicResourceByName", "57394_face")

	local node = FestivalActivitiesBattlePassPreView.new(actId, ccb_ui)
	registerTouchHandler(node)
    node:setTouchEnabled(true)
	if node:initNode() then return node end
 
end

function FestivalActivitiesBattlePassPreView:initNode( )	
  if not self.layerReward then   
    Dprint("m_nodeReward----",self.ui.m_nodeReward:getContentSize().width,self.ui.m_nodeReward:getContentSize().height)     
    self.layerReward = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassRewards"):create(cc.size(self.ui.m_nodeReward:getContentSize().width,self.ui.m_nodeReward:getContentSize().height),self.controller)
    self.ui.m_nodeReward:addChild( self.layerReward)
    self.ui.m_TitleFree:setString(getLang("350260"))
    self.ui.m_TitlePay:setString(getLang("350261"))
  end     
  return true
end
function FestivalActivitiesBattlePassPreView:onTouchBegan(x, y)
    if touchInside(self.ui.m_buildBG, x, y) then
        return false
    end
    return true
end

function FestivalActivitiesBattlePassPreView:onTouchMoved(x, y)

end
function FestivalActivitiesBattlePassPreView:onTouchEnded(x, y)
	PopupViewController:call("goBackPopupView")	-- body
end
function FestivalActivitiesBattlePassPreView:onClickBack()
	PopupViewController:call("goBackPopupView")	-- body
end

return FestivalActivitiesBattlePassPreView
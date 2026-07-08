local FestivalActivitiesBattlePassRankView = class("FestivalActivitiesBattlePassRankView", function()
 return PopupBaseView:create() 
end)

local default_ccb_ui = "game.activity.BattlePassNew.FestivalActivitiesBattlePassRankView_ui"

function FestivalActivitiesBattlePassRankView:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	
end

function FestivalActivitiesBattlePassRankView:create(actId, ccb_ui)

	self.actId = actId
	  CCLoadSprite:call("loadDynamicResourceByName", "57394_face")

	local node = FestivalActivitiesBattlePassRankView.new(actId, ccb_ui)
	if node:initNode() then return node end
 
end

function FestivalActivitiesBattlePassRankView:initNode( )	
 
  return true
end
return FestivalActivitiesBattlePassRankView
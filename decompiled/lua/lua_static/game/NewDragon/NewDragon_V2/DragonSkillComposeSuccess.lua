--一道具碎片合成龙技能 成功界面
--
local DragonSkillComposeSuccess = class("DragonSkillComposeSuccess", function( )
	  return PopupBaseView:create()
end)
function DragonSkillComposeSuccess:ctor(data)
   self.data = data
   
end

function DragonSkillComposeSuccess:create(data)

	CCLoadSprite:call("loadDynamicResourceByName", "DragonSoulTreasure_face")
    local view = DragonSkillComposeSuccess.new(data)
	Drequire("game.NewDragon.NewDragon_V2.DragonSkillComposeSuccess_ui"):create(view, 0)
	
	if view:initNode() then return view end
end

function DragonSkillComposeSuccess:initNode( )
	if not self.data then
		return false
	end
    registerTouchHandler(self)	  
	-- local controller = require("game.NewDragon.NewDragon_V2.DragonSoulTreasureCtr").getInstance()	
	-- controller:createDragonSkillInfoShow(self.dragonSkillId, 110, self.ui.m_nodeItem,true)
	
	local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
	item:refreshCell( self.data)
	item:setAnchorPoint(ccp(0.5, 0.5))
	item:setScale(1.5)
	self.ui.m_nodeItem:addChild(item)
    return true
end


function DragonSkillComposeSuccess:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function DragonSkillComposeSuccess:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function DragonSkillComposeSuccess:onEnter( ... )
	
end
function DragonSkillComposeSuccess:onExit( ... )

end
function DragonSkillComposeSuccess:onClickClose( ... )
   PopupViewController:call("removePopupView", self)
end
function DragonSkillComposeSuccess:onClickOKBtn( ... )
    --跳转到龙技能背包
    DragonManager.openDragonBag()
    PopupViewController:call("removePopupView", self)
end
return DragonSkillComposeSuccess

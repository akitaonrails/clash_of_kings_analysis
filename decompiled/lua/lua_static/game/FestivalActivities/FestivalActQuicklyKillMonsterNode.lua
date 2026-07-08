
local FestivalActQuicklyKillMonsterNode = class("FestivalActQuicklyKillMonsterNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActQuicklyKillMonsterNode_ui"



function FestivalActQuicklyKillMonsterNode:ctor(actId, ccb_ui)

	ccb_ui = ccb_ui or default_ccb_ui
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId

	self.controller = require("game.FestivalActivities.FestivalActivitiesKillMonsterController").getInstance()
	self:initBase()
	
end

function FestivalActQuicklyKillMonsterNode:create(actId, ccb_ui)
	local node = FestivalActQuicklyKillMonsterNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActQuicklyKillMonsterNode:initNode( )
	return true
end

function FestivalActQuicklyKillMonsterNode:initBase()
	
	local bgSF = self.actObj ~= nil and self.actObj:getAdFrame()  or nil

	local bg = nil
	if  bgSF then		 
		bg = cc.Sprite:createWithSpriteFrame(bgSF)
		
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.7)
	end		
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)

	--self.controller:reqData(self.actId)
	--local title = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para3")
    --self.ui.m_lb1:setString(getLang(title))

	---创建宝箱特效
	self:addParticle()
	
end
function FestivalActQuicklyKillMonsterNode:refreshUI()


    self.ui.m_boxClose:setVisible(not self.ctrl.isGetReward)
	self.ui.m_sprRed:setVisible( not self.ctrl.isGetReward)
	self.ui.m_boxOpen:setVisible( self.ctrl.isGetReward)
	self.ui.m_boxEffect:setVisible( not self.ctrl.isGetReward)
	self.ui.m_lbGetRewad:setVisible( self.ctrl.isGetReward)

end

function FestivalActQuicklyKillMonsterNode:addParticle( )
	-- 显示可领取特效
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.ui.m_boxEffect:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.ui.m_boxEffect1:addChild(particle2)
end
function FestivalActQuicklyKillMonsterNode:onClickGetBoxBtn()
	  self.ctrl:reqGetReward()
end

function FestivalActQuicklyKillMonsterNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActQuicklyKillMonsterNode_refresh")
end

function FestivalActQuicklyKillMonsterNode:onExit()
	unregisterScriptObserver(self, "FestivalActQuicklyKillMonsterNode_refresh")
	
	
end

function FestivalActQuicklyKillMonsterNode:onClickGo()
	local view = Drequire("game.activity.AllianceQuicklyKillMonster.AllianceQuicklyKillMonsterView"):create()
	if view then
		PopupViewController:addPopupInView(view)
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")
	end
	
end


function FestivalActQuicklyKillMonsterNode:onClickDetailBtn( ... )
	local view = Drequire('game.CommonPopup.RankActComponent.RankActInfoView').create(self.actId)
    PopupViewController:addPopupView(view)
end
return FestivalActQuicklyKillMonsterNode

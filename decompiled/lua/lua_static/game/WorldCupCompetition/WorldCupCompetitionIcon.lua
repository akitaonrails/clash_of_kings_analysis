-- 世界杯竞赛入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local WorldCupCompetitionIcon = class("WorldCupCompetitionIcon",superClass)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
MSG_UPDATE_WorldCup_MAIN = "update_world_cup_main"

function WorldCupCompetitionIcon.create(iconSize, contentSize)
    local view = WorldCupCompetitionIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function WorldCupCompetitionIcon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(85,85)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)

	self:onSceneChanged(SCENE_ID_MAIN)
	return true
end


function WorldCupCompetitionIcon:refreshUI()
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCupCompetition_face")
	local icon = getSafeSprite("wwc_icon_05.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end
	
	local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 1))
	timeBg:setScaleX(0.8)
	timeBg:setScaleY(1)
    self:addChild(timeBg)

    local nameStr = WorldCupCompetitionCtl:getActName()
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -12))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
   -- utils.attachBgToLabel(labelName)
	
	local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN)

	self:updateRedTip()
end

function WorldCupCompetitionIcon:onSceneChanged(sceneId)
	local bNeed = true
	local needLv = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", WorldCupCompetitionCtl:getActId(), "needLv")
    if not string.isNilOrEmpty(needLv) then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if tonumber(needLv) > mainCityLv then
            bNeed = false
        end
    end
	self:setVisible(sceneId == SCENE_ID_MAIN and bNeed)
end

function WorldCupCompetitionIcon:touchEvent()
	WorldCupCompetitionCtl:showPopView()
end

function WorldCupCompetitionIcon:updateRedTip()
	-- if not self.redSpr then
	-- 	self.redSpr =  getSafeSprite("mail_unread_Icon.png")
	-- 	self:addChild(self.redSpr)
	-- 	self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
	-- 	self.redSpr:setScale(0.5)
	-- 	self.redSpr:setZOrder(99)
	-- end
    --self.redSpr:setVisible(WorldCupCompetitionCtl:getIconRedVisible())
end

function WorldCupCompetitionIcon:onEnter()
	local function updateRedTipCnt(ref)
		self:updateRedTip()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_UPDATE_WorldCup_MAIN)
end

function WorldCupCompetitionIcon:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_UPDATE_WorldCup_MAIN)
end

return WorldCupCompetitionIcon

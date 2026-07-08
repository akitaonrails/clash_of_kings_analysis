-- 联盟锦标赛入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local ConferenceTournamentUIEnterIcon = class("ConferenceTournamentUIEnterIcon",superClass)

function ConferenceTournamentUIEnterIcon.create(iconSize, contentSize)
    local view = ConferenceTournamentUIEnterIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function ConferenceTournamentUIEnterIcon:initView(iconSize, contentSize)
	self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	return true
end

function ConferenceTournamentUIEnterIcon:onEnterFrame(dt)

end

function ConferenceTournamentUIEnterIcon:refreshUI()
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(bg)

	CCLoadSprite:call("loadDynamicResourceByName", "ConferenceTournament_face")
    local icon = getSafeSprite("CTF_36.png", "dragonBattleBtn.png")
    icon:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(icon)

    self.t_name = cc.LabelTTF:create(getLang("52248326"), "Helvetica", 16)	--52248326=CAT
    self.t_name:setPosition(ccp(halfWidth,  2))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(halfWidth, halfHeight)) 
			self:addChild(particle)
		end
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    local cityLimit = self.ctCtrl.casleLevelLimit
	if cityLimit 
		and mainCityLv >= cityLimit 
		and playerInfo:call("isInAlliance") then
		self.ctCtrl:addCTRedPot(self, ccp(self.m_iconSize.width-10, self.m_iconSize.height-10))
		utils.requestServer('allianceTournament.getMainView', nil, nil, function ( tbl )
			-- dump( tbl, 'allianceTournament.getMainView,,,' , 10)
			self.ctCtrl:updateCTRedPotData(tbl)
			self.ctCtrl:updateCTRedPotStatus()
		end )
    end

	self:setVisible(true)
end

function ConferenceTournamentUIEnterIcon:updateCTRedPotStatus()
	self.ctCtrl:updateCTRedPotStatus()
end

function ConferenceTournamentUIEnterIcon:onEnter()
	registerScriptObserver(self, self.updateCTRedPotStatus, "MsgUpdateCTRedPot")
end

function ConferenceTournamentUIEnterIcon:onExit()
	unregisterScriptObserver(self, "MsgUpdateCTRedPot")
end

function ConferenceTournamentUIEnterIcon:touchEvent()
	local view = Drequire("game.ConferenceTournament.ConferenceTournamentEntranceView"):create()
	PopupViewController:addPopupInView(view)
end

function ConferenceTournamentUIEnterIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end

return ConferenceTournamentUIEnterIcon
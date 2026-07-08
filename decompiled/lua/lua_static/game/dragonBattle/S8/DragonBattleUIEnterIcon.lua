local superClass = require("game.CommonPopup.UiCompoentIcon")
local DragonBattleUIEnterIcon = class("DragonBattleUIEnterIcon",superClass)

function DragonBattleUIEnterIcon.create(iconSize, contentSize)
    local view = DragonBattleUIEnterIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

-- function DragonBattleUIEnterIcon:ctor()

-- end

function DragonBattleUIEnterIcon:initView(iconSize, contentSize)
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self.dbs11Ctrl:reqGetDragonBattleInfo()
	self:refreshUI()
	return true
end

function DragonBattleUIEnterIcon:onEnterFrame(dt)

end

function DragonBattleUIEnterIcon:refreshUI()
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(bg)

	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    local icon = getSafeSprite("DBSE_icon_enter11.png", "dragonBattleBtn.png")
    icon:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(icon)

	local labelName = cc.Marquee:createEasy(getLang("10200464"), {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)--10200464=巨龙战役
    labelName:setPosition(ccp(halfWidth,  -5))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(halfWidth, halfHeight)) 
			self:addChild(particle)
		end
	end

	self:setVisible(true)
end

function DragonBattleUIEnterIcon:touchEvent()
	self.dbs11Ctrl:showView()
    -- local view = Drequire("game.dragonBattle.S8.DragonBattleS8EntranceView"):create()
	-- PopupViewController:addPopupInView(view)
	LogController:sendUserBehaviorEvent("right", 1, "dragonBattle")
end

function DragonBattleUIEnterIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end

function DragonBattleUIEnterIcon:updateRedPoint(dict) 
	local tbl = dictToLuaTable(dict)
	if not table.isNilOrEmpty(tbl) then 
		self.dbs11Ctrl:updateBattleInfoRed(tbl)
	end

	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
	local totalRedCount = self.dbs11Ctrl:checkTotalRedPointCount()
	self.redSpr:setVisible(totalRedCount > 0)
end

function DragonBattleUIEnterIcon:onEnter()
	registerScriptObserver(self, self.updateRedPoint, "MsgDragonBattleUpdateRed")
end

function DragonBattleUIEnterIcon:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleUpdateRed")
end

return DragonBattleUIEnterIcon
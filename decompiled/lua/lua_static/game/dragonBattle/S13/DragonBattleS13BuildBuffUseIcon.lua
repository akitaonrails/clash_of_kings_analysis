-- 巨龙建筑buff使用入口
local DragonBattleS13BuildBuffUseIcon = class("DragonBattleS13BuildBuffUseIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local DragonBattleS13Controller =  require("game.dragonBattle.S13.DragonBattleS13Controller")

function DragonBattleS13BuildBuffUseIcon.create(nodeSize, contentSize)
    local view = DragonBattleS13BuildBuffUseIcon.new(nodeSize) 
    if view:initView(nodeSize, contentSize) then  
        return view
    end

    return false
end

function DragonBattleS13BuildBuffUseIcon:initView(nodeSize, contentSize)  
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.m_iconSize = nodeSize
    self:setContentSize(nodeSize)
    self:setVisible(false)

    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    self:addChild(bg)

    local crystalPic = self.dbs13ctrl:getCrystalPic()
    local icon = getSafeSprite(crystalPic, "ativity_icon_beiyong.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    icon:setScale(0.8)
    self.iconSpr = icon
    self:addChild(icon)

    local lockSpr = CCLoadSprite:createSprite("Common666_ICON_suo01.png")
    lockSpr:setPosition(nodeSize.width*0.5, nodeSize.height*0.5+8)
    lockSpr:setScale(0.65)
    self.lockSpr = lockSpr
    self:addChild(lockSpr)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 25)
    self:addChild(self.m_labelBg)

	local labelName = cc.Marquee:createEasy("", {x=0, y=0, width=70, height=25}, 16, 8)
    labelName:setPosition(ccp(nodeSize.width*0.5, nodeSize.height*0.5 - 25))
    labelName:setAnchorPoint(ccp(0.5, 0.5))
    labelName:setColor(cc.c3b(246, 232, 154))
    self.labelName = labelName
    self:addChild(labelName, 2)

    local particleNode = cc.Node:create()
    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			particleNode:addChild(particle)
		end
	end
    self.particleNode = particleNode
    self:addChild(particleNode)

    local sceneId = SceneController:call("getCurrentSceneId")
	self:updIconShow(sceneId)
	self:updateIcon()

    registerNodeEventHandler(self)
    return true
end

function DragonBattleS13BuildBuffUseIcon:updIconShow(sceneId)
    local _sceneId = sceneId or self.sceneId
    local open = self.dbs13ctrl:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUse)
    local unlockList = self.ctrl:getUnlockBuffList()
    local state = not table.isNilOrEmpty(unlockList)
    local show = _sceneId == SCENE_ID_WORLD and state
	self:setVisible(show)
    if show then
        self:updateIcon()
    end
end

function DragonBattleS13BuildBuffUseIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
	self:updIconShow(sceneId)
end

function DragonBattleS13BuildBuffUseIcon:touchEvent()
    local open = self.dbs13ctrl:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUse)
    if not open then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53139827"))
        return
    end
    local view = Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUseView"):create()
	PopupViewController:addPopupView(view)
end

function DragonBattleS13BuildBuffUseIcon:updateIcon()
    local open = self.dbs13ctrl:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUse)
    self.unlockTime = 0
    if not open then
        local curStage = self.dbs13ctrl.m_currentStage
        local unLockTime = self.dbs13ctrl:getConfigModel():getUnLockTimeAndStage(2,DragonBattleS13Controller.UnlockOpType.BuffUse,curStage,self.dbs13ctrl.m_stages)
        self.unlockTime = GlobalDataCtr.changeTime(atoi(unLockTime)/1000)
    end
    if self.labelName then
        -- local crystalValue = self.dbs13ctrl:getCrystalValue()
        -- self.labelName:setString(CC_ITOA_K(crystalValue))
        self.labelName:setString("")
    end
    if self.m_labelBg then
        self.m_labelBg:setVisible(false)
    end
    if self.lockSpr then
        self.lockSpr:setVisible(not open)
    end
    if self.iconSpr then
        CCCommonUtilsForLua:setSpriteGray(self.iconSpr, not self:getUseIconRedVisible())
    end
    if self.particleNode then
        self.particleNode:setVisible(open and self:getUseIconRedVisible())
    end
    self:onEnterFrame()
    -- self:updateRedTip()
end

function DragonBattleS13BuildBuffUseIcon:updateRedTip()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(self:getUseIconRedVisible())
end

function DragonBattleS13BuildBuffUseIcon:getUseIconRedVisible()
    if not self:isVisible() then
        return false
    end
    local unlockList = self.ctrl:getUnlockBuffList()
    if table.isNilOrEmpty(unlockList) then
        return false
    end
    local count = 0
    local itemNum = self.dbs13ctrl:getCrystalValue()
	for key, value in pairs(unlockList) do
		local buffInfo = self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(value.buffId)
		if buffInfo and itemNum > atoi(buffInfo.use_cost) then
            count = 1
            break
		end
	end
    return count > 0
end

function DragonBattleS13BuildBuffUseIcon:onEnterFrame(dt)
    if not self.unlockTime then return end
	local leftTime = self.unlockTime - getWorldTime()
	if leftTime > 0 then
		self:updateStamp()
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
	end
end

function DragonBattleS13BuildBuffUseIcon:updateStamp()
    local leftTime = self.unlockTime - getWorldTime()
    if leftTime >= 0 then
        self.labelName:setString(CC_SECTOA(leftTime))
        self.m_labelBg:setVisible(true)
    else
		self.labelName:setString("")
        self.m_labelBg:setVisible(false)
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function DragonBattleS13BuildBuffUseIcon:unlockBuffBack(dict)
	local sceneId = SceneController:call("getCurrentSceneId")
	self:updIconShow(sceneId)
end

function DragonBattleS13BuildBuffUseIcon:onEnter()
	local function updateRedTipCnt(ref)
		self:updateIcon()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_DBS13BuffUseIconRed_tip")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_DBS13UpdateCrystal")
    
    local function callback2() self:updIconShow() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "db.stage.change")

    registerScriptObserver(self, self.unlockBuffBack, "msg_DBS13UnlockBuff")
    self:onEnterFrame(0)
end

function DragonBattleS13BuildBuffUseIcon:onExit()
	-- CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_DBS13BuffUseIconRed_tip")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_DBS13UpdateCrystal")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "db.stage.change")
    unregisterScriptObserver(self, "msg_DBS13UnlockBuff")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

return DragonBattleS13BuildBuffUseIcon

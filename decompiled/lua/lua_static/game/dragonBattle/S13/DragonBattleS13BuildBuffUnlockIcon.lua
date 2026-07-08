-- 巨龙建筑buff解锁入口
local DragonBattleS13BuildBuffUnlockIcon = class("DragonBattleS13BuildBuffUnlockIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local DragonBattleS13Controller =  require("game.dragonBattle.S13.DragonBattleS13Controller")

function DragonBattleS13BuildBuffUnlockIcon.create(nodeSize, contentSize)
    local view = DragonBattleS13BuildBuffUnlockIcon.new(nodeSize) 
    if view:initView(nodeSize, contentSize) then  
        return view
    end

    return false
end

function DragonBattleS13BuildBuffUnlockIcon:initView(nodeSize, contentSize)  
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

    local icon = getSafeSprite("db_icon_kejiqiu.png", "ativity_icon_beiyong.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    icon:setScale(0.8)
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
    
    local sceneId = SceneController:call("getCurrentSceneId")
	self:updIconShow(sceneId)
    self:updateIcon()

    registerNodeEventHandler(self)

    return true
end

function DragonBattleS13BuildBuffUnlockIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
	self:updIconShow(sceneId)
end

function DragonBattleS13BuildBuffUnlockIcon:touchEvent()
    local open = self.dbs13ctrl:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUnlock)
    if not open then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53139827"))
        return
    end
    local view = Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUnlockView"):create()
	PopupViewController:addPopupView(view)
end

function DragonBattleS13BuildBuffUnlockIcon:updIconShow(sceneId)
    local _sceneId = sceneId or self.sceneId
    local open = self.dbs13ctrl:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUnlock)
    local show = _sceneId == SCENE_ID_WORLD and open
	self:setVisible(show)
    if show then
        self:updateIcon()
    end
end

function DragonBattleS13BuildBuffUnlockIcon:updateIcon()
    if self.labelName  then
        local crystalValue = self.dbs13ctrl:getCrystalValue()
        local str = CC_ITOA_K(crystalValue)
        self.labelName:setContentSize(cc.size(70, 25))
        self.labelName:setString(str)
    end
    if self.lockSpr then
        local open = self.dbs13ctrl:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUnlock)
        self.lockSpr:setVisible(not open)
    end
    self:updateRedTip()
end

function DragonBattleS13BuildBuffUnlockIcon:updateRedTip()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(self:getUnlockIconRedVisible())
end

function DragonBattleS13BuildBuffUnlockIcon:getUnlockIconRedVisible()
    if not self:isVisible() then
        return false
    end
    local unlockList = self.ctrl:getUnlockBuffList()
    local total = self.dbs13ctrl:getConfigModel():getUnlockTotalNum()
    if #unlockList >= total then
        return false
    end
    local nextUnlockLevel, curLevel = self.ctrl:getCurUnlockLevel()
    local count = 0
    local itemNum = self.dbs13ctrl:getCrystalValue()
    local data = self.dbs13ctrl:getConfigModel():getDragonBuffUnlockCfgByLevel(nextUnlockLevel)
	if data and itemNum > atoi(data.unlock_cost) then
        count = 1
    end
    return count > 0
end

function DragonBattleS13BuildBuffUnlockIcon:onEnter()
	local function updateRedTipCnt(ref)
		self:updateIcon()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_DBS13BuffUnlockIconRed_tip")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_DBS13UpdateCrystal")

    local function callback2() self:updIconShow() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "db.stage.change")
end

function DragonBattleS13BuildBuffUnlockIcon:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_DBS13BuffUnlockIconRed_tip")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_DBS13UpdateCrystal")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "db.stage.change")
end

return DragonBattleS13BuildBuffUnlockIcon

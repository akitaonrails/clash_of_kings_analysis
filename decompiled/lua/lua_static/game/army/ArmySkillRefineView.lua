-- 士兵技能洗练view
local ArmySkillRefineView = class("ArmySkillRefineView",
	function()
		return PopupBaseView:create()
	end
)
ArmySkillRefineView.__index = ArmySkillRefineView

function ArmySkillRefineView:create(armyType, armyPic)
	local view = ArmySkillRefineView.new()
	Drequire("game.army.ArmySkillRefineView_ui"):create(view, 0)
	if view:initView(armyType, armyPic) then
		return view
	else
		return nil
	end
end

function ArmySkillRefineView:initView(armyType, armyPic)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

	self.armyType = armyType
	self.ui.m_labelTitle:setString(ArmyController:getArmySeniorUpTitle(2, armyType))
	self.ui.m_lblAutoDes1:setString("AUTO")
	self.autoChoose = false
	self.autoTime = ArmyController:getAutoRedefineTime()
	self:setAutoChooseView()
	self:setArmyPic(armyPic)
	self:addRuleContent()
	self.itemId, self.itemCost = ArmyController:getSeniorRedefineItem(0)
	self:sendCmdGetData()
	
	return true
end

function ArmySkillRefineView:sendCmdGetData() 
	ArmyController:reqSeniorRedefineData(self.armyType)
end

function ArmySkillRefineView:setArmyPic(armyPic) 
	if armyPic then
		local sf = utils.getSafeSpriteFrame(armyPic)
		if sf then
			self.ui.m_sprArmy:initWithSpriteFrame(sf)
			self.ui.m_sprArmy:setScale(240 / self.ui.m_sprArmy:getContentSize().height)
		end
	end
end

function ArmySkillRefineView:sendCmdRedefine(dt)
	ArmyController:reqSeniorRedefine(self.armyType, self.autoChoose)
end

function ArmySkillRefineView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateRewardBox, "MsgArmyUpdateRewardBox")
	registerScriptObserver(self, self.updateView, "MsgUpdateArmySkillRefineView")
	registerScriptObserver(self, self.sendCmdGetData, "MsgRefreshArmySkillRefineView")
	registerScriptObserver(self, self.onClickStop, "MsgStopAutoArmySkillRefine")
end

function ArmySkillRefineView:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	
	unregisterScriptObserver(self, "MsgArmyUpdateRewardBox")
	unregisterScriptObserver(self, "MsgUpdateArmySkillRefineView")
	unregisterScriptObserver(self, "MsgRefreshArmySkillRefineView")
	unregisterScriptObserver(self, "MsgStopAutoArmySkillRefine")
end

function ArmySkillRefineView:onClickSetPool()
	local view = Drequire("game.army.ArmySkillRefinePoolView").create(self.armyType)
    PopupViewController:call("addPopupView", view)
end

function ArmySkillRefineView:onClickChange()
	local function confirm()
		ArmyController:reqSeniorRedefineReplace(self.armyType)
	end
	
	YesNoDialog:call("showYesNoFun",getLang("52246666"),cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
end

function ArmySkillRefineView:onClickRedefine()
	local function confirm()
		if self.autoChoose then 
			self:setAutoChooseView(true)
		else
			self:sendCmdRedefine()
		end
	end

	local refineArr = ArmyController:getJudgeEffectArr(ArmyController.refineAttributeArray)
	local showDilog, sameHint = ArmyController:judgeEffectValue(refineArr)
	if showDilog then 
		local key = "52246659"
		if sameHint then
			key = "52526387"
		end
		YesNoDialog:call("showYesNoFun",getLang(key),cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
	else
		confirm()
	end
end

function ArmySkillRefineView:onAddButtonClick()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	PopupViewController:call("addPopupView", view)
end

function ArmySkillRefineView:onClickGetReward()
	if self.canGetReward then
        ArmyController:reqGetBoxReward()
    end
end

function ArmySkillRefineView:onClickAutoChoose()
	self.autoChoose = not self.autoChoose
	self.ui.m_sprYes:setVisible(self.autoChoose)
end

function ArmySkillRefineView:onClickStop()
	self:setAutoChooseView(false)
end

function ArmySkillRefineView:onTipsButtonClick()
	local view = Drequire("game.army.ArmySeniorUpDetailView").create(2,self.armyType)
    PopupViewController:call("addPopupView", view)
end

function ArmySkillRefineView:setAutoChooseView(isAutoChoose)
	self.ui.m_nodeStop:setVisible(isAutoChoose)
	self.ui.m_nodeBegin:setVisible(not isAutoChoose)
	self.ui.m_btnSetPool:setVisible(not isAutoChoose)
	if isAutoChoose then
		local function update(dt) self:sendCmdRedefine(dt) end
		self.entry = self:getScheduler():scheduleScriptFunc(update, self.autoTime, false)
	else
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
		end
	end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(isAutoChoose and "1" or "0"), "isAutoChoose")
	postNotification("MsgArmySkillAutoRefine", dict)
end

function ArmySkillRefineView:updateRewardBox()
    self.canGetReward = ArmyController:updateRewardBoxView(self.ui.m_nodeBoxAni, self.ui.m_lblRwPro1, self.ui.m_lblRwPro2, self.ui.m_lblRwPro3)
end

function ArmySkillRefineView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerTips:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerTips:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("52246654"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function ArmySkillRefineView:updateView()
	-- if ArmyController.
	local effectData = {}
	for k, v in ipairs(ArmyController.ownerAttributeArray) do
		v.type = 0
		v.armyType = self.armyType
		table.insert(effectData, v)
	end

	if not table.isNilOrEmpty(ArmyController.ownerAttributeArray) 
	or not table.isNilOrEmpty(ArmyController.refineAttributeArray) then
		table.insert(effectData, {type = 2, armyType = self.armyType})
	end
	
	for k, v in ipairs(ArmyController.refineAttributeArray) do
		v.type = 1
		v.armyType = self.armyType
		table.insert(effectData, v)
	end
	self.ui:setTableViewDataSource("m_tableview", effectData)

	local lockNum = ArmyController:getOwnSeniorRedefineLockNum()
	self.itemId, self.itemCost = ArmyController:getSeniorRedefineItem(lockNum)

	if self.itemId ~= "" and self.itemCost ~= 0 then 
		self.ui.m_lblPro2:setString("/")
		self.ui.m_lblPro3:setString(CC_ITOA_K(self.itemCost))
		self.ui.m_nodeProcess:setVisible(true)
		local tinfo = ToolController:call("getToolInfoForLua", atoi(self.itemId)) 
		if nil ~= tinfo then
			local icon = tinfo:getProperty("icon")..".png"
			local sf = CCLoadSprite:call("getSF",icon)
			if sf then
				self.ui.m_sprItem:setSpriteFrame(sf)
			end
			self.ui.m_proSprite:setScaleX(math.min(1, tinfo:call("getCNT")/self.itemCost))
			self.ui.m_lblPro1:setString(CC_ITOA_K(tinfo:call("getCNT")))
		end
	end

	self.ui.m_btnChange:setEnabled(not table.isNilOrEmpty(ArmyController.refineAttributeArray))
end

function ArmySkillRefineView:onTouchBegan(x, y)
    if self.ui.m_nodeBegin:isVisible() and (isTouchInside(self.ui.m_sprRwBox, x, y)) then
		self.touchPoint = ccp(x, y)
        if self.canGetReward then
            ArmyController:reqGetBoxReward()
        else
            self.m_descNode = ArmyController:createRewardBoxDescNode(self.m_descNode, x, y)
        end
        return true
    end
    return false
end

function ArmySkillRefineView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    if self.m_descNode then
        self.m_descNode:setVisible(false)
    end
end

return ArmySkillRefineView

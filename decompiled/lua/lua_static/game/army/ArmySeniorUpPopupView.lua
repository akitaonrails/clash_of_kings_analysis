-- 士兵高级进阶
local ArmyUpController = require("game.army.ArmyController")

local ArmySeniorUpPopupView = class("ArmySeniorUpPopupView", function()
    return PopupBaseView:create()
end)
ArmySeniorUpPopupView.__index = ArmySeniorUpPopupView

function ArmySeniorUpPopupView.create( armyType)
	local view = ArmySeniorUpPopupView.new()
	Drequire("game.army.ArmySeniorUpPopupView_ui"):create(view, 0)

	if view:initView(armyType) == false then
		return nil
	end
  	return view
end

function ArmySeniorUpPopupView:initView(armyType)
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
	self.ui.m_titleLabel:setString(ArmyController:getArmySeniorUpTitle(1, armyType))
	
	self:refreshView()
	self:initCResponseHandler()

	return true
end

function ArmySeniorUpPopupView:refreshView()
	self.ui.m_Label1:setString("Lv." .. ArmyController._dataOther[self.armyType].highStrenLevel)
	self.ui.m_Label2:setString("Lv." .. ArmyController._dataOther[self.armyType].highStrenLevel+1)
	local effectData, itemId, itemNum, strenLevelMin= ArmyController:getSeniorUpEffectData(self.armyType)
	self.itemId = itemId
	self.ui.m_lblLvDes:setString(getLang("52246672", strenLevelMin))
	self.ui.m_lblPro1:setString("0")
	self.ui.m_lblPro2:setString("/")
	self.ui.m_lblPro3:setString(CC_ITOA_K(itemNum))
	local totalCurLv,nextLv = ArmyController:getTotalLv(self.armyType)

	if itemId ~= "" and itemNum ~= 0 then 
		self.ui.m_nodeProcess:setVisible(true)
		self.ui.m_okButton:setEnabled(totalCurLv >= strenLevelMin)
		self.ui.m_sprYes:setVisible(totalCurLv >= strenLevelMin)
		local tinfo = ToolController:call("getToolInfoForLua", atoi(itemId)) 
		if nil ~= tinfo then
			local icon = tinfo:getProperty("icon")..".png"
			local sf = CCLoadSprite:call("getSF",icon)
			if sf then
				self.ui.m_sprItem:setSpriteFrame(sf)
			end
			local num = tinfo:call("getCNT")
			self.ui.m_proSprite:setScaleX(math.min(1, tinfo:call("getCNT")/itemNum))
			self.ui.m_lblPro1:setString(CC_ITOA_K(tinfo:call("getCNT")))
			if self.ui.m_okButton:isEnabled() and num < itemNum then
				self.ui.m_okButton:setEnabled(false)
			end
		end
	else
		self.ui.m_nodeProcess:setVisible(false)
		self.ui.m_okButton:setEnabled(false)
		self.ui.m_sprYes:setVisible(false)
	end
	self.ui:setTableViewDataSource("m_tableview", effectData)
end

function ArmySeniorUpPopupView:onOkButtonClick()
	if not self.ui.m_okButton:isEnabled() then
        self.ui.m_okButton:setEnabled(false)
        return
    end
	self.ui.m_okButton:setEnabled(false)
	ArmyController:reqSeniorArmyUp(self.armyType)
end

function ArmySeniorUpPopupView:onAddButtonClick()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	PopupViewController:call("addPopupView", view)
end

function ArmySeniorUpPopupView:onTipsButtonClick()
	local view = Drequire("game.army.ArmySeniorUpDetailView").create(1,self.armyType)
    PopupViewController:call("addPopupView", view)
end

function ArmySeniorUpPopupView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ArmySeniorUpPopupView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function ArmySeniorUpPopupView:onEnter(  )
    registerScriptObserver(self, self.refreshView, "MsgArmySeniorUp")
	registerScriptObserver(self, self.refreshLightCallback, "MsgArmySeniorUp_RefreshCallback")
	local function onGetToolChange( ref )
        self:refreshView()
	end
    local handler2 = self:registerHandler(onGetToolChange)
    CCSafeNotificationCenter:registerScriptObserver(self,  handler2, PAYMENT_COMMAND_RETURN)
end

function ArmySeniorUpPopupView:onExit(  )
    unregisterScriptObserver(self, "MsgArmySeniorUp")
	unregisterScriptObserver(self, "MsgArmySeniorUp_RefreshCallback")
	CCSafeNotificationCenter:unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function ArmySeniorUpPopupView:refreshLightCallback()
	if self.m_cresponseNode then
		self.m_cresponseNode:onResponse({
			self.ui.m_Label2
		}, true)
	end
end

function ArmySeniorUpPopupView:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.ui.m_okButton
	params.moduleType = 12
    params.requestFun = function()
        self:onOkButtonClick()
        return true
    end
    params.canRequest = function()
        return self.ui.m_okButton:isEnabled()
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end


return ArmySeniorUpPopupView
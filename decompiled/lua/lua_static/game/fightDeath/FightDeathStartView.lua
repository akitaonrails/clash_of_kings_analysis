--[[ 
    领主死斗：发起战斗界面
    2019.12.16   Awen
 ]]
local FightDeathStartView = class("FightDeathStartView", function() return PopupBaseView:create() end)
local FightDeathController = require("game.fightDeath.FightDeathController").getInstance()

local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

function FightDeathStartView.create(name)
    CCLoadSprite:call("loadDynamicResourceByName", "FightDeath_face")

    local view = FightDeathStartView.new()
    Drequire("game.fightDeath.FightDeathStartView_ui"):create(view, 0)
    if view:initView(name) == false then
        return nil
    end
    return view
end

function FightDeathStartView:initView(name)
    registerTouchHandler(self)

    self.playerName = name
    if self.playerName then
        self.ui.m_labelName:setString(self.playerName)
    end

    if FightDeathController.StartScope == nil then
        FightDeathController.StartScope = 1
    end
    local _arrScope = FightDeathController:getArrScope()
    for i = 1, 4 do
        self.ui["m_labelScope" .. i]:setString(CC_ITOA_K(atoi(_arrScope[i])))
        self.ui["m_sprScope" .. i]:setVisible(i == FightDeathController.StartScope)
    end

    -- 等级下限
    local _arrLevel = FightDeathController:getArrLevel()
    if FightDeathController.StartLevel == nil then
        FightDeathController.StartLevel = atoi(_arrLevel[3])
    end
    self.v_levelMax = atoi(_arrLevel[1])
    self.v_levelMin = atoi(_arrLevel[2])
    local sliderSize = self.ui.m_nodeSlider:getContentSize()
	local sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    sliderBg:setContentSize(sliderSize)
    sliderBg:setVisible(false)
    local proSp = CCLoadSprite:call("createSprite","PRO_lvse.png")
    local thuSp = CCLoadSprite:call("createSprite","ICON_huakuai.png")
    proSp:setScaleY((sliderSize.height - 6) / proSp:getContentSize().height)
    self.m_slider = CCSliderBar:call("createSlider",sliderBg, proSp, thuSp)
    self.m_slider:setMinimumValue(self.v_levelMin)
	self.m_slider:setMaximumValue(self.v_levelMax)
	self.m_slider:call("setProgressScaleX", sliderSize.width / proSp:getContentSize().width)
    self.m_slider:call("setLimitMoveValueEx", 10)
    self.m_slider:setAnchorPoint(cc.p(0, 0.5))
	self.ui.m_nodeSlider:addChild(self.m_slider)
    self.m_slider:setValue(FightDeathController.StartLevel)
	local function valueChanged(pSender)
        self:callbackSlider()
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)

    -- 等级输入框
    local editSize = self.ui.m_nodeLevel:getContentSize()
	local editpic = CCLoadSprite:call("createScale9Sprite", "01_24.png")
	self.m_inputLevel = CCEditBox:create(editSize, editpic)
    self.m_inputLevel:setMaxLength(MAX_NAME_CHAR)
	self.m_inputLevel:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_inputLevel:setFontColor(cc.c3b(0, 0, 0))
	self.m_inputLevel:setAnchorPoint(cc.p(0, 0))
    self.m_inputLevel:setPosition(ccp(0, 0))
    self.m_inputLevel:setText(FightDeathController.StartLevel)
    local function callbackEditLevel (strEventName,pSender)
		if tostring(pSender) == "return" then
			self:callbackEditLevel()
		end
	end
	self.m_inputLevel:registerScriptEditBoxHandler(callbackEditLevel)
    self.ui.m_nodeLevel:addChild(self.m_inputLevel)

    self.ui.m_btnBattle:setEnabled(self.playerName ~= nil)
    return true
end

-- 滑动条回调
function FightDeathStartView:callbackSlider()
	if self.m_invalideSlider then
		self.m_invalideSlider = false
		return
	end

	FightDeathController.StartLevel = math.floor(self.m_slider:getValue())
	self:refreshLevel()
end

function FightDeathStartView:callbackEditLevel()
    Dprint('FightDeathStartView:callbackEditLevel')
    FightDeathController.StartLevel = tonumber(self.m_inputLevel:getText()) or self.v_levelMin
    if FightDeathController.StartLevel > self.v_levelMax then
        FightDeathController.StartLevel = self.v_levelMax
    end
    if FightDeathController.StartLevel < self.v_levelMin then
        FightDeathController.StartLevel = self.v_levelMin
    end

    self.m_invalideSlider = true
    self.m_slider:setValue(FightDeathController.StartLevel)

	self:refreshLevel()
end

function FightDeathStartView:refreshLevel()
	self.m_inputLevel:setText(FightDeathController.StartLevel)
end

-- ----------------------------------------
function FightDeathStartView:onClickBtnClose()
    self:closeSelf()
end

function FightDeathStartView:onClickBtnSearch()
    self:onClickBtnClose()

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceInviteView"), "name")
    dict:setObject(CCString:create('10'), "panelType")
    LuaController:call("openPopViewInLua", dict)
end

function FightDeathStartView:onClickBtnScope1()
    self:onClickBtnScope(1)
end

function FightDeathStartView:onClickBtnScope2()
    self:onClickBtnScope(2)
end

function FightDeathStartView:onClickBtnScope3()
    self:onClickBtnScope(3)
end

function FightDeathStartView:onClickBtnScope4()
    self:onClickBtnScope(4)
end

function FightDeathStartView:onClickBtnScope(index)
    FightDeathController.StartScope = index
    for i = 1, 4 do
        self.ui["m_btnScope" .. i]:setEnabled(i ~= index)
        self.ui["m_sprScope" .. i]:setVisible(i == index)
    end
end

function FightDeathStartView:onClickBtnSub()
    if FightDeathController.StartLevel > self.v_levelMin then
        FightDeathController.StartLevel = FightDeathController.StartLevel - 1
        self.m_slider:setValue(FightDeathController.StartLevel)
    end
end

function FightDeathStartView:onClickBtnAdd()
    if FightDeathController.StartLevel < self.v_levelMax then
        FightDeathController.StartLevel = FightDeathController.StartLevel + 1
        self.m_slider:setValue(FightDeathController.StartLevel)
    end 
end

function FightDeathStartView:onClickBtnBattle()
    self:onClickBtnClose()
    if self.playerName then
        local _scope = FightDeathController:getArrScope()[FightDeathController.StartScope]
        FightDeathController:reqStartBattle(self.playerName, _scope, FightDeathController.StartLevel)
    end
end

-------------------------------------------------------------- 
function FightDeathStartView:onTouchBegan(x, y)
    return true
end

function FightDeathStartView:onTouchMoved(x, y)
end

function FightDeathStartView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_nodeBg, x, y) then
        self:onClickBtnClose()
    end
end

return FightDeathStartView
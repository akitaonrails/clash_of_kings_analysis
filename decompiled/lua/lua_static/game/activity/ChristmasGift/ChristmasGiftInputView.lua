-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 许愿输入

local ChristmasGiftInputView = class("ChristmasGiftInputView", PopupBaseView)

local MAX_BLESS_CHAR = '50'
function ChristmasGiftInputView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftInputView.ccbi",0,nil,true,
    {"onOkBtnClick"})
    self:initView(params)
end

function ChristmasGiftInputView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ChristmasGiftInputView:initView(params)
    self:registerTouchFuncs()
    self.ui.m_titleTxt:setString(getLang("9461659"))  -- 9461659=七周年快乐
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("101274"))
    self.m_itemId = params.itemId
    self.actId = self:getMgrIns():getActId()
	local goods_icon = utils.makeGoodsIcon(params.itemId,params.itemNum,nil,{"icon_kuang.png",
        60,1,{cc.c3b(255, 255, 255),20} })
    self.ui.m_itemNode:addChild(goods_icon)

    local maxLen = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    if string.isNilOrEmpty(maxLen) then
        maxLen = MAX_BLESS_CHAR
    end
    local editSize = self.ui.m_inputNode:getContentSize()
    self.m_editBox = InputFieldMultiLine:call("create", editSize, "ChristmasGift12.png", 30)
    self.inputMaxLen = tonumber(maxLen)
    self.m_editBox:call("setAddH", 5)
    self.m_editBox:call("setMaxChars", self.inputMaxLen)
    self.m_editBox:call("setLineNumber", 1)
    self.m_editBox:call("setFontColor", cc.c3b(255, 255, 255))
    self.m_editBox:call("setSwallowsTouches", true)
    self.m_editBox:call("setMoveFlag", true)
    self.m_editBox:call("setcalCharLen", true)
    self.m_editBox:call("setOnlySingleLine", true)
    self.m_editBox:call("setPlaceHolder", getLang("9461540"))   --9461540=祝大家圣诞快乐！
    self.m_editBox:call("setText", getLang("9461540"))   --9461540=祝大家圣诞快乐！
    self.m_editBox:call("setBgVisible", false)
	-- self.m_editBox:call("openIME")
    tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
    tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
    self.ui.m_inputNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

    -- self:initAnimAndParNode()
end

--特殊特效动画在这里添加
function ChristmasGiftInputView:initAnimAndParNode()
	local animaObj = utils.createSpine( 'ChristmasGiftInput_face', 'animation' )
    if animaObj then
        self.ui.m_sprBg:setVisible(false)
        self.ui.m_animNode:removeAllChildren()
		self.ui.m_animNode:addChild(animaObj)
	end
end

function ChristmasGiftInputView:closeSelf( )
    PopupViewController:call('removePopupView', self)
end

function ChristmasGiftInputView:onCleanup()
end

function ChristmasGiftInputView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function ChristmasGiftInputView:onTouchMoved(x, y)
end

function ChristmasGiftInputView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

function ChristmasGiftInputView:onOkBtnClick()
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
    local inputStr = self.m_editBox:call("getText")
    if string.isNilOrEmpty(inputStr) then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang('134110'))  --134110=请输入文本……
        return
    end
    self.m_editBox:call("closeIME")
    self:getMgrIns():reqBless(self.m_itemId, inputStr)
end

return ChristmasGiftInputView
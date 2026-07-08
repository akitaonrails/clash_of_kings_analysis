-- 巨龙S10 雇佣查找玩家view
local DragonBattleEmploySearchView = class("DragonBattleEmploySearchView",function() return PopupBaseView:create() end)

DragonBattleEmploySearchView.__index = DragonBattleEmploySearchView

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"

local MAX_MSG_CHAR = 40 --消息内容最多10字符

function DragonBattleEmploySearchView:create(params)
    local view = DragonBattleEmploySearchView.new()
    Drequire("game.dragonBattle.S10.employ.DragonBattleEmploySearchView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function DragonBattleEmploySearchView:initView(params)
    local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.m_editBox1 = self.dbs10Ctrl:initEditBox(self.ui.m_editNode1, 1, getLang("132013"), false, 24, nil, nil, cc.c3b(193,226,231), cc.c3b(193,226,231))
    self.m_editBox2 = self.dbs10Ctrl:initEditBox(self.ui.m_editNode2, 3, getLang("132014"), false, 24, nil, nil, cc.c3b(193,226,231), cc.c3b(193,226,231))--cc.c3b(58,58,58)
    self.m_kingdomStr = ""
    self.m_nameStr = ""
    self.m_userUid = ""
    self.pos = atoi(params.pos)

    return true
end

function DragonBattleEmploySearchView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function DragonBattleEmploySearchView:onTouchMoved(x, y)
end

function DragonBattleEmploySearchView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

function DragonBattleEmploySearchView:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10CheckEmployee", self.updateCheckView, self)
end

function DragonBattleEmploySearchView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function DragonBattleEmploySearchView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function DragonBattleEmploySearchView:updateCheckView(tbl)
    if tbl.u_info then
        self.ui.m_btnCheck:setVisible(false)
        self.ui.m_btnInvite:setVisible(true)
        self.m_editBox1:setText(" ")
        self.m_editBox2:setText(" ")
        self.ui.m_editNode1:setVisible(false)
        self.ui.m_editNode2:setVisible(false)
        
        self.ui.m_lblKingdom:setVisible(true)
        self.ui.m_lblName:setVisible(true)
        self.ui.m_lblKingdom:setString(self.m_kingdomStr)
        self.ui.m_lblName:setString(self.m_nameStr)
        self.ui.m_nodePower:setVisible(true)
        self.ui.m_lblPower:setString(tbl.u_info.power)
        self.m_userUid = tbl.u_info.uid
        self.ui.m_pNodeKing:setPositionY(123)
        self.ui.m_pNodeName:setPositionY(33)
    end
end

function DragonBattleEmploySearchView:onClickCheck()
    self.m_kingdomStr = self.m_editBox1:getText()
    self.m_nameStr = self.m_editBox2:getText()
    if string.isNilOrEmpty(self.m_kingdomStr) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("132013"), 3, 0, true)
    elseif string.isNilOrEmpty(self.m_nameStr) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("132014"), 3, 0, true)
    else
        self.dbs10Ctrl:reqEmployeeCheck(self.m_kingdomStr, self.m_nameStr)
    end
end

function DragonBattleEmploySearchView:onClickInvite()
	self.dbs10Ctrl:reqEmployeeInvite(self.m_userUid, self.pos)
    self:onCloseButtonClick()
end

return DragonBattleEmploySearchView

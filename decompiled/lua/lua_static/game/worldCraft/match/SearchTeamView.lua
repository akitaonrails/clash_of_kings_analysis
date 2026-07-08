local SearchTeamView = class("SearchTeamView", PopupBaseView)
 
local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

function SearchTeamView:create()
    return SearchTeamView.new()
end

function SearchTeamView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()

    Drequire("game.worldCraft.match.SearchTeamView_ui"):create(self, 1)
    self:initView()
end

function SearchTeamView:initView()
    local editSize = self.ui.m_nameNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "01_24.png")
    self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setMaxLength(MAX_NAME_CHAR)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
    self.m_editBox:setAnchorPoint(cc.p(0, 0))
    self.m_editBox:setPosition(ccp(0, 0))
    --105214=在此输入昵称
    self.m_editBox:setPlaceHolder(getLang("9440151"))
    self.ui.m_nameNode:addChild(self.m_editBox)
    
    -- --113232=查找
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBtn, getLang("113232"))

    registerTouchHandler(self)

    return true
end

function SearchTeamView:onClickSearch()
    local nickName = self.m_editBox:getText()
    if (string.len(nickName) < MIN_NAME_CHAR) then
        --105223=此名称太短，至少需要3个字符，请修改
        CCCommonUtilsForLua:call("flyText", getLang("105223"))
    else
        self:doSearchTeam(nickName)
        PopupViewController:call("removePopupView", self)
    end
end

function SearchTeamView:doSearchTeam(nickName)
    self.ctrl:searchTeam(nickName)
end

function SearchTeamView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function SearchTeamView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

function SearchTeamView:onEnter()
    
end

function SearchTeamView:onExit()
    
end

return SearchTeamView

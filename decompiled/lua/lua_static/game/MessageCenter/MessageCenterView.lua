--[[
    MessageCenterView
	公告中心
--]]

local MessageCenterView = class("MessageCenterView", PopupBaseView)
local MessageCenterController = require("game.MessageCenter.MessageCenterController").getInstance()

local MessageType = {
    UPDATE_MESSAGE = 1, -- 更新公告
    COMING_MESSAGE = 2, -- 即将上线
    NEWS_MESSAGE   = 3, -- 王国新闻
}

function MessageCenterView:create(isLogin)
    if not self:checkTodayShow(isLogin) then
        return nil
    end

    local view = MessageCenterView.new()
    Drequire("game.MessageCenter.MessageCenterView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function MessageCenterView:initView(isLogin)
    self:updateLoginShowCount(isLogin)

    self.m_btnInfo = {
        {
            type = MessageType.UPDATE_MESSAGE,
            name = "102996", -- 102996=更新公告
            tableView = self.ui.m_tableView,
            select = false,
            callback = function(type)
                self:onClickUpdateBtn()
            end,
        },
        {
            type = MessageType.COMING_MESSAGE,
            name = "670864", -- 670864=即将上线
            tableView = self.ui.m_tableView,
            select = false,
            callback = function(type)
                self:onClickPosterBtn(type)
            end,
        },
        {
            type = MessageType.NEWS_MESSAGE,
            name = "168103", -- 168103=王国新闻
            tableView = self.ui.m_tableView,
            select = false,
            callback = function(type)
                self:onClickBlogBtn(type)
            end,
        },
    }

    self.m_msgRoot = {}
    for _, value in ipairs(self.m_btnInfo) do
        self.m_msgRoot[value.type] = self.ui["m_messageRoot"..tostring(value.type)]
    end
    
    -- self.ui:setTableViewDataSource("m_tableView", self.m_btnInfo)
    self:onClickUpdateBtn()

    local hide = cc.UserDefault:getInstance():getBoolForKey("MessageCenterView_TodayHide", false)
    self.ui.m_selectSprite:setVisible(hide)

    return true
end

function MessageCenterView:checkTodayShow(isLogin)
    local lastTime = cc.UserDefault:getInstance():getIntegerForKey("MessageCenterView_lastOpenTime")
    local todayEnd = GlobalDataCtr.getTomorrowTime()
    local isToday = lastTime < todayEnd or lastTime >= todayEnd - 86400
    if isToday then
        local count = cc.UserDefault:getInstance():getIntegerForKey("MessageCenterView_LoginShowCount", 0)
        -- 每天登录最多弹出5次
        if not isLogin or count < 5 then
            cc.UserDefault:getInstance():setIntegerForKey("MessageCenterView_lastOpenTime", getTimeStamp())
            return true
        end
    else
        cc.UserDefault:getInstance():setBoolForKey("MessageCenterView_TodayHide", false)
        cc.UserDefault:getInstance():setIntegerForKey("MessageCenterView_LoginShowCount", 0)
        cc.UserDefault:getInstance():setIntegerForKey("MessageCenterView_TotalShowCount", 0)
        cc.UserDefault:getInstance():setIntegerForKey("MessageCenterView_lastOpenTime", getTimeStamp())
        return true
    end

    return false
end

function MessageCenterView:updateLoginShowCount(isLogin)
    local total = cc.UserDefault:getInstance():getIntegerForKey("MessageCenterView_TotalShowCount", 0)
    cc.UserDefault:getInstance():setIntegerForKey("MessageCenterView_TotalShowCount", total+1)

    if isLogin then
        local count = cc.UserDefault:getInstance():getBoolForKey("MessageCenterView_LoginShowCount", 0)
        cc.UserDefault:getInstance():setIntegerForKey("MessageCenterView_LoginShowCount", count+1)
    else
        -- 打点 用户主动打开公告中心
    end
end

function MessageCenterView:onEnter()
    registerScriptObserver(self, self.onGetTipContentResponse, "GameControllerGetTipContentResponse")
    self.m_startTime = os.time()
end

function MessageCenterView:onExit()
    -- 打点 新信息内容在主页面的停留时间
    MessageCenterController:addShowTime(os.time() - self.m_startTime)
    unregisterScriptObserver(self, "GameControllerGetTipContentResponse")
end

function MessageCenterView:onGetTipContentResponse(paramDict)
    local param = dictToLuaTable(paramDict)
    self:onGetUpdateMessage(MessageType.UPDATE_MESSAGE, param.serverInfo)
end

function MessageCenterView:onClickUpdateBtn()
    GameController:call("getInstance"):call("requestTipContent", 1)
end

function MessageCenterView:onGetUpdateMessage(type, msg)
    local root = self.m_msgRoot[type]

    for _, value in ipairs(self.m_btnInfo) do
        value.select = type == value.type
        self.m_msgRoot[value.type]:setVisible(value.select)
    end
    self.ui:setTableViewDataSource("m_tableView", self.m_btnInfo)

    if root then
        if self.m_updateMessageInit then
            return
        end

        self.m_content = msg
        self.m_updateMessageInit = true
        local desContent =  ""
        if self.m_content then
            desContent = self.m_content
        else
            desContent = _lang("113869")
        end
        
        local url, noteD = self:getUrlString(desContent)
    
        self.ui.m_noteLabel:setString(noteD)
        
        if string.len(url) > 0 then
            local size = self.ui.m_noteLabel:getContentSize()
            
            -- self.m_noteDRich = CCRichLabelTTF:create("", "Helvetica", 22, CCSize(450,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            self.m_noteDRich = IFHyperlinkText:call("create", url, CCSize(450,0), false, false)
            if self.m_noteDRich then
                self.ui.m_noteLabel:getParent():addChild(self.m_noteDRich)
                self.m_noteDRich:setAnchorPoint(self.ui.m_noteLabel:getAnchorPoint())
                self.m_noteDRich:setPosition(cc.p(self.ui.m_noteLabel:getPositionX(), self.ui.m_noteLabel:getPositionY()-size.height))
                self.m_noteDRich:setColor(self.ui.m_noteLabel:getColor())
                -- self.m_noteDRich:setLinkTarget(0, CCCallFuncO:create(this, callfuncO_selector(ServerUpdateView::onLinkClicked), NULL))
                local function onRegisterHyper() self:onLinkClicked() end
                local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
                self.m_noteDRich:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
            end
        else
            self.m_noteDRich = IFHyperlinkText:call("create", url, CCSize(450,0), false, false)
            if self.m_noteDRich then
                self.ui.m_noteLabel:getParent():addChild(self.m_noteDRich)
            end
        end
        
        -- 显示不了用scrollview显示
        local scrollSize = self.ui.m_scrollNode:getContentSize()
        local totalHeight = self.ui.m_noteLabel:getContentSize().height + (self.m_noteDRich and self.m_noteDRich:getContentSize().height or 0)
        if totalHeight > scrollSize.height then
            self.m_scrollView = cc.ScrollView:create(scrollSize)
            self.m_scrollView:setPosition(0, 0)
            self.m_scrollView:ignoreAnchorPointForPosition(true)
            self.m_scrollView:setContentSize(CCSize(scrollSize.width, totalHeight))
            self.m_scrollView:setContentOffset(ccp(0, scrollSize.height - totalHeight))

            self.ui.m_scrollNode:addChild(self.m_scrollView)
            self.ui.m_noteLabel:removeFromParent()
            self.m_scrollView:addChild(self.ui.m_noteLabel)
            if self.m_noteDRich then
                self.m_noteDRich:removeFromParent()
                self.m_scrollView:addChild(self.m_noteDRich)
                self.m_noteDRich:setPosition(cc.p(0, 0))
                self.ui.m_noteLabel:setPosition(ccp(0, self.m_noteDRich:getContentSize().height))
            end
        end
    end
end

function MessageCenterView:getUrlString(desStr)
    local url = ""
    local left = ""

    if string.len(desStr) <= 0 then
        left = desStr
        url  = ""
        return url, left
    end
    
    local pos = string.find(desStr, "www")
    
    if pos == nil then
        pos = string.find(desStr, "http")
    end
    
    if pos == nil then
        pos = string.find(desStr, "WWW")
    end
    
    if pos ~= nil then
        left = string.sub(desStr, 1, pos)
        local rightText = string.sub(desStr, pos, -1)
        self.m_linkURL = rightText
        url = "[u][color=ff0000ff][link bg=00000000 bg_click=ff80A26E]" + rightText + "[/link][/color][/u]" + "\n";
    else
        left = desStr
    end

    return url, left
end    

function MessageCenterView:onLinkClicked()
    if self.m_linkURL == nil or string.len(self.m_linkURL) == 0 then
        return
    end

    -- url = LuaController:call("encodeUrl", url)
    GameController:call("goTurntoUrl", self.m_linkURL)
end


function MessageCenterView:onClickPosterBtn(type)
    local root = self.m_msgRoot[type]

    for _, value in ipairs(self.m_btnInfo) do
        value.select = type == value.type
        self.m_msgRoot[value.type]:setVisible(value.select)
    end

    if root then
        local posterView = root:getChildByTag(1)
        if posterView == nil then
            posterView = Drequire("game.blog.PosterView"):create(CCSize(640, 900))
            posterView:setScale(0.88)
            posterView:setPosition(-20, 5)
            posterView:setTag(1)
            root:addChild(posterView)
        end
        root:setVisible(true)
    end

    self.ui:setTableViewDataSource("m_tableView", self.m_btnInfo)
end

function MessageCenterView:onClickBlogBtn(type)
    local root = self.m_msgRoot[type]

    for _, value in ipairs(self.m_btnInfo) do
        value.select = type == value.type
        self.m_msgRoot[value.type]:setVisible(value.select)
    end

    if root then
        local posterView = root:getChildByTag(1)
        if posterView == nil then
            posterView = Drequire("game.blog.BlogView"):create(false, CCSize(640, 900))
            posterView.ui.node_blogBg:setVisible(false)
            posterView:setScale(0.88)
            posterView:setPosition(-20, 5)
            posterView:setTag(1)
            root:addChild(posterView)
        end
        root:setVisible(true)
    end

    self.ui:setTableViewDataSource("m_tableView", self.m_btnInfo)
end

function MessageCenterView:onClickHideButton()
    -- 本日登陆不再显示
    local todayHide = cc.UserDefault:getInstance():getBoolForKey("MessageCenterView_TodayHide", false)
    local newState = not todayHide
    cc.UserDefault:getInstance():setBoolForKey("MessageCenterView_TodayHide", newState)
    self.ui.m_selectSprite:setVisible(newState)

    if newState then
        -- 打点 用户勾选“本日不再弹出时”时的已弹出次数
        local total = cc.UserDefault:getInstance():getIntegerForKey("MessageCenterView_TotalShowCount", 0)
    end
end

function MessageCenterView:onCloseButtonClick()
    self:call("closeSelf")
end

return MessageCenterView
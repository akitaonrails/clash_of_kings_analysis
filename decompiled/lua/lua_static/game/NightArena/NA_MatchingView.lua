--[[ 
    决战暗影岛匹配界面
    @author: Awen
    @date: 2021-10-25
 ]]
local NA_MatchingView = class("NA_MatchingView", function() return PopupBaseView:create() end)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_MatchingView.create(data)
    local view = NA_MatchingView.new()
    Drequire("game.NightArena.NA_MatchingView_ui"):create(view, 0)
    view:initView(data)
    return view
end

function NA_MatchingView:initView(data)
    -- 52045456=匹配中……中途退出将重新排队/n人数:{0}/{1}/n(若匹配失败，金币将退回)
    self.maxCount = data.maxCount
    self.labelText = cc.Label:createWithSystemFont(getLang("52045456", data.sumCount, data.maxCount), "Helvetica", 20, cc.size(0.0,0))
    self.labelText:setPosition(cc.p(0,0))
    self.labelText:setAnchorPoint(cc.p(0, 0))
    self.labelText:setColor(cc.c3b(255,255,255))
    self.labelText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.labelText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    self.labelText:setDimensions(self.ui.m_nodeDesc:getContentSize().width, 0)
    if self.labelText:getContentSize().height > self.ui.m_nodeDesc:getContentSize().height then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.ui.m_nodeDesc:getContentSize())
            scrollView:setPosition(cc.p(0,0))
            scrollView:setScale(1.0)
            scrollView:ignoreAnchorPointForPosition(true)
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            self.ui.m_nodeDesc:addChild(scrollView);
            local mainNode = cc.Node:create();
            scrollView:addChild(mainNode);
            mainNode:addChild(self.labelText)
            mainNode:setPosition(cc.p(0, 0))
            scrollView:setContentSize(self.labelText:getContentSize())
            scrollView:setContentOffset(CCPoint(0, self.ui.m_nodeDesc:getContentSize().height - self.labelText:getContentSize().height))
        end
    else
        self.labelText:setAnchorPoint(cc.p(0.5, 0.5))
        self.labelText:setPositionX(self.ui.m_nodeDesc:getContentSize().width / 2)
        self.labelText:setPositionY(self.ui.m_nodeDesc:getContentSize().height / 2)
        self.ui.m_nodeDesc:addChild(self.labelText)
    end
end

function NA_MatchingView:refreshView(dict)
    local data = dictToLuaTable(dict)
    if data then
        -- 52045456=匹配中……中途退出将重新排队/n人数:{0}/{1}/n(若匹配失败，金币将退回)
        self.labelText:setString(getLang("52045456", data.sumCount, data.maxCount))
    end
end

function NA_MatchingView:startLoading()
    self.labelText:setString(getLang("52045456", self.maxCount, self.maxCount))
    self.loadingIndex = 0
    self.ui.m_btnQuit:setEnabled(false)
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
    self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:refreshLoading()
        end 
    end, 0.5, false)
end

function NA_MatchingView:refreshLoading()
    local var = self.loadingIndex % 3
    if var == 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnQuit, "loading.")
    elseif var == 1 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnQuit, "loading..")
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnQuit, "loading...")
    end

    self.loadingIndex = self.loadingIndex + 1
    if self.loadingIndex > 120 then
        if self.scheduler then
            self:getScheduler():unscheduleScriptEntry(self.scheduler)
        end
        self:closeSelf()
    end
end

function NA_MatchingView:matchFail()
	LuaController:flyHint("", "", getLang("52045467"))   --52045467=人数不足，金币已退回
    self:closeSelf()
    NA_Controller:reqData()
end

function NA_MatchingView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled" , false)
    registerScriptObserver(self, self.refreshView, "NA_MatchingView:refreshView")
    registerScriptObserver(self, self.matchFail, "NA_MatchingView:matchFail")
    registerScriptObserver(self, self.startLoading, "NA_MatchingView:startLoading")
end

function NA_MatchingView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    unregisterScriptObserver(self, "NA_MatchingView:refreshView")
    unregisterScriptObserver(self, "NA_MatchingView:matchFail")
    unregisterScriptObserver(self, "NA_MatchingView:startLoading")
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
end

function NA_MatchingView:onClickBtnQuit()
    NA_Controller:reqExitGame()
    self:closeSelf()
end

return NA_MatchingView
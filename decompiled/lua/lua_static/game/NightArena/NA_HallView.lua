--[[ 
    决战暗影岛大厅
    @author: Awen
    @date: 2021-10-25
 ]]
local NA_HallView = class("NA_HallView", function() return PopupBaseView:create() end)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_HallView.create()
    CCLoadSprite:call("loadDynamicResourceByName", "NightArenaUI_face")
    local view = NA_HallView.new()
    Drequire("game.NightArena.NA_HallView_ui"):create(view, 0)
    view:initView()
    return view
end

function NA_HallView:initView()
    local labelText = cc.Label:createWithSystemFont(getLang("52045441"), "Helvetica", 20, cc.size(0.0,0))
    labelText:setPosition(cc.p(0,0))
    labelText:setAnchorPoint(cc.p(0, 0))
    labelText:setColor(cc.c3b(151,132,97))
    labelText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    labelText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    labelText:setDimensions(self.ui.m_nodeDesc:getContentSize().width, 0)
    if labelText:getContentSize().height > self.ui.m_nodeDesc:getContentSize().height then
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
            mainNode:addChild(labelText)
            mainNode:setPosition(cc.p(0, 0))
            scrollView:setContentSize(labelText:getContentSize())
            scrollView:setContentOffset(CCPoint(0, self.ui.m_nodeDesc:getContentSize().height - labelText:getContentSize().height))
        end
    else
        labelText:setAnchorPoint(cc.p(0.5, 0.5))
        labelText:setPositionX(self.ui.m_nodeDesc:getContentSize().width / 2)
        labelText:setPositionY(self.ui.m_nodeDesc:getContentSize().height / 2)
        self.ui.m_nodeDesc:addChild(labelText)
    end
    self:updateView()
    NA_Controller:reqData()
end

function NA_HallView:refreshView()
    if table.isNilOrEmpty(NA_Controller.ActInfos) then
        self.ui.m_btnGame1:setVisible(false)
        self.ui.m_btnGame2:setVisible(false)
        return
    end
    
    local stamp = getTimeStamp()
    local isEnable = NA_Controller.Status < 0 and stamp >= NA_Controller.StartTime and stamp < NA_Controller.SignEndTime
    
    for i = 1, 2 do
        local v = NA_Controller.ActInfos[i]
        if atoi(v.cost) > 0 then
            self.ui["m_labelBtn" .. i]:setString(getLang("52045452", v.cost))   --52045452={0}金币
        else
            self.ui["m_labelBtn" .. i]:setString(getLang("52045451"))           --52045451=免费
        end
        local btn = self.ui["m_btnGame" .. i]
        CCCommonUtilsForLua:setButtonTitle(btn, getLang(v.nameId))
        btn:setEnabled(isEnable)
    end
    if isFunOpenByKey("n_fight_icon") then
        if self.ui.m_btnGame2:isEnabled() then
            self.ui.m_btnGame2:setEnabled(false)
        end
    end
    if isFunOpenByKey('nfight_optimization') then
        local sumScore = NA_Controller.sumScore
        local maxScore = NA_Controller.maxScore
        if sumScore >= maxScore then
            self.ui.m_scoreLimit:setColor(cc.c3b(222, 22, 22))
        end
        local txtStr = table.concat({getLang('386031'),sumScore,'/',maxScore})
        self.ui.m_scoreLimit:setString(txtStr)
    end
end

function NA_HallView:updateView()
    local stamp = getTimeStamp()
    local startTime = atoi(NA_Controller.StartTime)
    local endTime = atoi(NA_Controller.SignEndTime)
    local endTime2 = atoi(NA_Controller.NextSignTime)
    if stamp >= startTime and stamp < endTime then
        self.ui.m_labelDesc2:setString(getLang("52045455"))--52045455=本场报名截止倒计时
        self.ui.m_labelTime:setString(format_time(endTime - stamp))
    else
        if stamp < startTime then
            self.ui.m_labelDesc2:setString(getLang("620031"))--620031=休战期：
            self.ui.m_labelTime:setString(format_time(startTime - stamp))
        elseif stamp < endTime2 then
            self.ui.m_labelDesc2:setString(getLang("620031"))--620031=休战期：
            self.ui.m_labelTime:setString(format_time(endTime2 - stamp))
        else
            self.ui.m_labelTime:setString("--:--")
        end
        if self.ui.m_btnGame1:isEnabled() then
            self.ui.m_btnGame1:setEnabled(false)
        end
        if self.ui.m_btnGame2:isEnabled() then
            self.ui.m_btnGame2:setEnabled(false)
        end
    end
end

function NA_HallView:onEnter()
    self:setTitleName(getLang("52045439"))--52045439=决战暗影岛
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
    self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateView() end, 1, false)
    registerScriptObserver(self, self.refreshView, "NA_HallView:refreshView")
end

function NA_HallView:onExit()
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
    unregisterScriptObserver(self, "NA_HallView:refreshView")
end

function NA_HallView:onClickBtnShop()
    local view = Drequire("game.NightArena.NA_StoreView").new()
    PopupViewController:addPopupInView(view)
end

function NA_HallView:onClickBtnInfo()
    local params = {}
    params.title = getLang("102271") --102271=详情
    local dialogId = GlobalDataCtr.checkIsGreenServer() and "52045576" or "52045440"
    params.info = getLang(dialogId)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NA_HallView:onClickBtnGame1()
    self:onClickBtnGame(1)
end

function NA_HallView:onClickBtnGame2()
    self:onClickBtnGame(2)
end

function NA_HallView:onClickBtnGame(type)
    local function confirmFunc()        
        self.ui.m_btnGame1:setEnabled(false)
        self.ui.m_btnGame2:setEnabled(false)
        self:runAction(utils.getDelayAction(2, function()
            self.ui.m_btnGame1:setEnabled(true)
            if isFunOpenByKey("n_fight_icon") then
                self.ui.m_btnGame2:setEnabled(false)
            else
                self.ui.m_btnGame2:setEnabled(true)
            end
        end))
        NA_Controller:reqJoinGame(type)
    end
    -- 52376349=即将进入{0}匹配队列，中途退出将重新排队\n请确认是否参加该场战斗？
    YesNoDialog:call("show", getLang("52376349", getLang(NA_Controller.ActInfos[type].nameId)), cc.CallFunc:create(confirmFunc))
end

return NA_HallView
--联盟宝箱主界面
local AllianceBoxRewardMainView = class("AllianceBoxRewardMainView", PopupBaseView)

function AllianceBoxRewardMainView:create()
    local view = AllianceBoxRewardMainView.new()
    Drequire("game.alliance.AllianceBoxRewardMainView_ui"):create(view, 1)
    self.actCtl = require("game.alliance.AllianceBoxRewardCtl").getInstance()
    if view:initView() then
        return view 
    end
end

function AllianceBoxRewardMainView:ctor()
    
end

function AllianceBoxRewardMainView:onEnter()
    registerScriptObserver(self, self.refreshView, "MSG_ALLIANCE_BOX_REWARD_MAIN_DATA")
    registerScriptObserver(self, self.refreshView, "MSG_ALLIANCE_BOX_REWARD_DELETE")
    registerScriptObserver(self, self.refreshView, "MSG_ALLIANCE_BOX_REWARD_GET")
    registerScriptObserver(self, self.updateAnonStatus, "MSG_ALLIANCE_BOX_REWARD_ANON")
end

function AllianceBoxRewardMainView:onExit()
    unregisterScriptObserver(self, "MSG_ALLIANCE_BOX_REWARD_MAIN_DATA")
    unregisterScriptObserver(self, "MSG_ALLIANCE_BOX_REWARD_DELETE")
    unregisterScriptObserver(self, "MSG_ALLIANCE_BOX_REWARD_GET")
    unregisterScriptObserver(self, "MSG_ALLIANCE_BOX_REWARD_ANON")
    self.actCtl.arrTab1Data = {}
    self.actCtl.arrTab2Data = {}
end

function AllianceBoxRewardMainView:initView()
    
    self:call("setSwallowsTouches", true)
    self.ui.m_titleTxt:setString(getLang("53142810"))
    self.ui.m_lblHide:setString(getLang("53142822"))
    self.ui.m_lblTips:setString(getLang("53142819"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("53142811"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("53142812"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCollect, getLang("53142816"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDeleteAll, getLang("53142818"))

    self:updateAnonStatus()
   
    self.actCtl:sendCmdGetData(0)

    self:onBtnTab1Click()
    return true
end

function AllianceBoxRewardMainView:onBtnTab1Click(pSender, event)
    self:updateTabStatus(1)
    self:refreshView()
end

function AllianceBoxRewardMainView:onBtnTab2Click(pSender, event)
    self:updateTabStatus(2)
    self:refreshView()
end

--是否匿名
function AllianceBoxRewardMainView:onBtnSelectClick(pSender, event)
    local isInSelfServer = self:checkInSelfServer()
    if isInSelfServer == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164891"))
        return
    end

    self.actCtl.anon = not self.actCtl.anon
    self:updateAnonStatus()
    self.ui.m_btnSelect:setEnabled(false) --请求命令的时候禁用按钮，命令回来在解禁，防止疯狂点击，发送请求刷死服务器
    self.actCtl:sendCmdAnon(self.actCtl.anon)
end

--收集全部奖励
function AllianceBoxRewardMainView:onBtnCollectClick(pSender, event)
    self.actCtl:sendCmdGetReward(self.m_tab-1, "")
end

--删除全部过期奖励
function AllianceBoxRewardMainView:onBtnDeleteAllClick(pSender, event)
    self.actCtl:sendCmdDelete(self.m_tab-1, "")
end

--说明
function AllianceBoxRewardMainView:onClickTip(pSender, event)
    local params = {}
    params.title = getLang("53142857")
    params.info = getLang("53142858")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

--检查是否在自己的服
function AllianceBoxRewardMainView:checkInSelfServer() 
    local isInSelfServer = false
    local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
    local currentSerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("currentServerId")
    if selfServerId == currentSerId then
        isInSelfServer = true
    end
    return isInSelfServer;
end

--刷新奖励列表
function AllianceBoxRewardMainView:refreshView()
    for k,v in ipairs(self.actCtl.arrTab1Data or {}) do
        v["parent"] = self.ui.m_nodeList
    end

    for k,v in ipairs(self.actCtl.arrTab2Data or {}) do
        v["parent"] = self.ui.m_nodeList
    end

    --更新奖励列表
    if self.m_tab == 1 then
        self.ui:setTableViewDataSource("m_tableView", self.actCtl.arrTab1Data)
        self.ui.m_nodeTips:setVisible(#self.actCtl.arrTab1Data <= 0)
        --按钮状态
        self.ui.m_btnCollect:setEnabled(#self.actCtl.arrTab1Data > 0)
        self.ui.m_btnDeleteAll:setEnabled(#self.actCtl.arrTab1Data > 0)
    else
        self.ui:setTableViewDataSource("m_tableView", self.actCtl.arrTab2Data)
        self.ui.m_nodeTips:setVisible(#self.actCtl.arrTab2Data <= 0)
        --按钮状态
        self.ui.m_btnCollect:setEnabled(#self.actCtl.arrTab2Data > 0)
        self.ui.m_btnDeleteAll:setEnabled(#self.actCtl.arrTab2Data > 0)
    end

    --更新匿名状态
    self:updateAnonStatus()

    --更新红点数目
    self:updateRedNum()

    if self.actCtl:isRewardLimitOpen() then
        self.ui.m_pRewardNums:setString(getLang("53142940", self.actCtl.todayClaimed, self.actCtl:getRewardMax()))
    end
end

--更新页签展示状态
function AllianceBoxRewardMainView:updateTabStatus(tab)
    self.m_tab = tab;
	self.ui.m_btnTab1:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnTab2:setEnabled(self.m_tab ~= 2)
    local showRewardNums = self.m_tab == 1 and self.actCtl:isRewardLimitOpen()
    self.ui.m_pRewardNums:setVisible(showRewardNums)
    self.ui.m_pNodeHide:setVisible(self.m_tab == 2)
end

--更新页签红点数目
function AllianceBoxRewardMainView:updateRedNum()
    self.ui.m_nodeNum1:setVisible(#self.actCtl.arrTab1Data > 0)
    local num1 = #self.actCtl.arrTab1Data
    local strNum1 = tostring(num1)
    local sc1 = 1
    if num1 > 99 then
        strNum1 = "99+"
        sc1 = 0.8
    end
    self.ui.m_lblNum1:setString(strNum1)
    self.ui.m_lblNum1:setScale(sc1)

    self.ui.m_nodeNum2:setVisible(#self.actCtl.arrTab2Data > 0)
    local num2 = #self.actCtl.arrTab2Data
    local strNum2 = tostring(num2)
    local sc2 = 1
    if num2 > 99 then
        strNum2 = "99+"
        sc2 = 0.8
    end
    self.ui.m_lblNum2:setString(strNum2)
    self.ui.m_lblNum2:setScale(sc2)
end

--更新匿名选中状态
function AllianceBoxRewardMainView:updateAnonStatus()
    self.ui.m_sprSelect:setVisible(self.actCtl.anon)
    self.ui.m_btnSelect:setEnabled(true)
end

return AllianceBoxRewardMainView

local ActivityRankListView = class("ActivityRankListView",
    function()
        return PopupBaseView:create()
    end
)
ActivityRankListView.__index = ActivityRankListView
-- functionOn pay_user_reward
local ActivityRankListController = Drequire("game.rank.ActivityRankListController").new()

function ActivityRankListView:create(data, data2)
    local view = ActivityRankListView.new()
    Drequire("game.rank.ActivityRankListView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function ActivityRankListView:initView(data)
    -- dump(data, "ActivityRankListView:initView ")
    self.m_data = data

    self:setTitleName(data.titleName)
    local num = 0
    local viewInfoList = {}
    for i = 1, 4 do
        local viewInfo = data["view"..i]
        if viewInfo then
            viewInfoList[#viewInfoList + 1] = viewInfo
        end
    end

    self.viewInfoList = viewInfoList

    local maxNum = #viewInfoList
    local width = 640 / maxNum
    for i = 1, 4 do
        local btn = self.ui["m_tabButton"..i]
        if viewInfoList[i] then
            CCCommonUtilsForLua:setButtonTitle(btn, viewInfoList[i].btnName)
            btn:setVisible(true)
            btn:setPreferredSize(cc.size(width, 56))
            btn:setPositionX(width*(i - 0.5))
        else
            btn:setVisible(false)
        end
    end

    for i = 1, 4 do
        self["onTabButtonClick"..i] = function()
            self:changeBtn(i)
        end
    end
    self.ui.m_textTitle1:setString(getLang("140351"))
    self.ui.m_textTitle2:setString(getLang("150302"))

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    self:registerTouchFuncs()

    return true
end

function ActivityRankListView:onEnter()
    -- 获取数据
    self:changeBtn(1)
    registerScriptObserver(self, self.getDataBack, ActivityRankListController.postInfoKey)
    registerScriptObserver(self, self.getNameHideBack, ActivityRankListController.postHideKey)
    
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function ActivityRankListView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, ActivityRankListController.postInfoKey)
    unregisterScriptObserver(self, ActivityRankListController.postHideKey)
end

function ActivityRankListView:update(dt)
    local viewInfo = self.viewInfoList[self.m_curBtnIndex]
    if not viewInfo then
        self.ui.m_timeLabel:setVisible(false)
        return
    end

    if viewInfo and viewInfo.endTime then
        self.ui.m_timeLabel:setVisible(true)
        local lastTime = viewInfo.endTime - getWorldTime()
        if lastTime > 0 then
            self.ui.m_timeLabel:setString(format_time(lastTime))
        else
            self.ui.m_timeLabel:setString("")
        end
    end
end

function ActivityRankListView:onTouchBegan(x, y)
    -- dump("ActivityRankListView onTouchBegan")
    return true
end

function ActivityRankListView:onTouchMoved(x, y)

end

function ActivityRankListView:onTouchEnded(x, y)
end
-- 界面初始化数据
function ActivityRankListView:getDataBack(ref)
    local index = ref:getValue()
    if index == self.m_curBtnIndex then
        local viewInfo = self.viewInfoList[index]
        local msgData = ActivityRankListController:getRankListData(viewInfo.viewInfoMsg)
        if not viewInfo or not msgData then
            return
        end

        if viewInfo.viewType == 1 then
            self.ui.m_rankingNode:setVisible(true)
            self:setHideBtnState(msgData.myHide)
            self:initRankListView(viewInfo, msgData)
        else
            self.ui.m_awardListNode:setVisible(true)
            self:initRewardListView(viewInfo, msgData)
        end
    end
end

function ActivityRankListView:changeBtn(index)
    if index < 1 or index > #self.viewInfoList then
        return
    end

    if index == self.m_curBtnIndex then
        return
    end
    self.m_curBtnIndex = index
    self.ui.m_rankingNode:setVisible(false)
    self.ui.m_awardListNode:setVisible(false)

    for i = 1, #self.viewInfoList do
        local btn = self.ui["m_tabButton"..i]
        if i == index then
            btn:setEnabled(false)
            local data = self.viewInfoList[i]
            if data.viewType == 1 then
                -- 排名信息
                ActivityRankListController:getRankListInfoCmd(data.viewInfoMsg, index)
            else
                ActivityRankListController:getRankListInfoCmd(data.viewInfoMsg, index)
            end
        else
            btn:setEnabled(true)
        end
    end
end

-- 设置按钮显隐
function ActivityRankListView:setHideBtnState(myHide)
    self.ui.m_rankingButton:setEnabled(true)
    if myHide == "1" then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rankingButton, getLang("140495")) -- 140495=显示领主姓名
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rankingButton, getLang("140478")) -- 140478=隐藏领主姓名
    end
end

function ActivityRankListView:initRankListView(viewInfo, msgData)
    -- dump(" ActivityRankListView:initRankListView ~~~~~~")
    local rank = msgData.myRank
    if rank == "-1" then
        rank = #msgData.rankList.."+"
    end
    self.ui.m_myRankingLabel:setString(getLang("170902")..rank)

    local tbl = {}
    local myId = tostring(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid"))
    for index, rankInfo in pairs(msgData.rankList) do
        tbl[index] = {
            rankInfo = rankInfo,
            myId = myId,
            rankNum = index,
            myHide = msgData.myHide
        }
    end
    self.ui:setTableViewDataSource("m_rankTable", tbl)
end

function ActivityRankListView:onRankingButtonClick()
    local data = self.viewInfoList[self.m_curBtnIndex]
    if data and data.viewType == 1 then
        self.ui.m_rankingButton:setEnabled(false)
        ActivityRankListController:hideRankNameCmd(data.viewHideMsg, self.m_curBtnIndex, data.viewInfoMsg)
    end
end

-- 获取隐藏消息
function ActivityRankListView:getNameHideBack(ref)
    local index = ref:getValue()
    if index == self.m_curBtnIndex then
        local viewInfo = self.viewInfoList[index]
        local msgData = ActivityRankListController:getRankListData(viewInfo.viewInfoMsg)
        self:setHideBtnState(msgData.myHide)
        if tonumber(msgData.myRank) <= #msgData.rankList then
            self:initRankListView(viewInfo, msgData)
        end
    end
end

function ActivityRankListView:initRewardListView(viewInfo, msgData)
    -- dump(msgData, "ActivityRankListView:initRewardListView msgData")

    local function _touchFunc(beShow, itemData, x, y)
        if beShow then
            self.descNode:setVisible(true)

            local itemId = itemData.value.id
            local name = CCCommonUtilsForLua:getPropById(itemId, "name")
            local content = CCCommonUtilsForLua:getPropById(itemId, "description")
            self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
            local contentSize = self.descNode:getContentSize()
            self.descNode:setPositionY(y + contentSize.height*0.5)
        else
            self.descNode:setVisible(false)
        end
    end

    local tbl = msgData.rewardArr
    local infoData = {}
    for i, data in pairs(tbl) do
        local title = data.min
        if data.min ~= data.max then
            title = data.min.."-"..data.max
        end

        infoData[#infoData+1] = {type = 0, title = title, touchFunc = _touchFunc, parent = self.ui.m_awardListNode}
        for index, reward in pairs(data.reward) do
            infoData[#infoData+1] = {type = 1, reward = reward, touchFunc = _touchFunc, parent = self.ui.m_awardListNode}
        end
    end
    -- dump(infoData, "ActivityRankListView:initRewardListView msgData is: ")
    self.ui:setTableViewDataSource("m_rewardTable", infoData)
end

return ActivityRankListView




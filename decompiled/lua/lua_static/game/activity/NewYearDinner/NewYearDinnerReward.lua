-- 年夜饭奖励展示界面
local NewYearDinnerReward = class("NewYearDinnerReward", PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local NewYearDinnerController = require('game.activity.NewYearDinner.NewYearDinnerController')
local touchDelta = 100

function NewYearDinnerReward:create()
    local view = NewYearDinnerReward.new()
    CCBLoadFile('NewYearDinnerReward', view)
    if view:initView() then
        return view
    end
end

function NewYearDinnerReward:initView()
    registerTouchHandler(self)
    if not self:init(true, 1) then
        return false
    end
    self.control = NewYearDinnerController:getInstance()
    self.m_listData1 = {}
    self.m_listData2 = {}
    self.m_tableView1 = Utils.createTableView({parent = self.m_nodeList1, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    self.m_tableView2 = Utils.createTableView({parent = self.m_nodeList2, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})

    --52512566=年夜饭奖励
    local titleDesc = self.control:isDinnerNewYear() and getLang('52512566') or getLang('80000481')
    self.m_titleText:setString(titleDesc)
    -- 52512568=开饭奖励
    -- 52512569=贡献积分>{0}的成员可领
    local subTitleDesc = self.control:isDinnerNewYear() and getLang('52512568') or getLang('80000482')
    self.m_lblSubTitle1:setString(subTitleDesc)
    local scoreLimit = self.control:getDataByKey('scoreLimit')
    self.m_lblSubDes1:setString(getLang('52512569', scoreLimit))
    -- 52512570=最佳厨人奖
    -- 52512571=菜品积分前5的成员可领
    local subTitleDesc2 = self.control:isDinnerNewYear() and getLang('52512570') or getLang('80000483')
    self.m_lblSubTitle2:setString(subTitleDesc2)
    local subDesc2 = self.control:isDinnerNewYear() and getLang('52512571') or getLang('80000484')
    self.m_lblSubDes2:setString(subDesc2)
    --52512572=增加菜品积分、激活更多菜品可提升年夜饭饭桌等级
    local lblDesc = self.control:isDinnerNewYear() and getLang('52512572') or getLang('80000485')
    self.m_lblDesc:setString(lblDesc)
    local currScoreQualityCfg = self.control:getCurrentScoreQualityConfig()
    local dishColor = self.control:getDishColorByQuality(currScoreQualityCfg.quality)
    --52512567=当前饭桌等级：{0}
    local lblDinnerId= self.control:isDinnerNewYear() and "52512567" or "80000491"
    self.m_lblDinner:setString(getLang(lblDinnerId, getLang(currScoreQualityCfg.name)))
    self.m_lblDinner:setColor(dishColor)

    self.m_currScoreQualityCfg = currScoreQualityCfg
    self:initRewards()
    
    return true
end

function NewYearDinnerReward:initRewards()
    self.m_rewardId1 = self.m_currScoreQualityCfg.rewardId
    XEvtTimer:getRewardById(self.m_rewardId1, function (rwdData, rewardId)
        -- body
        self:dealReward(rwdData, rewardId)
    end)
    local rankRewards = self.control:getDataByKey('rankRewards') --1-5;45021001
    rankRewards = string.split(rankRewards, ';')
    self.m_rewardId2 = rankRewards[2]
    XEvtTimer:getRewardById(self.m_rewardId2, function (rwdData, rewardId)
        -- body
        self:dealReward(rwdData, rewardId)
    end)
end

function NewYearDinnerReward:dealReward(rwdData, rewardId)
    -- body
    if not rwdData then
        return
    end
    if rewardId == self.m_rewardId1 then
        self.m_listData1 = rwdData
        self.m_tableView1:reloadData()
    else
        self.m_listData2 = rwdData
        self.m_tableView2:reloadData()
    end
    
end

function NewYearDinnerReward:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    end
    local data = self.m_listData1[idx+1]
    if tab == self.m_tableView2 then
        data = self.m_listData2[idx+1]
    end
    cell:refreshCell(data, idx)
    return cell
end

function NewYearDinnerReward:numberOfCellsInTableView(tab)
    if tab == self.m_tableView1 then
        return #self.m_listData1
    end
    return #self.m_listData2
end

function NewYearDinnerReward:cellSizeForTable(tab, idx)
    return 90, 90
end

function NewYearDinnerReward:onTouchBegan(x, y)
    self.touchType = 1
    self.m_startTouchPt = cc.p(x, y)
    return true
end

function NewYearDinnerReward:onTouchMoved(x, y)
    if self.touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.touchType = 0
        end
    end
end

function NewYearDinnerReward:onTouchEnded(x, y)
    if not isTouchInside(self.m_sprBg, x, y) and self.touchType == 1 then
        self:closeSelf()
    end
end

function NewYearDinnerReward:onCloseButtonClick()
    self:closeSelf()
end

return NewYearDinnerReward
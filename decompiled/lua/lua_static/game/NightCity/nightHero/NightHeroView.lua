-- @Author: yanwei
-- @Date: 2021-06-02 11:17:20
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-02 11:17:20
-- 永夜英雄领取界面
local NightHeroView = class('NightHeroView', PopupBaseView)
local NCHeroGetController = require('game.NightCity.control.NCHeroGetController')
local Utils = Drequire('game.formationTrain.utils.Utils')

function NightHeroView:create(activityId)
    local view = NightHeroView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NightHeroView.ccbi",1,nil,true,
        {'onClickClose', 'onClickGet'})
    if view:initView(activityId) then
        return view
    end
end

function NightHeroView:initView(activityId)
    self:registerTouchFuncs()
    self.control = NCHeroGetController:getInstance()
    self.m_activityId = activityId
    self.m_dataList = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('52226945')) --52226945=领取
    return true
end

function NightHeroView:refreshView()
    -- 刷新界面
    local activityData = self.control:getActivityData(self.m_activityId)
    self.m_activityData = activityData
    if table.isNilOrEmpty(activityData) then
        return
    end
    local activityId = activityData.activityId
    local activityConfig = self.control:getActiveHeroConfig(activityId)

    local state = tonumber(activityData.state) or 0 -- state(int) 0未完成 1未领奖 2已领奖
    if activityConfig then
        self.ui.m_lblTitle:setString(getLang(activityConfig.dialog_id1))
        self.ui.m_lblContent:setString(getLang(activityConfig.dialog_id2))
    end

    local rewardId = activityData.rewardId -- 奖励ID
    local rwd = GlobalData:call("getCachedRewardData", rewardId)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        GlobalData:call("checkAndRequestRewardData", rewardId)
    else
        self:showReward()
    end

    self.m_dataList = activityData.taskArray or {}
    Utils.reloadData(self.m_tableView)
    self.m_tableView:setTouchEnabled(#self.m_dataList>1)

    self.ui.m_btnGet:setEnabled(state ~= 2)
    if state == 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('138113')) --138113=前往
    elseif state == 1 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('52226945')) --52226945=领取
    end   

end

function NightHeroView:showReward()
    -- 展示奖励
    local rewardId = self.m_activityData.rewardId -- 奖励ID
    local rwd = GlobalData:call("getCachedRewardData", rewardId)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        return
    end
    self.ui.m_iconNode:removeAllChildren()
    local goods_icon = utils.makeGoodsIcon(rwdData[1],nil, nil,{"blankFrame.png",
        70,1,{cc.c3b(255, 255, 255),20} })
    self.ui.m_iconNode:addChild(goods_icon)
end

function NightHeroView:onClickGet()
    -- 领奖
    local state = tonumber(self.m_activityData.state) or 0 
    if state == 0 then
        if #self.m_dataList > 0 then
            local task = self.m_dataList[1]
            local taskConfig = self.control:getTaskConfig(task.taskId)
            CCCommonUtilsForLua.jumpToTarget(taskConfig.goType, taskConfig.goItemId)
        end
    elseif state == 1 then
        self.control:reqGetReward(self.m_activityData.activityId)
    end

end

function NightHeroView:cellSizeForTable(tab, idx)
    return 450, 50
end

function NightHeroView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.NightCity.nightHero.NightHeroTaskCell'):create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NightHeroView:numberOfCellsInTableView(tab, idx)
    return #self.m_dataList
end

function NightHeroView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function NightHeroView:onTouchMoved(x, y)

end

function NightHeroView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:call('closeSelf')
    end
end

function NightHeroView:onClickClose()
    self:call('closeSelf')
end

function NightHeroView:onGetReward(tbl)
    --奖励界面
    local rewardInfo = tbl.rewardInfo -- 奖励数据
    local view = Drequire('game.NightCity.dockCity.NCTradeGetReward'):create()
    PopupViewController:addPopupView(view)
    view:showNightHeroReward(rewardInfo)

    self:onClickClose()
end

function NightHeroView:onEnter()
    NightCityController:getInstance():listen(NightCityEvents.NightHeroOnInfo, self.refreshView, self)
    NightCityController:getInstance():listen(NightCityEvents.NightHeroOnGetReward, self.onGetReward, self)
    registerScriptObserver(self, self.showReward, MSG_GET_REWARD_DETAIL_BACK)
    self.control:reqInfo()
end

function NightHeroView:onExit()
    NightCityController:getInstance():ignoreScope(self)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return NightHeroView
-- @Author: yanwei
-- @Date: 2021-05-26 10:43:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-26 10:43:40
-- 码头派遣功能
local NCTradeView = class('NCTradeView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCTradeController = require('game.NightCity.control.NCTradeController')

function NCTradeView:create(buildingKey)
    local view = NCTradeView.new()
    -- utils.getExtendClass( "Template_ui" ):create(view,"NCTradeView.ccbi",1,nil,true,
    --     {})
    Drequire("game.NightCity.mainCity.NCTradeView_ui"):create(view, 0)
    if view:initView(buildingKey) then
        return view
    end
end

function NCTradeView:initView(buildingKey)

    self.m_oneButton = CCCommonUtilsForLua:isFunOpenByKey("night_city_oneclick") 
    if not self.m_oneButton then
        self.ui.m_btnOneSend:setVisible(fasle)
        self.ui.m_btnOneReward:setVisible(fasle)
        local size = self.ui.m_nodeList:getParent():getContentSize()
        self.ui.m_nodeList:setContentSize(cc.size(size.width, size.height - 170))
    end

    self.control = NCTradeController:getInstance()
    self.control:setBuildingKey(buildingKey)
    self.m_buildingKey = buildingKey
    self.m_dataList = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})

    self:setTitleName(getLang("52226938"))
    -- self.ui.m_titleTxt:setString(getLang('52226938'))--52226938=航海贸易

    return true
end

function NCTradeView:refreshView()
    -- times
    local speedInfo = self.control:getSpeedInfo()
    self.ui.m_lblSpeedTimes1:setString(getLang('52226940', ''))-- 52226940=加速次数：{0}
    self.ui.m_lblSpeedTimes:setString(speedInfo.speedTimes..'/'..speedInfo.speedLimit)
    -- tableview
    self.m_dataList = self.control:getShipList()
    Utils.reloadData(self.m_tableView)

    if self.m_oneButton then
        local unlockNum = self:getUnlockNum()
        self.ui.m_btnOneSend:setVisible(unlockNum > 1)
        self.ui.m_btnOneReward:setVisible(unlockNum > 1)
        self.ui.m_btnOneSend:setEnabled(true)
        self.ui.m_btnOneReward:setEnabled(true)
    end
end

function NCTradeView:cellSizeForTable(tab, idx)
    return 640, 230
end

function NCTradeView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.NightCity.dockCity.NCTradeCell'):create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCTradeView:numberOfCellsInTableView(tab, idx)
    return #self.m_dataList
end

function NCTradeView:onDockData(tbl)
    -- 船只列表
    self:refreshView()
end

function NCTradeView:onSelReward(rewardInfo)
    -- 选择奖励
    Utils.reloadData(self.m_tableView)
end

function NCTradeView:onSendShip(tbl)
    -- 派遣
    self:refreshView()
end

function NCTradeView:getItemCount(itemId)
    local _,info1 = utils.getItemNameByItemId(itemId)
    return info1 and info1:call("getCNT") or 0
end

function NCTradeView:onShipReward(tbl)
    -- 领奖
    self:refreshView()
    -- 弹脸获取奖励
    local arrayRet = CCArray:create()
    local rewardArray = {}
    self:onShipRewardByItem(tbl.goodsObj, rewardArray)

    createTableFlyReward(rewardArray)


end

function NCTradeView:onRecallShip(tbl)
    -- 召回
    self:refreshView()
end

function NCTradeView:onSpeedUp(tbl)
    -- 加速
    self:refreshView()
end

function NCTradeView:onEnter()
    local ncControl = NightCityController:getInstance()
    ncControl:listen(NightCityEvents.DockOnData, self.onDockData, self)
    ncControl:listen(NightCityEvents.DockOnSelect, self.onSelReward, self)
    ncControl:listen(NightCityEvents.DockOnSendShip, self.onSendShip, self)
    ncControl:listen(NightCityEvents.DockOnShipReward, self.onShipReward, self)
    ncControl:listen(NightCityEvents.DockOnRecallShip, self.onRecallShip, self)
    ncControl:listen(NightCityEvents.DockOnSpeedUp, self.onSpeedUp, self)
    ncControl:listen(NightCityEvents.DockOnOneKeyShipReward, self.onShipRewardByArray, self)
    self.control:reqData()
end

function NCTradeView:onExit()
    NightCityController:getInstance():ignoreScope(self)
    NightCityController:getInstance():trigger(NightCityEvents.DockRefreshState)
end

function NCTradeView:getUnlockNum()
    local unclockNum = 0
    for i,v in ipairs(self.m_dataList) do
        if not v.lock then
            unclockNum = unclockNum  + 1
        end
    end
    return  unclockNum
end

function NCTradeView:getRewardNum()
    local data = self.m_dataList
    local rewardNum = 0
    for i,v in ipairs(data) do
        if v.state then
            local state = tonumber( v.state)
            if state == 3  then
                rewardNum = rewardNum + 1
            end
        end
    end
    return rewardNum
end

function NCTradeView:getSendNum()
    local data = self.m_dataList
    local sendNum = 0
    for i,v in ipairs(data) do
        if v.state then
            local state = tonumber( v.state)
            if state == 1 and not string.isNilOrEmpty(v.itemId)then
                sendNum = sendNum + 1
            end
        end
    end
    return sendNum
end

function NCTradeView:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self:getRewardNum() > 0 then
        self.ui.m_btnOneReward:setEnabled(false)
        self.control:reqOneKeyReward()
    else
        --52247736=没有可领取的奖励
        LuaController:flyHint("", "", getLang("52247736"))
    end 
end

function NCTradeView:onClickSend()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self:getSendNum()  > 0 then
        self.ui.m_btnOneSend:setEnabled(false)
        self.control:reqOneKeySend()
    else
        --52247735=没有可派遣船只
        LuaController:flyHint("", "", getLang("52247735"))
    end
end

function NCTradeView:onShipRewardByArray(tbl)
    local rewardArray = {}
    for i,v in ipairs(tbl.goodsArray) do
        self:onShipRewardByItem(v, rewardArray)
    end
    createTableFlyReward(rewardArray)
    self:refreshView()
end

function NCTradeView:onShipRewardByItem(data, rewardArray)
    local t = {}
    t.type = "7" -- R_GOODS
    t.value = {}
    t.value.rewardAdd = data.addNum 
    t.value.itemId = data.itemId
    local cnt = self:getItemCount(data.itemId)
    t.value.count = tostring(cnt)
    table.insert(rewardArray, t)
    return rewardArray
end

return NCTradeView
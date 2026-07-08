--[[
    EpochInfoView
    纪元主界面
]]

local EpochInfoView = class('EpochInfoView', PopupBaseView)

function EpochInfoView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "Epoch_face")
    local view = EpochInfoView.new()
     Drequire("game.Epoch.EpochInfoView_ui"):create(view, 1)
     if view:initView() then
         return view
     end
end

function EpochInfoView:initView()
    self.m_controller = require("game.Epoch.EpochController").getInstance()
    self.m_controller:sendGetEpochInfoCmd()
    self.ui.m_rightsTableView:setTouchEnabled(false)
    self:initEpochTableView()
    return true
end

function EpochInfoView:initEpochTableView()
    local listViewSize = self.ui.m_epochTableNode:getContentSize()

    self.m_epochData = self.m_controller:getAllEpoch()

    local function createFunc(index)
        local retView = Drequire("game.Epoch.EpochInfoCell"):create({
                    viewSize = listViewSize,
                    itemData = self.m_epochData[index+1],
                    index = index
                }, self)
        return retView
    end

    local function refreshFunc(cell, index)
        cell:refreshCell({
                itemData = self.m_epochData[index+1],
                index = index
            })
    end

    local function cellMoveEvent(cell, index)
        self.m_selIndex = index
        self:refreshStatus()
        self:refreshReward()
        self:refreshRights()
    end

    local function cellTouchedEvent(cell, index)
        return
    end

    self.m_tableCircle = Drequire("game.utility.TableViewCircle").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellTouchedEvent = cellTouchedEvent,
        cellNum     = #self.m_epochData,
        cellSize    = listViewSize,
    })

    self.ui.m_epochTableNode:addChild(self.m_tableCircle)
    self.m_selIndex = 0
end

function EpochInfoView:onClickGetButton()
    local curEpochData = self.m_epochData[self.m_selIndex+1]
    -- 领奖状态：0不能领奖 1可以领奖 2已领奖
    if curEpochData and curEpochData:getRewardStatus() == EPOCH_REWARD_STATUS.CAN_GET then
        self.ui.m_getButton:setEnabled(false)
        self.m_controller:sendGetEpochRewardCmd(curEpochData:getEpochId())
    end
end

function EpochInfoView:onRightButtonClick()
    self.m_tableCircle:moveNextCell(self.m_selIndex + 1)
end

function EpochInfoView:onLeftButtonClick()
    self.m_tableCircle:moveNextCell(self.m_selIndex - 1)
end

function EpochInfoView:refreshView()
    self.m_epochData = self.m_controller:getAllEpoch()
    self.m_tableCircle:reloadData()
    local curEpoch = self.m_controller:getCurEpoch()
    if curEpoch then
        self.m_selIndex = curEpoch:getEpochOrder() - 1
    end
    self.m_tableCircle:moveNextCell(self.m_selIndex, true)
    self:refreshStatus()
    self:refreshReward()
    self:refreshRights()
end

function EpochInfoView:refreshStatus()
    if self.m_selIndex then
        local curEpochData = self.m_epochData[self.m_selIndex+1]
        local curEpochOrder = curEpochData and curEpochData:getEpochOrder() or nil
        if curEpochOrder then
            self.ui.m_epochNum:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("jianyuan_num_%d.png", curEpochOrder)))
        end

        if curEpochData and self.m_controller:isEpochArrived(curEpochData:getEpochId()) then
            self.ui.m_leftFire:setVisible(true)
            self.ui.m_rightFire:setVisible(true)
        else
            self.ui.m_leftFire:setVisible(false)
            self.ui.m_rightFire:setVisible(false)
        end
    end
end

function EpochInfoView:refreshReward()
    if self.m_selIndex then
        local curEpochData = self.m_epochData[self.m_selIndex+1]
        -- 领奖状态：0不能领奖 1可以领奖 2已领奖
        if curEpochData then
            local status = curEpochData:getRewardStatus()
            self.ui.m_getButton:setEnabled(status == EPOCH_REWARD_STATUS.CAN_GET)

            if status == EPOCH_REWARD_STATUS.HAVE_GOTTEN then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101312")) -- 101312=已领取
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101313")) -- 101313=领取
            end

            local rewardId = curEpochData:getEpochReward()
            if rewardId then
                local tempArr = GlobalData:call("getCachedRewardData", rewardId)
                if tempArr then
                    self.ui:setTableViewDataSource("m_rewardTableView", arrayToLuaTable(tempArr))
                else
                    GlobalData:call("requestRewardData", rewardId)
                end
            end
        end
    end
end

function EpochInfoView:refreshRights()
    local curEpochData = self.m_epochData[self.m_selIndex+1]
    if curEpochData then
        self.ui:setTableViewDataSource("m_rightsTableView", curEpochData:getLordRights())
    end
end

function EpochInfoView:onEnter()
    self:setTitleName(getLang("52145660"))
    registerScriptObserver(self, self.refreshView, "EpochInfoView:refreshView")
    registerScriptObserver(self, self.refreshReward, "EpochInfoView:refreshReward")
    registerScriptObserver(self, self.refreshReward, MSG_GET_REWARD_DETAIL_BACK)
end

function EpochInfoView:onExit()
    unregisterScriptObserver(self, "EpochInfoView:refreshView")
    unregisterScriptObserver(self, "EpochInfoView:refreshReward")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

return EpochInfoView
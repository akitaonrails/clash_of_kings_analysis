local RewardListShowView = class("RewardListShowView",
    function()
        return PopupBaseView:create()
    end
)
RewardListShowView.__index = RewardListShowView

function RewardListShowView:create(param)
    local view = RewardListShowView.new()
    Drequire("commonView.RewardListShowView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function RewardListShowView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_pTableView1", "commonView.RewardListShowCell", 1, 5, "NewbeeCastlePopupCell")
end

function RewardListShowView:initView(param)
    registerTouchHandler(self)

    self.extReward = param.extReward
    self.m_rewardId = param.rewardId
    self.m_titleName = param.titleName
    local reward = clone(param.reward or {})
    self.m_reward = reward
    self._callBack = param.callBack
    self.rewardInfo = param.rewardInfo
    local btnName = param.btnName or getLang("101274")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, btnName)
    if param.btnGrey then
        self.ui.m_btnOk:setEnabled(false)
    end

    self:registerTouchFuncs()
    local titleName = param.titleName or getLang("105114")
    self.ui.m_titleLabel:setString(titleName)

    local function refreshData()
        local data = {}
        for i, info in pairs(reward) do
            data[i] = {}
            data[i].reward = info
            data[i].touchParentNode = self.ui.m_tableNode
        end
        self.ui:setTableViewDataSource("m_pTableView1", data)
    end
    
    refreshData()

    -- 支持多个rewardId
    if not table.isNilOrEmpty(param.extReward) then
        local rewardData = {}
        local function doRefresh() 
            for k, v in ipairs(rewardData or {}) do
                for _, value in ipairs(v or {}) do 
                    table.insert(reward, value)
                end
            end

            refreshData()
        end
        XEvtTimer:getMultiReward(param.extReward, function()
            for i = 1, #param.extReward do
                XEvtTimer:getRewardById(param.extReward[i], function(rwdData)
                    rewardData[i] = rwdData
                end)
            end
    
            doRefresh()
        end)
    end

    if param.rewardInfo and #param.rewardInfo > 1 and atoi(param.rewardInfo[2]) == -1 then
        self.ui.m_infoBtn:setVisible(false)
    else
        if CCCommonUtilsForLua:isFunOpenByKey("box_show_rate") then
            -- dump(reward, "RewardListShowView:initView")
            -- if reward[1] and reward[1].value and reward[1].value.rate then
            --     self.ui.m_infoBtn:setVisible(true)
            -- else
            --     self.ui.m_infoBtn:setVisible(false)
            -- end
            self.ui.m_infoBtn:setVisible(self:isInfoBtnVisible(reward))
        else
            self.ui.m_infoBtn:setVisible(false)
        end
    end

    return true
end
--叹号概率显示
function RewardListShowView:isInfoBtnVisible(reward)
    if table.isNilOrEmpty(reward) then
        return false
    end
    for i,v in ipairs(reward) do
        if v.value and v.value.rate and v.value.rate ~=  "100" then
            return true
        end
    end
    return false
end

function RewardListShowView:refreshData()
    if self.rewardInfo and not string.isNilOrEmpty(self.rewardInfo[3]) and self.rewardInfo[3] ~= "0" then --赛季箱
		return
	end
    local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
    local rwdData = arrayToLuaTable(rwd)
    self:initView({rewardId = self.m_rewardId, reward = rwdData, btnName = getLang("101274"), titleName = self.m_titleName, extReward = self.extReward})
end

function RewardListShowView:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)

end

function RewardListShowView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function RewardListShowView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function RewardListShowView:onTouchMoved(x, y)

end

function RewardListShowView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        PopupViewController:call("removeLastPopupView")
    end
end

function RewardListShowView:onOkBtnClick()
    if self._callBack then
        self._callBack()
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removeLastPopupView")
end

function RewardListShowView:onInfoBtnClick()
    if #self.m_reward > 0 then
        local view = Drequire("game.CommonPopup.RewardListRateView"):create(self.m_reward)
        PopupViewController:addPopupView(view)
    end
end

function RewardListShowView:setRateBtnStatus(isVisible)
    self.ui.m_infoBtn:setVisible(isVisible)
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return RewardListShowView




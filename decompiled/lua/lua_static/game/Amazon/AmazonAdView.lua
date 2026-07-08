--[[
    AmazonAdView
    亚马逊广告界面
]]

local Utils = Drequire('game.formationTrain.utils.Utils')

local AmazonAdView = class("AmazonAdView", PopupBaseView)

function AmazonAdView:create()
    local view = AmazonAdView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "Common_517_face")
    Drequire("game.Amazon.AmazonAdView_ui"):create(view)
    if view:initView() then
        return view
    end

    return nil
end

function AmazonAdView:initView()
    -- start_time end_time reward
    local now = getTimeStamp()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("amazon_activity_reward")
    for _, config in pairs(xmlData) do
        local startTime = Utils.formatDateToTime(config.starttime)
        if startTime <= now then
            local endTime = config.endtime ~= "" and Utils.formatDateToTime(config.endtime) or nil
            if endTime == nil or endTime > now then
                self.m_curConfig = config
                if self.m_curConfig.reward == nil or self.m_curConfig.reward == "" then
                    return false
                end
                
                self.m_curConfig.rewardArr = string.split(self.m_curConfig.reward, "|")
                break
            end
        end
    end

    if not self.m_curConfig then
        LuaController:flyHint("", "", getLang("102515"))   --102515=即将开放，敬请期待！
        return false
    end
    
    local rewardData = {}

    if #self.m_curConfig.rewardArr > 0 then
        local requestReward = {}
        for _, rewardId in ipairs(self.m_curConfig.rewardArr) do
            local tempArr = GlobalData:call("getCachedRewardData", rewardId)
            if not tempArr then
                table.insert(requestReward, rewardId)
            end
        end

        if #requestReward == 0 then
            self:refreshView()
        else
            GlobalData:call("requestMultiRewardData", requestReward)
        end
    end

    return true
end

function AmazonAdView:refreshView()
    local amazonRewards = {}
    for index, rewardId in ipairs(self.m_curConfig.rewardArr) do
        table.insert(amazonRewards, {
            cellType = "label",
            cellIndex = index,
        })

        local rewardArr = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
        for _, rewardInfo in ipairs(rewardArr) do
            local rewardData = {
                type = rewardInfo.type,
                value = rewardInfo.value,
            }
    
            if rewardInfo.rewardCount then
                rewardData.rewardCount = atoi(rewardInfo.rewardCount)
            end
    
            rewardData.cellType = "reward"
            table.insert(amazonRewards, rewardData)
        end
    end

    self.ui:setTableViewDataSource("m_tableView", amazonRewards)
end

function AmazonAdView:onEnter()
    registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function AmazonAdView:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function AmazonAdView:onClickGoto()
    PopupViewController:call("removePopupView", self)

    local view = Drequire("game.activity.web.WebActivityView"):create(nil, "AmazonActivity")
    PopupViewController:addPopupInView(view)
end

function AmazonAdView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

return AmazonAdView
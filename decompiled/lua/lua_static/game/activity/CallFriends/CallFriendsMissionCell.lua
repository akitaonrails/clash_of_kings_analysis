local CallFriendsMissionCell = class("CallFriendsMissionCell", function()
    return cc.Layer:create()
end)

local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()

function CallFriendsMissionCell:create(idx)
    local ret = CallFriendsMissionCell.new()
    Drequire("game.activity.CallFriends.CallFriendsMissionCell_ui"):create(ret)
    return ret
end

function CallFriendsMissionCell:refreshCell(info, idx)
    -- dump(info, "missionCellInfo ~~~~~~~~~~~~~~~~~")
    self.dataSource = info
    self.idx = idx

    if info.updateDotCallback then
        self.updateDotCallback = info.updateDotCallback
    end

    self.ui.m_particleNode:removeAllChildren()
    self.ui.m_particleNode2:removeAllChildren()

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
    self.friendUid = info.friendUid
    --好友名称
    self.ui.m_nameTTF:setString(info.friendName)
    --  好友关系
    if info.depth == "1" then
        self.ui.m_relationshipTTF:setString(getLang("9700333"))
    elseif info.depth == "2" then
        self.ui.m_relationshipTTF:setString(getLang("9700334"))
    end
    -- 等级
    self.ui.m_levelTTF:setString(info.mbLevel)
    -- 服务器
    self.ui.m_serverTTF:setString(info.friendServerId)
    -- 宝箱状态
    -- if self.chestState==nil then
    self.chestState = info.boxState
    -- end
    if self.chestState == "0" then
        self.ui.m_chestEnabled:setVisible(true)
        self.ui.m_chestDisabled:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_chestEnabled, true)
    elseif self.chestState == "1" then
        self.ui.m_chestEnabled:setVisible(false)
        self.ui.m_chestDisabled:setVisible(true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_chestDisabled, true)
    elseif self.chestState == "2" then
        self.ui.m_chestEnabled:setVisible(true)
        self.ui.m_chestDisabled:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_chestEnabled, false)
        -- 宝箱粒子特效
        local prefix = "Feedback_"
        local count = 4
        for i = 2, count do
            local particle = ParticleController:call("createParticle", prefix .. i)
            particle:setPositionType(1)
            particle:setScale(0.6)
            self.ui.m_particleNode:addChild(particle)
        end
        local particle2 = ParticleController:call("createParticle", "Feedback_1")
        particle2:setPositionType(1)
        particle2:setScale(0.6)
        self.ui.m_particleNode2:addChild(particle2)
    end
end

function CallFriendsMissionCell:onEnter()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_dailyTaskBtn, getLang("9700359"))

    registerScriptObserver(self, self.sendReward2Player, "MSG_CF_DailyMission_RewardBack")
end

function CallFriendsMissionCell:onExit()
    unregisterScriptObserver(self, "MSG_CF_DailyMission_RewardBack")
end

function CallFriendsMissionCell:onTouchBegan(x, y)
    self.touchType = nil
    if touchInside(self.ui.m_chestEnabled, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function CallFriendsMissionCell:onTouchMoved(x, y)
end

function CallFriendsMissionCell:onTouchEnded(x, y)
    if touchInside(self.ui.m_chestEnabled, x, y) and self.touchType == 1 and self.ui.m_chestEnabled:isVisible(true) then
        if self.chestState == "0" then
            local view = Drequire("commonView.RewardListShowView"):create({
                ["rewardId"] = callFriendsCtrl.dailyMissionRewardId,
            })
            PopupViewController:addPopupView(view)
            GlobalData:call("requestRewardData", callFriendsCtrl.dailyMissionRewardId)
        elseif self.chestState == "2" then
            local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()
            callFriendsCtrl:reqDailyMissionReward(self.friendUid)
        end
    end
end

function CallFriendsMissionCell:onClickTaskDetail()
    local view = Drequire("game.activity.CallFriends.CallFriendsMissionDetailView"):create(self.friendUid)
    PopupViewController:addPopupView(view)
end

function CallFriendsMissionCell:sendReward2Player(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.infoDic.childUid ~= self.friendUid then return end
    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)
    self.chestState = "1"
    if callFriendsCtrl.dotCount3 > 0 then
        callFriendsCtrl.dotCount3 = callFriendsCtrl.dotCount3 - 1
        self.updateDotCallback()
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(callFriendsCtrl.activityId), "activityId")
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict) 
    end
    self:refreshCell(self.dataSource, self.idx)
end

return CallFriendsMissionCell
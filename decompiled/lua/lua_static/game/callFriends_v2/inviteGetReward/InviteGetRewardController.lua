--@Description: 从已经绑定的玩家身上获取进度奖励
--@Author: HanXiaoQiang
--@Date: 2020-04-24 17:00:19
--@LastEditTime: 2020-04-24 17:00:26
--@LastEditors: HanXiaoQiang

local superClass = require("game.callFriends_v2.CallFriendsTemplateController")
local InviteGetRewardController = class("InviteGetRewardController",superClass)
local _instance = nil

INVITE_GETREWARD_COMMAND = {
    BASE_DATA = "callofcok.finishList", --请求界面协议
    GET_REWARD = "callofcok.finishReward", --请求获取宝箱奖励
}

INVITE_GETREWARD_NOTIFI = {
    UPDATE_VIEW = "invite.getReward.updateView", --刷新界面
}

function InviteGetRewardController:getInstance( )
    if _instance == nil then
        _instance = InviteGetRewardController.new()
    end
    return _instance
end

function InviteGetRewardController:ctor()
    self.super:ctor()
    CC_SYNTHESIZE(self,"_playerListData","PlayerListData",{})       --当前绑定玩家积分数据
    CC_SYNTHESIZE(self,"_maxProcess","MaxProcess",0)                --进度条最大值
end

function InviteGetRewardController:purge( )
    self.super:purge()    
    _instance = nil
end

--开关判断
function InviteGetRewardController:checkOpen( )
    return self._isOpen
end

--创建主界面
function InviteGetRewardController:createView( viewSize )
    local view = Drequire("game.callFriends_v2.inviteGetReward.InviteGetRewardListView"):create(viewSize)
    if view then
        return view
    end
end

--请求获取界面数据
function InviteGetRewardController:reqViewData()
    utils.requestServer(INVITE_GETREWARD_COMMAND.BASE_DATA, {}, nil, function(data)
        self:parseServerData(data)
        CCSafeNotificationCenter:postNotification(INVITE_GETREWARD_NOTIFI.UPDATE_VIEW)      
    end)
end

--解析服务器数据
function InviteGetRewardController:parseServerData(data)
    if data.max_process then
        self:setMaxProcess(atoi(data.max_process))
    end

    if data.bindedAry then
        for k,v in pairs(data.bindedAry) do
            local progressData = self:setProcessData(v or {}, atoi(v.compelteMax))
            v.progressData = progressData
        end
        self:setPlayerListData(data.bindedAry)
    end
end

--进度条奖励数据整理
function InviteGetRewardController:setProcessData(pInfo,processNum)
    local progressData = {}
    local uid = pInfo.uid
    for k, v in pairs(pInfo.processAry) do
        local _targetNum = tonumber(v.score)
        local _state = 0
        if atoi(v.rewarded) == 1 then
            _state = "1"
        else
            _state = processNum >= _targetNum and "2" or "0"
        end
        local _rewardId = v.rewardid
        local _rewardIndex = v.index
        table.insert(progressData,{
            uid = uid,
            reward = _rewardId, 
            state = _state, 
            target = _targetNum, 
            rewardIndex = _rewardIndex, 
            curPro = processNum, 
            maxPro = self:getMaxProcess()
        })
    end
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end

    if progressData and #(progressData) > 0 then
        table.sort(progressData, sortfunc)
        local len = #(progressData)
        for i = 1, len do --插入bottom数据
            progressData[i].getRewardFunc = function()
                self:reqGetProgressRwd(progressData[i].uid,progressData[i].rewardIndex)
            end
            if i == 1 then
                progressData[1].bottom = "0"
            else
                progressData[i].bottom = progressData[i - 1].target
            end
        end
    end
    return progressData
end

--请求获取奖励
function InviteGetRewardController:reqGetProgressRwd(uid,index)
    utils.requestServer(INVITE_GETREWARD_COMMAND.GET_REWARD, {{"uid",CCString:create(uid)},{"id",CCString:create(index)}}, nil, function(data)
        self:parseProgressRwd(data)
        CCSafeNotificationCenter:postNotification(INVITE_GETREWARD_NOTIFI.UPDATE_VIEW)      
    end)
end

function InviteGetRewardController:parseProgressRwd(data)
    local rewardArr = data.reward
    if rewardArr then
        GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
    end
end

return InviteGetRewardController
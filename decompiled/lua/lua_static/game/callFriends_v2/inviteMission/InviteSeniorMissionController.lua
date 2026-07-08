--@Description: 进阶任务数据
--@Author: HanXiaoQiang
--@Date: 2020-04-26 15:02:21
--@LastEditTime: 2020-04-26 15:02:25
--@LastEditors: HanXiaoQiang

local superClass = require("game.callFriends_v2.CallFriendsTemplateController")
local InviteSeniorMissionController = class("InviteSeniorMissionController",superClass)
local _instance = nil

INVITE_SENIOR_MISSION_NOTIFI = {
    UPDATE_VIEW = "msg.inviteFriends.seniorMission.update", --任务界面刷新

}

SENIOR_MISSION_COMMAND = {
    BASE_DATA = "callofcok.taskList", --请求界面协议
    GET_REWARD = "callofcok.reward",--领取任务奖励
}

function InviteSeniorMissionController:getInstance()
    if _instance == nil then
        _instance = InviteSeniorMissionController.new()
    end
    return _instance
end

function InviteSeniorMissionController:ctor( )
    self.super:ctor()
    CC_SYNTHESIZE(self,"_endTime","TaskEndTime",0)              --结束时间
    CC_SYNTHESIZE(self,"_isOver","IsOver",true)                 --是否已结束
    CC_SYNTHESIZE(self,"_taskData","TaskData",{})               --任务数据
end

function InviteSeniorMissionController:purge( )
    self.super:purge()
    _instance = nil
end

--任务界面
function InviteSeniorMissionController:createView( viewSize )
    local view = Drequire("game.callFriends_v2.inviteMission.InviteSeniorMissionView"):create(viewSize)
    if view then
        return view
    end
end

--开关判断
function InviteSeniorMissionController:checkOpen( )
    if getTimeStamp() * 1000 >= self:getTaskEndTime() then
        return false
    end
    --TODO
    return true
end

function InviteSeniorMissionController:reqData( )
    utils.requestServer(SENIOR_MISSION_COMMAND.BASE_DATA, {{"taskType",CCInteger:create(1)}}, nil, function(data)
        self:parseServerData(data)
        CCSafeNotificationCenter:postNotification(INVITE_SENIOR_MISSION_NOTIFI.UPDATE_VIEW)      
    end)
end

--解析服务器数据
function InviteSeniorMissionController:parseServerData(data)
    if data.taskAry then
        for k,v in pairs(data.taskAry) do
            v.process = v.num
            v.targetNum = v.config
            v.taskId = v.id
            v.state = atoi(v.rewarded)
        end
        self:setTaskData(data.taskAry)
    end
    if data.isOver then
        self:setIsOver(atoi(data.isOver) == 1)        
    end
    self:notifyUpdateRedNum()
end

--处理小红点
function InviteSeniorMissionController:getRedDotNum( )
    local count = 0
    for k, v in pairs(self:getTaskData()) do
        if v.state == 0 and tonumber(v.process) >= tonumber(v.targetNum) then
            count = count + 1
        end
    end
    return count
end

return InviteSeniorMissionController
local DailyTaskInfo = class("DailyTaskInfo")

function DailyTaskInfo:parse(dict)
    if(dict == nil)then
        return
    end
    if(dict.id == nil)then
        return
    end
    self.description = dict["desc-type"]
    self.taskName = dict["desc-group"]
    self.taskReward = dict["normal_reward"]
    self.boxReward = dict["special_reward"]
    self.icon = dict["icon"]
    self.gotype = dict["gotarge"]
    self.go = dict["go"]
    self.maxPhase = dict["maxNum"]
end

function DailyTaskInfo:parseServerDic(dict)
    if dict==nil then
        return
    end
    if(dict["state"]) then
        self.state = dict["state"]
    end
    if(dict["num"]) then
        self.currPhase = dict["num"]
    end
    if(dict["id"])then
        self.id = dict["id"]
    end
    if(dict["type"])then
        self.type = dict["type"]
    end
    if(dict["newDailyTaskBoxRewardId"])then
        self.boxId = dict["newDailyTaskBoxRewardId"]
    end
    if(dict["newDailyTaskBoxRewardState"])then
        self.boxState = dict["newDailyTaskBoxRewardState"]
    end
end
return DailyTaskInfo

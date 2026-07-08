local ActivityBlessingConfig = class("ActivityBlessingConfig")

local _ActivityBlessingConfigInstance = nil

function ActivityBlessingConfig.getInstance()
    if not _ActivityBlessingConfigInstance then
        _ActivityBlessingConfigInstance = ActivityBlessingConfig.new()
    end
    return _ActivityBlessingConfigInstance
end

--spring_festival_task表
function ActivityBlessingConfig:getTaskConfig(actId, taskId)
    local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_new_bp_task")
    if actId == ActivityBlessingType.BLESS_TYPE_1 then
        if table.isNilOrEmpty(self.taskConfig1)  then
            self.taskConfig1 = {}
            for k,v in pairs(xmlData) do
                if v.activityId == actId then
                    self.taskConfig1[v.id] = v
                end
            end
        end
        return  self.taskConfig1[taskId] or {}
    elseif actId == ActivityBlessingType.BLESS_TYPE_2 then
        if table.isNilOrEmpty(self.taskConfig2)  then
            self.taskConfig2 = {}
            for k,v in pairs(xmlData) do
                if v.activityId == actId then
                    self.taskConfig2[v.id] = v
                end
            end
        end
        return  self.taskConfig2[taskId] or {}
    end
    return {}
end

return ActivityBlessingConfig

local HolyLandBPConfig = class("HolyLandBPConfig")

local _HolyLandBPConfigInstance = nil

function HolyLandBPConfig.getInstance()
    if not _HolyLandBPConfigInstance then
        _HolyLandBPConfigInstance = HolyLandBPConfig.new()
    end
    return _HolyLandBPConfigInstance
end

--spring_festival_task表
function HolyLandBPConfig:getTaskConfig(actId, taskId)
    local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_new_bp_task")
    if actId == "57747" then
        if table.isNilOrEmpty(self.taskConfig1)  then
            self.taskConfig1 = {}
            for k,v in pairs(xmlData) do
                if v.activityId == actId then
                    self.taskConfig1[v.id] = v
                end
            end
        end
        return  self.taskConfig1[taskId] or {}
    end
    return {}
end

return HolyLandBPConfig

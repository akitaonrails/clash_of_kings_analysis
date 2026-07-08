local DonateRankController = class("DonateRankController")

function DonateRankController:ctor()

end

function DonateRankController:getActivityEndAt()
    local obj = ActivityController:call("getInstance"):call("getActObj", self:getActivityId())
    if obj then
        local endAt = tonumber(obj:getProperty("endTime")) / 1000
        return endAt
    end
end

function DonateRankController:getTopFaceName(rankType)
    local configId
    if rankType == "all" then
        configId = "34051001"
    else
        configId = "34051000"
    end
    local aniName = CCCommonUtilsForLua:call("getPropByIdGroup", "donate_server_process_rank", configId, "res_ani")
    return aniName
end

return DonateRankController
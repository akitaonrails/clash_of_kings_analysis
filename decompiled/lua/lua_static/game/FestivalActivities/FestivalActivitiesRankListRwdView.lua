local FestivalActivitiesRankListRwdView =
    class(
    "FestivalActivitiesRankListRwdView",
    function()
        return PopupBaseView:create()
    end
)

FestivalActivitiesRankListRwdView.__index = FestivalActivitiesRankListRwdView

function FestivalActivitiesRankListRwdView:create(actId, rank, rewardInfo)
    local view = FestivalActivitiesRankListRwdView.new()
    Drequire("game.FestivalActivities.FestivalActivitiesRankListRwdView_ui"):create(view, 0)
    if view:initView(actId, rank, rewardInfo) then
        return view
    end
end

function FestivalActivitiesRankListRwdView:initView(actId, rank, rewardInfo)
    self.actId = actId
    self.rewardInfo = rewardInfo
    self.ui.m_rankTitle:setString(getLang("171029", rank == -1 and getLang("150290") or rank))
    self:refreshView()
    return true
end

function FestivalActivitiesRankListRwdView:refreshView()
    if self.rewardInfo then
        local rewardList = string.split(self.rewardInfo, "|")
        local listData = {}
        for k, v in pairs(rewardList) do
            local rank = string.split(v, ";")[1]
            if string.split(rank, "-")[1] == string.split(rank, "-")[2] then
                rank = string.split(rank, "-")[1]
            end
            listData[#listData + 1] = {
                data = rank,
                showType = 2
            }
            local rewardId = string.split(v, ";")[2]
            local rwd = GlobalData:call("getCachedRewardData", rewardId)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                GlobalData:call("checkAndRequestRewardData", rewardId)
            end
            for kk, vv in pairs(rwdData) do
                listData[#listData + 1] = {
                    data = vv,
                    showType = 1
                }
            end
        end
        self.ui:setTableViewDataSource("m_listTableView", listData)
    end
end

function FestivalActivitiesRankListRwdView:onEnter()
    self:setTitleName(getLang(CCCommonUtilsForLua:call("getPropById", self.actId, "name")) .. getLang("105848"))
    registerScriptObserver(self, self.refreshView, MSG_GET_REWARD_DETAIL_BACK)
end

function FestivalActivitiesRankListRwdView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

return FestivalActivitiesRankListRwdView

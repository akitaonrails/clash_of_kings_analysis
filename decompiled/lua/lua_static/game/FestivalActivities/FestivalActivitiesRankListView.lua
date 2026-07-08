local FestivalActivitiesRankListView =
    class(
    "FestivalActivitiesRankListView",
    function()
        return PopupBaseView:create()
    end
)

FestivalActivitiesRankListView.__index = FestivalActivitiesRankListView

---------------------------请求排行信息---------------------------
local ReqFestivalRankCmd = class("ReqFestivalRankCmd", LuaCommandBase)
function ReqFestivalRankCmd.create(activityId, callBack)
    local ret = ReqFestivalRankCmd.new()
    ret:initWithName("festivalview.rank")
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret._callBack = callBack
    return ret
end

function ReqFestivalRankCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    dump(tbl, "ReqFestivalRankCmd:handleReceive+++",10)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function FestivalActivitiesRankListView:create(actId)
    local view = FestivalActivitiesRankListView.new()
    Drequire("game.FestivalActivities.FestivalActivitiesRankListView_ui"):create(view, 0)
    if view:initView(actId) then
        return view
    end
end

function FestivalActivitiesRankListView:initView(actId)
    self.actId = actId
    self:reqData()
    self:setTitleTxt()
    return true
end

--设置各种标题
function FestivalActivitiesRankListView:setTitleTxt()
    self:setTitleName(getLang(CCCommonUtilsForLua:call("getPropById", self.actId, "name"))..getLang("108100"))
    if self.actId == "57379" then
        self.ui.m_textTitle1:setString(getLang("137636"))
        self.ui.m_textTitle2:setString(getLang("650063"))
    end
end

function FestivalActivitiesRankListView:reqData()
    local function callBackFunc(tbl)
        self:onRankDataBack(tbl)
    end
    local cmd = ReqFestivalRankCmd.create(self.actId, callBackFunc)
    cmd:send()
end

function FestivalActivitiesRankListView:onRankDataBack(data)
    self.selfRank = -1
    if data.rank2RewardStr then
        self.rewardInfo = data.rank2RewardStr
    end
    if data.refreshTime then
        self.nextRefreshTime = data.refreshTime/1000
        self:updateTime(0)
    end
    if data.retArr then
        --遍历查找自己排名
        local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid") 
        for k, v in pairs(data.retArr) do
            if v.uid == uid then
                self.selfRank = v.rank
            end
        end
        self.ui:setTableViewDataSource("m_listTableView", data.retArr)
    end
    self.ui.m_rankTitle:setString(getLang("171029",self.selfRank == -1 and getLang("150290") or self.selfRank))
end

function FestivalActivitiesRankListView:updateTime()
    if self.nextRefreshTime then
        local now = getTimeStamp()
        local lastTime = self.nextRefreshTime - now
        if lastTime < 0 then
            lastTime = 0
            self:reqData()
        end
        self.ui.m_timeLeftText:setString(format_time(lastTime))
    end
end

function FestivalActivitiesRankListView:onEnter()
    self:setTitleTxt()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function FestivalActivitiesRankListView:onExit()
    if self.m_entryId then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    	self.m_entryId = nil
    end
end

function FestivalActivitiesRankListView:onTipBtnClick()
    PopupViewController:call("addPopupView", TipsView:call("create", getLang("108106")))
end

function FestivalActivitiesRankListView:onClickRewardBtn()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesRankListRwdView"):create(self.actId, self.selfRank, self.rewardInfo)
    PopupViewController:addPopupInView(view)
end

return FestivalActivitiesRankListView

--全民活动
local AllPeopleActCtr = class("AllPeopleActCtr")

local  AllPeopleActInstance = nil

function AllPeopleActCtr.getInstance()
    if not AllPeopleActInstance then
        AllPeopleActInstance = AllPeopleActCtr.new()
    end

    return AllPeopleActInstance
end

function AllPeopleActCtr:ctor()
    self.data = {}
    self.actId = "57572"
    self.data = {}
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    --para1 = "57155;671363;671366|57404;671364;671367|1;671365;671368"
  
    local xmlData = string.split(para1,"|")
    if #xmlData > 0 then
        for i, v in ipairs(xmlData) do
            -- body
            local temp = string.split(v,";")
            local data = {actId = temp[1] or "",title = temp[2] or "",desc = temp[3] or ""}
            
            if temp[1] == "1" then
                --节日活动 
                local FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
                local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
                data.icon = festivalConfig and festivalConfig.icon[1] or ""
            end
            table.insert(self.data,data)
        end
    end
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    --para2 = "671369;671370"
    self.tipDialog = string.split(para2,";")
end

function AllPeopleActCtr:reqData()
    utils.requestServer( 'festivalview.data', 
          {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
          self:parseData(tbl)
          CCSafeNotificationCenter:postNotification("AllPeopleActView_refresh")
      end )
end
function AllPeopleActCtr:parseData(tbl)
    -- body
    if tbl.infos then
       for i, v in ipairs(tbl.infos) do
            --state 0 可领奖 1 已领奖
            local  index = tonumber(v.type) + 1
            if self.data[index] then
                local data = self.data[index]
                data.type = tonumber(v.type)
                data.startTime = tonumber(v.start)
                data.endTime = tonumber(v.endTime)
                data.rewardId = v.reward
                data.state = tonumber(v.state)
                data.getRewardFunc = function ()
                    self:reqRewardData(data.type)
                end
            end
        end
    end
end

function AllPeopleActCtr:reqRewardData(type)
    utils.requestServer( 'festivalview.reward', 
          {{"activityId",CCString:create(self.actId)},{"rewardType",CCInteger:create(type)}}, nil, function ( tbl )
            if tbl.awards then
                createTableFlyReward(tbl.awards)
            end
            self:parseData(tbl)
            if  self.tipDialog[type + 1] and self.tipDialog[type + 1] ~= "" then
                LuaController:flyHint("", "",  getLang(self.tipDialog[type + 1]))
            end
            CCSafeNotificationCenter:postNotification("AllPeopleAct_refresh")
      end )
end

----主UI ICON----
function AllPeopleActCtr:checkIcon()
    if isCrossServerNow() then return end
    if CCCommonUtilsForLua:isFunOpenByKey("national_celebrate") == false then return end
    local actObj = ActivityController:call("getActObj",  self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
            self:tryCreateIcon()
        end
    end
end

function AllPeopleActCtr:getIconConfig()
    return {iconName = "game.activity.AllPeopleActivity.AllPeopleActIcon", iconType = 6, order = 2}
end
function AllPeopleActCtr:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function AllPeopleActCtr:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function AllPeopleActCtr:showPopView()
    if isCrossServerNow() then return end
    --if CCCommonUtilsForLua:isFunOpenByKey("national_celebrate") == false then return end
    local view = Drequire("game.activity.AllPeopleActivity.AllPeopleActView"):create()
    PopupViewController:addPopupView(view)
end


function AllPeopleActCtr:purge()
    AllPeopleActInstance = nil
end

return AllPeopleActCtr

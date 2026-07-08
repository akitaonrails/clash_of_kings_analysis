--七日签到活动 控制（单例 + 拉取数据 / 领奖）
--[[ sevenDaySignIn.data 返回示例：
  activityId   string  活动 id
  reward_type  int     奖励类型（如 1）
  rewards      array   七天项，每项：
    itemId         number|string  道具 id
    itemNum        number|string  数量
    day            int            第几天 1-7
    state          int            0 未达条件 1 可领 2 明日可领 3 已领
    canRewardTime  long(可选)     state=2 时可领取时间戳（毫秒）

  sevenDaySignIn.reward 入参 day：int，领第几天；day=0 表示一键领取当前所有可领
  返回：reward 本次发放的道具列表（飘奖励）；activityId、reward_type、rewards 与 data 结构一致
]]
local SignInRewardState = {
    NOT_READY = 0,
    CAN_REWARD = 1,
    TOMORROW = 2,
    RECEIVED = 3,
}

local SevenDaySignInCtl = class("SevenDaySignInCtl")
SevenDaySignInCtl.SignInRewardState = SignInRewardState

local _SevenDaySignInCtlInstance = nil

function SevenDaySignInCtl.getInstance()
    if not _SevenDaySignInCtlInstance then
        _SevenDaySignInCtlInstance = SevenDaySignInCtl.new()
    end
    return _SevenDaySignInCtlInstance
end

function SevenDaySignInCtl:ctor()
    self.activityId = "57763"
    self.funOpenKey = "SevenDaySign_open"
    self.uiData = nil
    self.rewardType = 0
    self.rewardsList = {}
    self.rewardsByDay = {}
end

function SevenDaySignInCtl:applyDataPayload(tbl)
    if not tbl then
        return
    end
    self.uiData = tbl
    if tbl.activityId and tostring(tbl.activityId) ~= "" then
        self.activityId = tostring(tbl.activityId)
    end
    if tbl.reward_type ~= nil then
        self.rewardType = tonumber(tbl.reward_type) or 0
    end
    if tbl.rewards then
        self:parseRewardsList(tbl.rewards)
    end
end

function SevenDaySignInCtl:parseRewardsList(rewards)
    self.rewardsList = {}
    self.rewardsByDay = {}
    if not rewards then
        return
    end
    for _, raw in ipairs(rewards) do
        local row = raw
        if type(raw) == "userdata" and raw.getObject then
            row = dictToLuaTable(raw) or {}
        elseif type(raw) ~= "table" then
            row = {}
        end
        local state = tonumber(row.state) or SignInRewardState.NOT_READY
        local item = {
            itemId = row.itemId ~= nil and tostring(row.itemId) or "",
            itemNum = math.floor(tonumber(row.itemNum) or 0),
            day = tonumber(row.day) or 0,
            state = state,
            canRewardTime = tonumber(row.canRewardTime) or 0,
        }
        table.insert(self.rewardsList, item)
        if item.day >= 1 and item.day <= 7 then
            self.rewardsByDay[item.day] = item
        end
    end
    table.sort(self.rewardsList, function(a, b)
        return a.day < b.day
    end)
end

---是否满足：非跨服 + 功能开关 SevenDaySign_open；为 true 时加载 SevenDayReward_face；isPopTip 为 true 时失败会飘字
function SevenDaySignInCtl:check(isPopTip)
    isPopTip = isPopTip == true
    if isCrossServerNow() then
        if isPopTip then
            LuaController:flyHint("", "", getLang("610002"))
        end
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey(self.funOpenKey) then
        if isPopTip then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        end
        return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", "SevenDayReward_face")
    return true
end

---拉取七日奖励与领奖状态（sevenDaySignIn.data）
function SevenDaySignInCtl:reqUIData()
    if not self:check() then
        return
    end
    utils.requestServer(
        "sevenDaySignIn.data",
        {},
        nil,
        function(tbl)
            self:applyDataPayload(tbl)
            gNotifierCenter:trigger("msg_SevenDaySignIn_refresh")
        end,
        nil
    )
end

----主UI ICON----
function SevenDaySignInCtl:checkIcon()
    if self:check() then
       self:tryCreateIcon()
    end
end


function SevenDaySignInCtl:getIconConfig()
   return { iconName = "game.activity.seven_day_sign_in.SevenDaySignInIcon", iconType = 6, order = 2 }
end
function SevenDaySignInCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SevenDaySignInCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function SevenDaySignInCtl:setSevenCaravanReward(tbl)
   
    local rewards = tbl.reward or {}
    local array = {}
    local array2 = {}
    for key, value in ipairs(rewards) do
        if value.itemId then
            local temp = {
                type = "7",
                value = value,
            }
            local newItem = clone(temp)
            newItem.value.count = value.rewardAdd
            table.insert(array2, newItem)
            table.insert(array, temp)
        else
            local newItem = clone(value)
            newItem.value.count = value.value.rewardAdd
            table.insert(array2, newItem)
            table.insert(array, value)                                                                                                                                                                                                                                                                                                                           
        end
    end
 

    createTableFlyReward(array)
end
---领取奖励 sevenDaySignIn.reward：day 为第几天(1-7)；day=0 一键领取所有可领
function SevenDaySignInCtl:reqReceiveReward(day)
    if not self:check() then
        return
    end
    day = math.floor(tonumber(day) or 0)
    utils.requestServer(
        "sevenDaySignIn.reward",
        {
            { "day", CCInteger:create(day) },
        },
        nil,
        function(tbl)
            -- 飘字 + 飞奖励展示，仅走 createTableFlyReward（内部含 flyHint / flyReward）
            self:setSevenCaravanReward(tbl)
            if tbl.rewards then
                self:applyDataPayload(tbl)
                gNotifierCenter:trigger("msg_SevenDaySignIn_refresh")
            else
                self:reqUIData()
            end
        end,
        nil
    )
end

function SevenDaySignInCtl:getRewards()
    return self.rewardsList
end

function SevenDaySignInCtl:getRewardByDay(day)
    day = tonumber(day)
    if not day or day < 1 or day > 7 then
        return nil
    end
    return self.rewardsByDay[day]
end

---activity_panel 配置的「奖励龙预览」模板 id；表字段名为 reward_dargon_id（兼容 reward_dragon_id）；无效或缺省为 109001
local DEFAULT_REWARD_PREVIEW_DRAGON_ID = "109001"

local function sevenDayDragonHasMaxTemplateRow(baseId)
    local bid = tostring(baseId or "")
    if bid == "" then
        return false
    end
    local xml = CCCommonUtilsForLua:getGroupByKey("dragon_new")
    if not xml then
        return false
    end
    for _, row in pairs(xml) do
        if tostring(row.base_id or "") == bid then
            local nextId = row.nextLevelItemId
            if nextId == nil or tostring(nextId) == "" or tostring(nextId) == "0" then
                return true
            end
        end
    end
    return false
end


function SevenDaySignInCtl:getOpenByLevel()
    local tmp = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "opLevel")
    if tmp  and tmp ~= "" then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv < tonumber(tmp) then
            return false 
        end
    end

    return true
end 
function SevenDaySignInCtl:getRewardGoldNums()
     return CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "reward") or 0
end 
  local mainCityLv = FunBuildController:call("getMainCityLv")
function SevenDaySignInCtl:getShowItemId()
     local tmp = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "itemId_d7")
     if tmp == nil or tostring(tmp) == "" then
        return "36045251"
     end
     return tmp 
end 

function SevenDaySignInCtl:getRewardPreviewDragonId()
    local actId = tostring(self.activityId or "")
    if actId == "" then
        return DEFAULT_REWARD_PREVIEW_DRAGON_ID
    end
    local raw = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "reward_dargon_id")
    if raw == nil or tostring(raw) == "" or string.trim(tostring(raw)) == "" then
        raw = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "reward_dragon_id")
    end
    raw = (raw ~= nil) and string.trim(tostring(raw)) or ""
    if raw == "" then
        return DEFAULT_REWARD_PREVIEW_DRAGON_ID
    end
    if not sevenDayDragonHasMaxTemplateRow(raw) then
        return DEFAULT_REWARD_PREVIEW_DRAGON_ID
    end
    return raw
end

function SevenDaySignInCtl:getRewardType()
    return self.rewardType or 0
end

---是否存在任意「可领奖」(state=1)
function SevenDaySignInCtl:hasAnyClaimableReward()
    for _, v in ipairs(self.rewardsList or {}) do
        if (tonumber(v.state) or 0) == SignInRewardState.CAN_REWARD then
            return true
        end
    end
    return false
end

---未来可领时间（毫秒）：所有奖励里 canRewardTime 大于当前时刻的最小值（多条则取最近的）
function SevenDaySignInCtl:getNearestFutureCanRewardTimeMs()
    local nowMs = getTimeStamp() * 1000
    local best = nil
    for _, v in ipairs(self.rewardsList or {}) do
        local t = tonumber(v.canRewardTime) or 0
        if t > nowMs then
            if not best or t < best then
                best = t
            end
        end
    end
    return best
end

function SevenDaySignInCtl:getActName()
    if self.activityId and self.activityId ~= "" then
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
        if name and name ~= "" then
            return getLang(name)
        end
    end
    return "七日签到"
end

---七日奖励是否已全部领取（需已拉到至少 7 条且均为已领）
function SevenDaySignInCtl:areAllSignInRewardsClaimed()
    if not self.rewardsList or #self.rewardsList < 7 then
        return false
    end
    for _, v in ipairs(self.rewardsList) do
        if (tonumber(v.state) or 0) ~= SignInRewardState.RECEIVED then
            return false
        end
    end
    return true
end

---主界面入口图标是否应显示：活动有效且仍有未领完的天
function SevenDaySignInCtl:shouldShowEntranceIcon()
    
    if not self:getOpenByLevel() then
        return false
    end

    if not self:check() then
        return false
    end
    if self:areAllSignInRewardsClaimed() then
        return false
    end

    
    return true
end

function SevenDaySignInCtl:getIconRedVisible()
    for _, v in ipairs(self.rewardsList or {}) do
        if (tonumber(v.state) or 0) == SignInRewardState.CAN_REWARD then
            return true
        end
    end
    return false
end

function SevenDaySignInCtl:isOpen()
    return self:check()
end

function SevenDaySignInCtl:showPopView()
    if not self:check(true) then
        return
    end
    local view = Drequire("game.activity.seven_day_sign_in.SevenDaySignInRewardView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function SevenDaySignInCtl:purge()
    self.uiData = nil
    self.rewardType = 0
    self.rewardsList = {}
    self.rewardsByDay = {}
    _SevenDaySignInCtlInstance = nil
end

return SevenDaySignInCtl

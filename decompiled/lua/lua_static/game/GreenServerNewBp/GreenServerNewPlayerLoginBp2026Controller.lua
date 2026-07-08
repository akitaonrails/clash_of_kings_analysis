function concatArrays(...)
    local result = {}
    local args = {...}
    
    for _, array in ipairs(args) do
        for _, value in ipairs(array) do
            table.insert(result, value)
        end
    end
    
    return result
end

GreenServerNewPlayerLoginBp2026RewardStatus =
{
    REWARD_STATUS_NO = 0, --不可领取
    REWARD_STATUS_YES = 1, --可以领取
    REWARD_STATUS_FINISHED = 2 --已领取
}

local GreenServerNewPlayerLoginBp2026Controller = class("GreenServerNewPlayerLoginBp2026Controller")
local GreenServerNewPlayerLoginBp2026Instance = nil

local GreenServerNewPlayerLoginBp2026Instance = GreenServerNewPlayerLoginBp2026Instance or nil
function GreenServerNewPlayerLoginBp2026Controller.getInstance()
	if GreenServerNewPlayerLoginBp2026Instance == nil then
		GreenServerNewPlayerLoginBp2026Instance = GreenServerNewPlayerLoginBp2026Controller.new()
        guiCommonGlobal.controllerAutoPurge(GreenServerNewPlayerLoginBp2026Instance)
	end
	return GreenServerNewPlayerLoginBp2026Instance
end

function GreenServerNewPlayerLoginBp2026Controller:ctor()
	self.m_activityId = "57772"
    self.startTime = 0
    self.endTime = 0
end

-- 必须实现的函数，按钮显示
function GreenServerNewPlayerLoginBp2026Controller:checkOpen()
    --开关
    local isFunOn = CCCommonUtilsForLua:isFunOpenByKey("green_server_newplayer_login_bp_2026_fun")

    --大本等级满足
    local isLvOK = false
    local needLv = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para2")
    if not string.isNilOrEmpty(needLv) then
        local cityLv = FunBuildController:call("getMainCityLv")
        if tonumber(needLv) <= cityLv then
            isLvOK = true
        end 
    end

    --活动时间
    local isActTime = false
    if self.startTime > 0 and self.endTime > 0 then
        local nowTime = getTimeStamp()
        isActTime = nowTime >= self.startTime and nowTime < self.endTime
    end

    local isOpen = isFunOn and isLvOK and isActTime
    return isOpen
end

function GreenServerNewPlayerLoginBp2026Controller:updateActTime(tbl)
    if not tbl then
        return
    end
    self.startTime = tonumber(tbl.startTime or 0) / 1000
    self.endTime = tonumber(tbl.endTime or 0) / 1000
    self:updateRedPoint()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function GreenServerNewPlayerLoginBp2026Controller:getTipsCount()
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
    end
    if not self.m_activityData and not self.m_isReqActivityInfo then
        self:reqActivityInfor()
    end
    return self.m_boxCount.num
end

-- 必须实现的函数，创建对应页面
function GreenServerNewPlayerLoginBp2026Controller:createView(viewSize)
    local view = Drequire("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026View"):create(self.m_activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function GreenServerNewPlayerLoginBp2026Controller:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.m_activityId ..''
    end
end

-- 必须实现的函数:图片
function GreenServerNewPlayerLoginBp2026Controller:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServer2026Bp_face")
    local icon = "icon_GreenServer2026NewPlayerLoginBp.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function GreenServerNewPlayerLoginBp2026Controller:getRedDotNum()
    return 0
end

function GreenServerNewPlayerLoginBp2026Controller:reqActivityInfor()
    self.m_isReqActivityInfo = true
    utils.requestServer( 'greenServerNewPlayerLogin.data', 
        {{"activityId", CCString:create(self.m_activityId)}}, nil, function ( tbl )
        self.m_isReqActivityInfo = false
        self.m_activityData = tbl
        self:updateRedPoint()
        self:setReward(tbl)
        CCSafeNotificationCenter:postNotification("GreenServerNewPlayerLoginBp2026Controller_reqActivityInfor_callback")
    end )
end

function GreenServerNewPlayerLoginBp2026Controller:setReward(tbl)
    if self.m_reqReward then
        return
    end
    if not tbl or not tbl.rewards then
        return
    end
    self.m_reqReward = true
    local rewardArr = {}
    for index, value in ipairs(tbl.rewards) do
        local array = {value.reward, value.payReward}
        for index2, value2 in ipairs(array) do
            local rwd = GlobalData:call("getCachedRewardData", value2)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr, value2)
            end
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)   
    end
end

function GreenServerNewPlayerLoginBp2026Controller:reqGetReward()
    utils.requestServer( 'greenServerNewPlayerLogin.reward', 
        {{"activityId", CCString:create(self.m_activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        local array = concatArrays(tbl.rewardArray0, tbl.rewardArray1)
        createTableFlyReward(array)
        self:updateRedPoint()
        CCSafeNotificationCenter:postNotification("GreenServerNewPlayerLoginBp2026Controller_reqGetReward_callback")
    end )
end

function GreenServerNewPlayerLoginBp2026Controller:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GreenServerNewPlayerLoginBp2026Controller"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function GreenServerNewPlayerLoginBp2026Controller:checkRedPoint()
    -- 首次进入活动红点：按玩家和活动开始时间存本地标记，同一期活动只提示一次。
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function GreenServerNewPlayerLoginBp2026Controller:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:updateRedPoint()
end

function GreenServerNewPlayerLoginBp2026Controller:getFirstRedKey()
    -- startTime 参与 key，确保新一期活动重新显示首次红点。
    local act = ActivityController:call("getActObj", tostring(self.m_activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "GREEN_SERVER_NEW_PLAYER_LOGIN_BP_2026_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function GreenServerNewPlayerLoginBp2026Controller:updataUnclaimed()
    -- 可领取奖励红点：免费奖励或付费奖励任意一个可领都计入数量。
    local count = 0
    if not self.m_activityData then
        return count
    end
    local array = self.m_activityData.rewards
    if not array then
        return count
    end
    for index, value in ipairs(array) do
        if atoi(value.state) == GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_YES or atoi(value.payState) == GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_YES then
            count = count + 1
        end
    end
    return count
end

function GreenServerNewPlayerLoginBp2026Controller:updateRedPoint()
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
    end
    self.m_boxCount.num = 0
    -- 总红点 = 首次进入红点 + 当前可领取奖励数量。
    -- if self:checkRedPoint() then
    --     self.m_boxCount.num = self.m_boxCount.num + 1
    -- end
    self.m_boxCount.num = self.m_boxCount.num + self:updataUnclaimed()
    self:pushUpdateTipCountMsg(true)
end

function GreenServerNewPlayerLoginBp2026Controller:purge()
    GreenServerNewPlayerLoginBp2026Instance = nil
end

return GreenServerNewPlayerLoginBp2026Controller

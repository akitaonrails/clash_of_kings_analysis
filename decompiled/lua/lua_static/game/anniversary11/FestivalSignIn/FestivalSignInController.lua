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

FestivalSignInRewardStatus =
{
    REWARD_STATUS_NO = 0, --不可领取
    REWARD_STATUS_YES = 1, --可以领取
    REWARD_STATUS_FINISHED = 2 --已领取
}

local FestivalSignInController = class("FestivalSignInController")
local FestivalSignInInstance = nil

local FestivalSignInInstance = FestivalSignInInstance or nil
function FestivalSignInController.getInstance()
	if FestivalSignInInstance == nil then
		FestivalSignInInstance = FestivalSignInController.new()
	end
	return FestivalSignInInstance
end

function FestivalSignInController:ctor()
	self.activityId = "57731"
end

-- 必须实现的函数，按钮显示
function FestivalSignInController:checkOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("festival_signin_a") and ActivityController.getInstance():isActivityOpenWithTime(self.activityId) then
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalSignInController:getTipsCount()
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
        self:reqActivityInfor()
    end
    return self.m_boxCount.num
end

-- 必须实现的函数，创建对应页面
function FestivalSignInController:createView(viewSize)
    local view = Drequire("game.anniversary11.FestivalSignIn.FestivalSignInView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function FestivalSignInController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function FestivalSignInController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11FestivalSignIn_face")
    local icon = "FestivalSignIn_icon.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function FestivalSignInController:getRedDotNum()
    return 0
end

function FestivalSignInController:reqActivityInfor()
    utils.requestServer( 'festival_main.data', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        self:updateRedPoint()
        self:setReward(tbl)
        CCSafeNotificationCenter:postNotification("FestivalSignInController_reqActivityInfor_callback")
    end )
end

function FestivalSignInController:setReward(tbl)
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

function FestivalSignInController:reqGetReward()
    utils.requestServer( 'festival_main.reward', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        local array = concatArrays(tbl.rewardArray0, tbl.rewardArray1)
        createTableFlyReward(array)
        self:updateRedPoint()
        CCSafeNotificationCenter:postNotification("FestivalSignInController_reqGetReward_callback")
    end )
end

function FestivalSignInController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

function FestivalSignInController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function FestivalSignInController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:updateRedPoint()
end

function FestivalSignInController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI11_FESTIVAL_SIGN_IN_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function FestivalSignInController:updataUnclaimed()
    local count = 0
    if not self.m_activityData then
        return count
    end
    local array = self.m_activityData.rewards
    if not array then
        return count
    end
    for index, value in ipairs(array) do
        if atoi(value.state) == FestivalSignInRewardStatus.REWARD_STATUS_YES or atoi(value.payState) == FestivalSignInRewardStatus.REWARD_STATUS_YES then
            count = count + 1
        end
    end
    return count
end

function FestivalSignInController:updateRedPoint()
    self.m_boxCount.num = 0
    if self:checkRedPoint() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end
    self.m_boxCount.num = self.m_boxCount.num + self:updataUnclaimed()
    self:pushUpdateTipCountMsg(true)
end

return FestivalSignInController
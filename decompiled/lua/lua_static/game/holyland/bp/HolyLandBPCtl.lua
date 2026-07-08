ActivityType =
{
    BLESS_TYPE_1 = "57747",  --先祖试炼
    BLESS_TYPE_2 = "57724"   --贤者试炼
}

ActivityBlessingRewardStatus =
{
    REWARD_STATUS_YES = 0, --可以领取
    REWARD_STATUS_NO = 1, --不可领取
    REWARD_STATUS_FINISHED = 2 --已领取
}

ActivityBlessingPointsIconStatus =
{
    CLOSE = 0, --关闭
    OPEN = 1,  --打开
    LIGHT = 2  --发光
}

local HolyLandBPCtl = class("HolyLandBPCtl")

local _HolyLandBPCtlInstance = nil

function HolyLandBPCtl.getInstance()
    if not _HolyLandBPCtlInstance then
        _HolyLandBPCtlInstance = HolyLandBPCtl.new()
    end
    return _HolyLandBPCtlInstance
end

function HolyLandBPCtl:ctor()
    self.isActOutTime1 = false --先祖活动是否过期
    self.isActOutTime2 = false --贤者活动是否过期
    self.inAncestorActi = false --先祖活动是否开启状态
    self.inSageActi = false --贤者活动是否开启状态
    self.inSageEndTime = 0 --贤者活动倒计时
    self.inAncestorEndTime = 0 --先祖活动倒计时
end

--获取资源名的索引
function HolyLandBPCtl:getAniIdxByActId(actId)
	local idx = 1
	if actId == ActivityBlessingType.BLESS_TYPE_1 then
		idx = 2
	end
	return idx
end

function HolyLandBPCtl:parseActivityData(dict)
    self.inAncestorActi = false
    self.inSageActi = false
    self.inSageEndTime = 0
    self.inAncestorEndTime = 0
    if dict ~= nil and not tolua.isnull(dict) then
        self.inAncestorActi = dict:valueForKey('inAncestorActi'):boolValue() or false
        self.inSageActi = dict:valueForKey('inSageActi'):boolValue() or false
        self.inSageEndTime = dict:valueForKey('inSageEndTime'):doubleValue()
        self.inAncestorEndTime = dict:valueForKey('inAncestorEndTime'):doubleValue()
    end
end

return HolyLandBPCtl

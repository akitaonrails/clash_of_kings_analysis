--[[
    StrongestLordController
    新版最强领主Controller
]]

local _instance = nil
local StrongestLordController = class("StrongestLordController")
StrongestLordController.__index = StrongestLordController


function StrongestLordController.getInstance()
    if not _instance then
        -- 资源加载提前一点
        CCLoadSprite:call("doResourceByCommonIndex", 6, true)
        _instance = StrongestLordController.new()
    end

    return _instance
end

function StrongestLordController:purge()
	if _instance then
		_instance = nil 
	end
end


function StrongestLordController:ctor()
    self:clearData()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function StrongestLordController:checkOpen()
    if self:isOpen() then
        if not self.m_init then
            self.m_init = true
            self:sendGetActivityDetailCommand()
        end
        return true
    end
    return false
end

function StrongestLordController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("the_strongest_lord") and not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57000")
        if obj then
            return true
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function StrongestLordController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function StrongestLordController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordView"):create(viewSize)
    return view
end

-- 必须实现的函数
function StrongestLordController:getObjName()
    return getLang("105842") -- 105842=限时比赛
end

-- 必须实现的函数
function StrongestLordController:getObjIcon()
    local pic = "strongest_lord_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

function StrongestLordController:sendGetActivityDetailCommand()
    Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordDetailCommand").create():send()
end


function StrongestLordController:onGetActivityDetail(params)
    self:clearData()
    if params then
        local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
        local curPhase = eventInfo:getProperty("curPhase")
        local maxPhase = eventInfo:getProperty("maxPhase")
        if curPhase > maxPhase then
            curPhase = maxPhase
        end

        eventInfo:setProperty("currentName", getLang(params["name"]))
        self.m_phraseName = string.join("", _lang_2("105835", tostring(curPhase), tostring(maxPhase)), " ", getLang(params["name"]))
        self.m_score = atoi(params["score"])
        self.m_rank = atoi(params["rank"])
        self.m_totalRank = atoi(params["totalRank"])
        self.m_scoreReward = params["reward"] or {} -- 今日目标-奖励数据
        self.m_eventIds = splitString(params["event"], "|") -- 获取积分的方式
    end

    CCSafeNotificationCenter:postNotification("StrongestLordView:getServerData")
end

function StrongestLordController:clearData()
    self.m_phraseName = ""
    self.m_score = 0
    self.m_rank = 0
    self.m_totalRank = 0
    self.m_scoreReward = {} -- 今日目标-奖励数据
    self.m_eventIds = {} -- 获取积分的方式
end

function StrongestLordController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("StrongestLord"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

return StrongestLordController


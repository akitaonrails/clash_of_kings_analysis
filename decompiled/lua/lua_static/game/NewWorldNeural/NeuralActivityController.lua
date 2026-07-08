
local NeuralActivityController = class("NeuralActivityController")
local _ActivityController = nil



function NeuralActivityController.getInstance()
    if not _ActivityController then
        _ActivityController = NeuralActivityController.new()
        _ActivityController:init()
    end

    return _ActivityController
end



function NeuralActivityController:ctor()
 
    --监听消息 
end
function NeuralActivityController:init()
    self.m_activityId = "57768"
end


function NeuralActivityController:getActivityId()
    return self.m_activityId
end

function NeuralActivityController:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('NeuralActivity_Open')
end

function NeuralActivityController:getViewKey()
    return 'NeuralActivityController'
end
function NeuralActivityController:getActId()
    return self.m_activityId
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function NeuralActivityController:checkOpen()
    local tmp = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "openlevel")
    
    if tmp  and tmp ~= "" then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv < tonumber(tmp) then
            return false 
        end
    end

    if not isCrossServerNow() and self:isActFunOpen() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then 
        self:initActivityPanel()
        return true
    end
    return false
end



--<ItemSpec id="57768" type="6" start="2026-04-23-00-00" end="2099-12-31-00-00" reward="45055250|45055251|45055250|45055251" levelName="53169802|53169802|53169802|53169802" levelPic="building_neutral_1|building_neutral_2|building_neutral_3|building_neutral_4"/>--
function NeuralActivityController:initActivityPanel()
    if self.m_activity_panel then
        return self.m_activity_panel
    end
    self.m_activity_panel = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.m_activityId)
  
end

function NeuralActivityController:getActivityLevelList()
    if self.m_activityLevelList ~= nil then
        return self.m_activityLevelList
    end
    self:initActivityPanel()
    local p = self.m_activity_panel
    local function trim(s)
        if s == nil then
            return ""
        end
        return (string.match(tostring(s), "^%s*(.-)%s*$") or "")
    end
    local function splitBar(s)
        s = s or ""
        if trim(s) == "" then
            return {}
        end
        return string.split(s, "|")
    end
    if not p then
        self.m_activityLevelList = {}
        return self.m_activityLevelList
    end
    local rs = splitBar(p.reward)
    local ns = splitBar(p.levelName)
    local ps = splitBar(p.levelPic)
    local count = math.max(#rs, #ns, #ps)
    local list = {}
    for i = 1, count do
        list[i] = {
            reward = trim(rs[i]),
            levelName = trim(ns[i]),
            levelPic = trim(ps[i]),
        }
    end
    self.m_activityLevelList = list
    return list
end


function NeuralActivityController:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end



-- 福利整合列表红点：首次打开活动页前进 welfare 列表显示纯红点（无数字），进入活动页后清除
function NeuralActivityController:_firstEnterTipKey()
    local uid = PlayerInfoController:getUid()
    return string.format("NeuralActivity_welfare_first_enter_%s", tostring(uid or ""))
end

function NeuralActivityController:hasShownWelfareFirstEnterTip()
    return cc.UserDefault:getInstance():getBoolForKey(self:_firstEnterTipKey(), false)
end

function NeuralActivityController:markWelfareFirstEnterSeen()
    cc.UserDefault:getInstance():setBoolForKey(self:_firstEnterTipKey(), true)
    cc.UserDefault:getInstance():flush()
end

function NeuralActivityController:isIntegrateTipsDotOnly()
    return true
end

function NeuralActivityController:notifyIntegrateTipRefresh()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("NeuralActivityController"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function NeuralActivityController:getTipsCount()
    if not self:checkOpen() then
        return 0
    end
    if self:hasShownWelfareFirstEnterTip() then
        return 0
    end
    return 1
end

function NeuralActivityController:getObjIcon()

	CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
	local pic  =  "icon_neural.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

-- 必须实现的函数
function NeuralActivityController:getObjName()
         
    return getLang("53169830")
    --return "道具熔炼"
end



function NeuralActivityController:createView(viewSize)
    LogController:sendUserBehaviorEvent("neutralOp", 2,"entry_daily_rewards")
    local view = Drequire("game.NewWorldNeural.NewWorldNeuralActivity"):create(viewSize)
    return view
end



--------------------------cmd--------------------------------


function NeuralActivityController:requestData() 
    local params = {}
    utils.requestServer("neutralOp.preview", params, nil, function ( tbl )
         
      
         gNotifierCenter:trigger("updateActivityData",tbl) 
        
	end )
end



return NeuralActivityController

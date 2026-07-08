--2023 双旦主题页
local THEME_ID = "40970107"
local ThemePage2023Ctl = class("ThemePage2023Ctl")
local _ThemePage2023Instance = nil

function ThemePage2023Ctl.getInstance()
    if not _ThemePage2023Instance then
        _ThemePage2023Instance = ThemePage2023Ctl.new()
    end
    return _ThemePage2023Instance
end
function ThemePage2023Ctl:ctor()
   self.isSign = false
end
function ThemePage2023Ctl:dailyCheckInData(mianid)

    local _mainId = mianid
    utils.requestServer( 'theme_activity.dailySign', 
    {{"id",CCString:create(_mainId)}}, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self.isSign = true
        gNotifierCenter:trigger("msg_ThemePage2023_refresh")
        LogController:postEventLog("BI_THEMEPAGE2023_SIGN")
end ,nil)
end 

function ThemePage2023Ctl:dailyCheckIn(mianid)
    local _mainId = mianid
    utils.requestServer( 'theme_activity.signData', 
        {{"id",CCString:create(_mainId)}}, nil, function ( tbl )
            if tbl.hasSign then
                self.isSign =  tbl.hasSign == "1"
            end
            gNotifierCenter:trigger("msg_ThemePage2023_refresh")
    end ,nil)
end
--获得数据状态
function ThemePage2023Ctl:getConfigState(config)
    --0 未开始 1 进行中 2 已结束
	local now = getTimeStamp()
	local startTime = self:getTime(config.start)
	local endTime = config["end"] and self:getTime(config["end"])
  
	if now < startTime then
        --没开始
        return 0,startTime
    elseif now < endTime or endTime == nil then
        --1 进行中
        return 1,endTime
    else
        --2 已结束
        return 2
    end
end
function ThemePage2023Ctl:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end

function ThemePage2023Ctl:getMainId()
    return  THEME_ID
end
function ThemePage2023Ctl:getSubConfigByMain()
    if not self.subConfigs then
        self.subConfigs = {}
    end
    if  self.subConfigs[THEME_ID] then
        return self.subConfigs[THEME_ID]
    end
    --子活动表
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_sub")
    for k,v in pairs(_xmlData or {}) do
        if THEME_ID == v.main then
            if not self.subConfigs[v.main] then
                self.subConfigs[v.main] = {}
            end
            self.subConfigs[v.main][tonumber(v.position)] = v
        end
    end
    return self.subConfigs[THEME_ID]
end

function ThemePage2023Ctl:getMainConfig()
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_main")
    return _xmlData[THEME_ID] or {}
end
----主UI ICON----
function ThemePage2023Ctl:checkIcon()
    if self:isOpen() then
       self:dailyCheckIn(THEME_ID)
       self:tryCreateIcon()
    end
end

function ThemePage2023Ctl:isOpen( ... )
    if isCrossServerNow() then return end
    --if DynamicResourceController2:call("checkDynamicResource", "ThemePage2023_face") == false then return end
    local mainConfig = self:getMainConfig()
    if table.isNilOrEmpty(mainConfig) then
        return
    end
    if self:getConfigState(mainConfig) ~=1 then return end
    return true
end

function ThemePage2023Ctl:getIconConfig()
   return { iconName = "game.activity.ThemePage2023.ThemePage2023Icon", iconType = 6, order = 2 }
end
function ThemePage2023Ctl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function ThemePage2023Ctl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function ThemePage2023Ctl:showPopView()
    if not self:isOpen() then
        LuaController:flyHint("", "", getLang("52512583")) 
        return
    end
    local view = Drequire("game.activity.ThemePage2023.ThemePage2023View"):create()
    PopupViewController:addPopupInView(view)
    LogController:postEventLog("BI_THEMEPAGE2023_OPEN")
end




function ThemePage2023Ctl:purge()
    _ThemePage2023Instance = nil
end

return ThemePage2023Ctl

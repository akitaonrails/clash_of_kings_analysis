-- 周年庆掉落活动Ctl
local AnniDropTaskController = class("AnniDropTaskController")
local _instance = nil
function AnniDropTaskController.getInstance()
	if _instance == nil then
		_instance = AnniDropTaskController.new()
	end
	return _instance
end

function AnniDropTaskController:ctor()
	self.activityId = "57742"
    self.m_data = {}
    self.m_taskList = {}
    self.m_endTime = 0
end

-- 必须实现的函数，按钮显示
function AnniDropTaskController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_drop_item_b") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function AnniDropTaskController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function AnniDropTaskController:createView(viewSize)
    local view = Drequire("game.anniversary11.DropTask.AnniDropTaskView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function AnniDropTaskController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function AnniDropTaskController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NADrop_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    
    local icon = "anni11NA_icon_57742.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function AnniDropTaskController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
    end
    local count = self:checkRedPoint() and 1 or 0
    return count
end

function AnniDropTaskController:getActDesc()
    local str = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc"))
    return str
end

function AnniDropTaskController:reqData(upRptMain)
    self:lazyInitXmlData()

    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('festival_main.data', params, nil, function ( tbl )
        self:parseData(tbl,upRptMain)
        CCSafeNotificationCenter:postNotification("MSG_ANNIDROPTASK_DATA")
    end)
end
----------------------------cfg start------------------------------------
function AnniDropTaskController:lazyInitXmlData()
	if not self.initXml then
		self:getTaskConfig()
		self.initXml = true
	end
end

function AnniDropTaskController:getTaskConfig()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_new_bp_task")
     if table.isNilOrEmpty(self.taskConfig)  then
        self.taskConfig = {}
        for k,v in pairs(xmlData) do
            if v.activityId == self.activityId then
                table.insert(self.taskConfig, v)
                self.taskConfig[v.task_type] = v
            end
        end
       
    end
    return self.taskConfig or {}
end
----------------------------cfg end------------------------------------

function AnniDropTaskController:parseData(tbl)
    self.m_data = tbl
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.items then
        self.m_data.itemId = tbl.items[1] and tbl.items[1].itemId or ""
    end
    if tbl.tasks then
        self.m_taskList = {}
        for key, value in pairs(tbl.tasks) do
            local one = clone(value or {})
            one.cfg = self.taskConfig[value.taskType]
            table.insert(self.m_taskList, one)
        end
        table.sort(self.m_taskList, function(a,b)
            if a.cfg and b.cfg then
                return tonumber(a.cfg.id) < tonumber(b.cfg.id)
            end
        end)
    end
    
    self:pushUpdateTipCountMsg(true)
end

function AnniDropTaskController:updateTaskList(tbl)
    for key, value in pairs(self.m_taskList or {}) do
        if value.taskId == tbl.taskId then
            value.curNum = tbl.curNum
            self.m_taskList[key] = value
            break
        end
    end
    CCSafeNotificationCenter:postNotification("MSG_ANNIDROPTASK_DATA")
end

function AnniDropTaskController:getInfo(tbl)
    return self.m_data
end

function AnniDropTaskController:getShowData()
    return self.m_taskList
end

function AnniDropTaskController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI_DROP_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function AnniDropTaskController:saveRedPoint()
    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function AnniDropTaskController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function AnniDropTaskController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

return AnniDropTaskController
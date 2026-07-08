-- 巨龙S13提示板
local DragonBattleTipsController = class("DragonBattleTipsController")
local _instance = _instance or nil

function DragonBattleTipsController.getInstance()
    if not _instance then
        _instance = DragonBattleTipsController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function DragonBattleTipsController:ctor()
    self.m_tipsData = {}
    self.m_tipsCfg = nil
    self:lazyInitXmlData()
end

function DragonBattleTipsController:lazyInitXmlData()
	if not self.initXml then
		self:getTipsCfg()
		self.initXml = true
	end
end

function DragonBattleTipsController:getTipsCfg()
    if not self.m_tipsCfg then
        self.m_tipsCfg = {}
       local xmlData = luaXmlController:getGroupByKey("luaxml_dragon_stageTips")
        for k,v in pairs(xmlData or {}) do
            self.m_tipsCfg[v.Stage] = v
        end
    end
    return self.m_tipsCfg
end

function DragonBattleTipsController:getTipsCfgByKey(stageKey)
    local cfg = self:getTipsCfg()
    local oneCfg = cfg and cfg[stageKey] or nil
    return oneCfg
end

-- 弹窗内容显示时间
function DragonBattleTipsController:getTipShowTime()
    local time = CCCommonUtilsForLua:getPropByIdGroup("data_config","dragon_stageTips","k1")
    return atoi(time) or 10
end

-- 屏幕内可显示弹窗数量
function DragonBattleTipsController:getTipMaxShowCount()
    local count = CCCommonUtilsForLua:getPropByIdGroup("data_config","dragon_stageTips","k2")
    return atoi(count) or 2
end

-- 增加提示
function DragonBattleTipsController:addOneTip(data)
    table.insert(self.m_tipsData, data)
    CCSafeNotificationCenter:call("postNotification", "msg_updateDBTips")
end

-- 移除提示
function DragonBattleTipsController:eraseOneTip(data)
    for k,v in pairs(self.m_tipsData) do
        if v.addTime == data.addTime and v.idx == data.idx then
           v.addTime = -1
        end
    end
    CCSafeNotificationCenter:call("postNotification", "msg_updateDBTips")
end

-- 获取展示数据
function DragonBattleTipsController:getTipsData(isSort,isUpd)
    if isUpd then
        local time = self:getTipShowTime()
        for k,v in pairs(self.m_tipsData) do
            if (v.addTime+time) < getWorldTime() then
                table.remove(self.m_tipsData,k)
            end
        end
    end
    if isSort then
        local function sortByOrder( a,b ) -- time index
            local timeA = a.addTime and atoi(a.addTime) or 0
            local timeB = b.addTime and atoi(b.addTime) or 0
            local indexA = tonumber(a.orderIndex) or 0
            local indexB = tonumber(b.orderIndex) or 0
            if timeA == timeB then
                return indexA < indexB
            end
            return timeA < timeB
        end 
        table.sort(self.m_tipsData, sortByOrder)
    end
    return self.m_tipsData or {}
end

function DragonBattleTipsController:purge()
    self.m_tipsData = {}
end

return DragonBattleTipsController
local TimeGainExplainController = class("TimeGainExplainController")
local _instance = nil
function TimeGainExplainController.getInstance()
	if _instance == nil then
		_instance = TimeGainExplainController.new()
	end
	return _instance
end

function TimeGainExplainController:ctor()
    self.m_gainCfg = nil
    self:lazyInitXmlData()
end

function TimeGainExplainController:lazyInitXmlData()
	if not self.initXml then
		self:getGainCfg()
		self.initXml = true
	end
end

function TimeGainExplainController:getGainCfg()
    if table.isNilOrEmpty(self.m_gainCfg) then
        self.m_gainCfg = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("acceleration_type")
        local goData = CCCommonUtilsForLua:getGroupByKey("jump_condition")
        for k,v in pairs(xmlData or {}) do
            local temp = {}
            if v.show == "1" and not string.isNilOrEmpty(v.queue_id) then
                local queueIds = v.queue_id
                local vec = string.split(queueIds, "|" )
                for index, v1 in ipairs(vec) do
                    if goData[v1] then
                        table.insert(temp, goData[v1])
                    end
                end
            end
            self.m_gainCfg[v.type] = temp
        end
    end
    return self.m_gainCfg
end

function TimeGainExplainController:isOpen()
    local open = CCCommonUtilsForLua:isFunOpenByKey("show_gain_original_time")
	return open
end

function TimeGainExplainController:showView(groupNum, armyId)
	local view = Drequire("game.gainExplain.TimeGainExplainView"):create({group=groupNum, armyId=armyId})
    PopupViewController:addPopupView(view)
end

function TimeGainExplainController:checkShowGainExplain(groupNum)
    local open = CCCommonUtilsForLua:isFunOpenByKey("show_gain_original_time")
    if open then
        local arr = self:getShowGainExplainList(groupNum)
        open  = open and not table.isNilOrEmpty(arr)
    end
	return open
end

function TimeGainExplainController:getShowGainExplainList(groupNum)
    local cfg = self:getGainCfg()
    local arr = cfg[groupNum] or {}
    local temp = {}
    for index, value in ipairs(arr) do
        local add = true
        if value.show_serverday then
            add = add and self:checkEnterMinDays(atoi(value.show_serverday))
        end
        if add and value.castle_level then
            local mainCityLv = FunBuildController:call("getMainCityLv")
            if mainCityLv < atoi(value.castle_level) then
                add = false
            end
        end
        if add then
            table.insert(temp, value)
        end
    end
    
    return temp
end

function TimeGainExplainController:checkEnterMinDays(minDays)
    local now = GlobalData:call("getTimeStamp")
    local gap = now - GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    gap = gap / 86400 
    if gap >= minDays then
        return true,minDays
    end

    return false,minDays
end

function TimeGainExplainController:fireEvent(newKey, dict)
    local tbl = dictToLuaTable(dict)
	if newKey == "openTimeGainExplainView" then
        self:showView(tbl.group)
    elseif newKey == "checkShowGainExplain" then
        local result = self:checkShowGainExplain(tbl.group)
        dict:setObject(CCBool:create(result), "result")
	end
end

return TimeGainExplainController
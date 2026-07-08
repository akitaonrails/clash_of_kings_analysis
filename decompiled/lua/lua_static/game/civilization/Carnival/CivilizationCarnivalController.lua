-- 文明嘉年华控制类，包含服务器协议与数据逻辑
local CivilizationCarnivalController = class("CivilizationCarnivalController")
local _CivilizationCarnivalController_ = _CivilizationCarnivalController_ or nil

---------------------- 面板信息 --------------------------------
local CivilizationCelebrationInfoCommand = class("CivilizationCelebrationInfoCommand", LuaCommandBase)
function CivilizationCelebrationInfoCommand:create()
    local ret = CivilizationCelebrationInfoCommand.new()
    ret:initWithName("carnival.info")
    return ret
end

function CivilizationCelebrationInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("CivilizationCelebrationInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        
        return tbl
    end

    CivilizationCarnivalController.getInstance():setStatus(params)

    CCSafeNotificationCenter:postNotification("MsgCivilizationCelebrationInfo", params)

    return true
end
----------------------------------------------------------------

-----------------------------------------------------------------
function CivilizationCarnivalController.getInstance()
    if not _CivilizationCarnivalController_ then
        _CivilizationCarnivalController_ = CivilizationCarnivalController.new()
    end
    return _CivilizationCarnivalController_
end

function CivilizationCarnivalController:ctor()
    self.ccActStatusEnum = {
        wait = 0,
        open = 1,
        close = 2
    }
    self.ccActStatus = self.ccActStatusEnum.close
    self.periodOpenTag = {0,0,0}
    self.m_buff_arr = {}
    self.m_activiies = ""
    self.m_openStart = 0
    self.m_openEnd = 0
    self.activeStart = 0
    self.activeEnd = 0
end

function CivilizationCarnivalController:purge()
    
end

-- 请求庆典信息命令
function CivilizationCarnivalController:requestCelebrationInfoData()
    local reqCmd = CivilizationCelebrationInfoCommand:create()
    reqCmd:send()
end

-- 获取配置的buff信息
function CivilizationCarnivalController:getBuffInfo()
    local originBuff = {}
    local buyBuffData = {
		{act=0, pId="", title="623049", buff={}},
		{act=0, pId="", title="623050", buff={}},
		{act=0, pId="", title="623051", buff={}}
	}

    local k8 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "carnival", "k8") 
    if k8 ~= "" then
        originBuff = string.split(k8, "|")
    end

    local k5 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "carnival", "k5") 
    if k5 ~= "" then
        buyBuffData[1].buff = string.split(k5, "|")
    end

    local k6 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "carnival", "k6") 
    if k6 ~= "" then
        buyBuffData[2].buff = string.split(k6, "|")
    end

    local k7 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "carnival", "k7") 
    if k7 ~= "" then
        buyBuffData[3].buff = string.split(k7, "|")
    end

    local k4 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "carnival", "k4")
    if k4~= "" then
        local pIdArr = string.split(k4, ";")
        for i=1, #buyBuffData do
            buyBuffData[i].pId = pIdArr[i]
        end
    end

    return originBuff,buyBuffData
end

function CivilizationCarnivalController:setStatus(params)
    local tbl = dictToLuaTable(params)
    local now = WorldController:call("getInstance"):call("getTime")
    if now >= (tonumber(tbl.closeStart) or 0) and now < (tonumber(tbl.closeEnd) or 0) then
        self.ccActStatus = self.ccActStatusEnum.close
    elseif now >= (tonumber(tbl.openStart) or 0) and now < (tonumber(tbl.openEnd) or 0) then
        self.ccActStatus = self.ccActStatusEnum.open
    elseif now >= (tonumber(tbl.waitStart) or 0) and now < (tonumber(tbl.waitEnd) or 0) then
        self.ccActStatus = self.ccActStatusEnum.wait
    else 
        self.ccActStatus = self.ccActStatusEnum.close
    end

    -- 同步各个时期的作用号
    for k=1, #self.periodOpenTag do
        if k-1 == self.ccActStatus then
            if self.periodOpenTag[k] == 0 then
                DataController.LuaEffectController:pullEffectSystems()
                self.periodOpenTag[k] = 1
            end
        else
            self.periodOpenTag[k] = 0
        end
    end
    self.m_buff_arr = self:getActBuffData(tbl)
    self.m_activiies = tbl.activiies
    self.m_openStart = tonumber(tbl.openStart)
    self.m_openEnd = tonumber(tbl.openEnd)
    self.activeStart = tonumber(tbl.activeStart)
    self.activeEnd = tonumber(tbl.activeEnd)
end

function CivilizationCarnivalController:getActBuffData(tbl)
    local buff_arr = {}
    if not table.isNilOrEmpty(tbl.effectArr) then
        for i=1, #tbl.effectArr do
            local preData = tbl.effectArr[i]
            if #buff_arr > 0 then
                local isOld = false 
                for k=1, #buff_arr do 
                    if preData.id == buff_arr[k].id then
                        isOld = true
                        buff_arr[k].val = tostring(tonumber(buff_arr[k].val) + tonumber(preData.val))
                    end
                end
                if isOld == false then
                    local data = {id=preData.id, val=tostring(preData.val)}
                    table.insert(buff_arr, #buff_arr+1, data)
                end
            else
                local data = {id=preData.id, val=tostring(preData.val)}
                table.insert(buff_arr, #buff_arr+1, data)
            end
        end
    end
    return buff_arr
end

function CivilizationCarnivalController:isBuffActive()
    local isActive = false
    local now = WorldController:call("getInstance"):call("getTime") 
    if self.ccActStatus == self.ccActStatusEnum.open 
    and now >= self.activeStart and now <= self.activeEnd then
        isActive = true
    end
    return isActive
end

function CivilizationCarnivalController:isItemBuyInWait(tbl)
    local isBuyInWait = false
    if tbl.buyInfoAry and #tbl.buyInfoAry > 0 then
        table.sort(tbl.buyInfoAry, function (a, b)
            return tonumber(a.id) < tonumber(b.id)
        end)
        local firstData = tbl.buyInfoAry[1]
        if tonumber(firstData.time) >= (tonumber(tbl.waitStart or 0)/1000) and tonumber(firstData.time) < tonumber(tbl.openEnd)/1000 then
            isBuyInWait = true
        end
    end
    return isBuyInWait
end

return CivilizationCarnivalController

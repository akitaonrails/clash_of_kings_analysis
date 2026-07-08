local TacticalDepController = class("TacticalDepController")
local _TacticalDepController = _TacticalDepController or nil
local SPE_BUILD_FLAG = 9990001

local State_Info = {
    Unlock = -1, --未解锁
    Normal = 0, --待机
    Guard = 1,  --守城中
    March = 2,  --出征中
}

--------------------------Command BEGIN---------------------------

--请求玩家阵法信息数据
local TacitalDepGetInfoCmd = class("TacitalDepGetInfoCmd", LuaCommandBase)
function TacitalDepGetInfoCmd.create()
    local ret = TacitalDepGetInfoCmd.new()
    ret:initWithName("aormation.info")
    return ret
end
function TacitalDepGetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
	end
	TacticalDepController.getInstance():getServerResponse(tbl)
    return true
end

--解锁阵法
local TacitalDepUnLockCMD = class("TacitalDepUnLockCMD",LuaCommandBase)
function TacitalDepUnLockCMD.create(id)
    local ret = TacitalDepUnLockCMD.new()
    ret:initWithName("aormation.unlock")
    ret:putParam("aormationId",CCString:create(tostring(id)))
    return ret
end
function TacitalDepUnLockCMD:handleReceive(dict)
    -- dump("hxq TacitalDepUnLockCMD:handleReceive")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
	TacticalDepController.getInstance():getUnLockAormation(tbl)
    return true
end

--获取升级阵法球信息
local TacitalDepLearnInfoCMD = class("TacitalDepLearnInfoCMD",LuaCommandBase)
function TacitalDepLearnInfoCMD.create(id,type,level)
    local ret = TacitalDepLearnInfoCMD.new()
    ret:initWithName("aormation.upLevelCondition")
    ret:putParam("aormationId",CCString:create(tostring(id)))
    ret:putParam("armyType",CCInteger:create(tonumber(type)))
    ret:putParam("level",CCInteger:create(tonumber(level)))
    return ret
end
function TacitalDepLearnInfoCMD:handleReceive(dict)
    -- dump("hxq TacitalDepLearnInfoCMD:handleReceive")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
	TacticalDepController.getInstance():getLearnItemCondition(tbl)
    return true
end

--普通升级阵法,走时间队列升级完成
local TacitalDepLearnCmd = class("TacitalDepLearnCmd", LuaCommandBase)
function TacitalDepLearnCmd.create(id,type)
    local ret = TacitalDepLearnCmd.new()
    ret:initWithName("aormation.upLevel")
    ret:putParam("aormationId",CCString:create(tostring(id)))
    ret:putParam("armyType",CCInteger:create(tonumber(type)))
    return ret
end
function TacitalDepLearnCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
	end
	TacticalDepController.getInstance():getLearnItemRes(tbl,params)
    return true
end

--快速升级
local TacticalDepGoldUpCMD = class("TacticalDepGoldUpCMD", LuaCommandBase)
function TacticalDepGoldUpCMD.create(id,armyType,multyType,goodsStr)
    local ret = TacticalDepGoldUpCMD.new()
    ret:initWithName("aormation.upLevelDirectly")
    ret:putParam("aormationId",CCString:create(tostring(id)))
    ret:putParam("armyType",CCInteger:create(tonumber(armyType)))
    if multyType == 1 then
        ret:putParam("multySpeedType",CCInteger:create(multyType))
        ret:putParam("costItems",CCString:create(goodsStr))
    end
    return ret
end
function TacticalDepGoldUpCMD:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
	end
	TacticalDepController.getInstance():getLearnItemRes(tbl,params)
    return true
end


--设置守护阵法
local TacitalDepSetProtectCMD = class("TacitalDepSetProtectCMD", LuaCommandBase)
function TacitalDepSetProtectCMD.create(id)
    local ret = TacitalDepSetProtectCMD.new()
    ret:initWithName("aormation.setGuard")
    ret:putParam("aormationId",CCString:create(tostring(id)))
    return ret
end
function TacitalDepSetProtectCMD:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
	end
	TacticalDepController.getInstance():getSetProtectTacRes(tbl)
    return true
end

--取消守城
local TacitalDepCancelCMD = class("TacitalDepCancelCMD", LuaCommandBase)
function TacitalDepCancelCMD.create(id)
    local ret = TacitalDepCancelCMD.new()
    ret:initWithName("aormation.cancelGuard")
    ret:putParam("aormationId",CCString:create(tostring(id)))
    return ret
end
function TacitalDepCancelCMD:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
	end
	TacticalDepController.getInstance():getSetProtectTacRes(tbl)
    return true
end

----------------------------Command END----------------------------

function TacticalDepController:ctor ()
    self:initInfo()
end

function TacticalDepController.getInstance ()
	if not _TacticalDepController then
		_TacticalDepController = TacticalDepController.new()
	end
	return _TacticalDepController
end

--获取服务器的推送
--type 1:研习结果 2:出征状态标记 3:出征回来
function TacticalDepController:getPushData(type,data)
    if nil == type or nil == data.aormationId then
        return
    end
    -- dump(type,"hxq TacticalDepController:getPushData type is")
    -- dump(data,"hxq TacticalDepController:getPushData data is")
    local id = data.aormationId
    if not self.TacticalActData[id] then
        --如果这时候阵法信息还没有回来，那就重新请求一下最新的阵法信息
        self:reqData()
        return
    end
    if type == 1 then        
        local armyType = tonumber(data.armyType)
        local nowLevel = tonumber(data.level)
        local info = self.TacticalActData[id].propInfo
        if info then
            info[armyType].level = nowLevel
            info[armyType].finishTime = -1
        end
    elseif type == 2 then
        local state = data.state or -1
        self.TacticalActData[id].state = tonumber(state)        
    elseif type == 3 then
        local state = data.state or -1
        self.TacticalActData[id].state = tonumber(state)  
    end
    CCSafeNotificationCenter:postNotification("TacticalDepMainView.refreshView",CCString:create("1"))
    CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.refreshView")
    CCSafeNotificationCenter:postNotification("TacticalDepBattleView.refreshView")
    CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.refreshView")

end

--向服务器请求玩家阵法信息
function TacticalDepController:reqData()
    local cmd = TacitalDepGetInfoCmd.create()
    cmd:send()
end

--获取服务器来数据
function TacticalDepController:getServerResponse( tbl )
    if nil == self.TacticalActData then
        self.TacticalActData = {}
    end
    -- dump(tbl,"hxq getServerResponse tbl is")
    if nil ~= tbl then        
        for k, v in pairs(self.TacticalXMLInfo) do
            local aormationId = v.id
            local info = tbl[aormationId]
            if info then
                -- dump(aormationId,"hxq aormationId is ")
                local tempTbl = v
                --state:-1 未解锁  0:休闲  1:守城中  2:出征中              
                tempTbl.state = tonumber(info.state) or State_Info.Unlock
                local propArr = info.aormationList or {}
                -- dump(propArr,"hxq propArr is ")
                if nil == tempTbl.propInfo then
                    tempTbl.propInfo ={}
                    --初始化阵法球信息
                    for index = 1,8 do
                        tempTbl.propInfo[index]={level=0,finishTime=-1}
                    end
                end
                for key, value in pairs(propArr) do
                    local armyType = tonumber(value.armyType) or -1
                    if armyType > 0 then
                        tempTbl.propInfo[armyType] = {level=tonumber(value.level),finishTime = tonumber(value.time) or -1}
                    end
                end                 
                tempTbl.finishTime = info.time or -1
                tempTbl.currentArmyType = info.armyType or 0
                self.TacticalActData[aormationId] = tempTbl
            end
        end
    end
    CCSafeNotificationCenter:postNotification("TacticalDepMainView.refreshView")
    CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.refreshView")
    CCSafeNotificationCenter:postNotification("TacticalDepBattleView.refreshView")
    
end

--解锁阵法
function TacticalDepController:unLockAormation(id)
    if nil == id then
        return
    end
    local cmd = TacitalDepUnLockCMD.create(id)
    cmd:send()
end

function TacticalDepController:getUnLockAormation(tbl)
    if nil ~= tbl then 
        --解锁后刷新
        local id = tbl.aormationId or ""
        if id ~= "" then
            if tbl.state then
                self.TacticalActData[id].state = tonumber(tbl.state)                
            end
            if tbl.gold then
                GlobalDataCtr.setPlayerGold(tonumber(tbl.gold))
            end

        end
        CCSafeNotificationCenter:postNotification("TacticalDepMainView.refreshView",CCString:create("1"))
    end
end

--演习阵法条件
function TacticalDepController:sendLearnItemCondition(id,armyType,level)
    local cmd = TacitalDepLearnInfoCMD.create(id,armyType,level)
    cmd:send()
end

function TacticalDepController:getLearnItemCondition(tbl)
    -- dump(tbl,"hxq getLearnItemCondition tbl is:")
    --[[
        * @r|researchNeed|String|升级消耗的道具   格式:道具id;道具数量|道具id;道具数量
        * @r|timeResearch|String|升级所需要的时间（只能用通用加速） 单位:秒
        * @r|effect|String|当前级别作用号效果    格式:  作用号;值|作用号;值|作用号;值|作用号;值
        * @r|power|int|当前级别提供的战斗力
        * @r|upLevelCondition|String|前置解锁条件 ;分割
    ]]
    if tbl then
        local researchNeed = tbl.researchNeed or ""
        local timeResearch = tonumber(tbl.timeResearch) or 0
        local upLevelCondition = tbl.upLevelCondition or ""
        local power = tonumber(tbl.power) or 0
        local prePower = tonumber(tbl.prePower) or 0
        local id = tbl.aormationId
        local armyType = tbl.armyType
        local level = tbl.level
        local key = id.."_"..armyType.."_"..level
        self.TacticalPropInfo[key].power = power
        self.TacticalPropInfo[key].prePower = prePower
        self.TacticalPropInfo[key].researchNeed = researchNeed
        self.TacticalPropInfo[key].timeResearch = timeResearch
        self.TacticalPropInfo[key].upLevelCondition = upLevelCondition
        CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.setLimitInfo")
    end
end

--研习阵法
function TacticalDepController:sendLearnItemById( itemId,type)
    local cmd = TacitalDepLearnCmd.create(itemId,type)
    cmd:send()
end

--快速研习，消耗金币
function TacticalDepController:sendUseGoldLearnItem(itemId,type,multyType,goodsStr)
    if nil == multyType then
        multyType = 0
        goodsStr = ""
    end
    local cmd = TacticalDepGoldUpCMD.create(itemId,type,multyType,goodsStr)
    cmd:send()
end

function TacticalDepController:getLearnItemRes( tbl,params )
    -- dump(tbl,"hxq tbl is ")
    local aormationId = tbl.aormationId    
    local armyType = tonumber(tbl.armyType) or -1    
    if armyType > 0 then
        local info = self.TacticalActData[aormationId].propInfo[armyType]
        if tbl.level then
            info.level = tonumber(tbl.level)            
        end
        if tbl.time then
            info.finishTime = tonumber(tbl.time)
        end
        if tbl.queue then
            local queue = params:objectForKey("queue")
            QueueController:call("addQueueInfo", queue)
        end
    end

    if tbl.gold then
        local gold = tonumber(tbl.gold)
        local playerInfo = GlobalData:call("getPlayerInfo")
        if playerInfo ~= nil then
            playerInfo:setProperty("gold", gold)
            CCSafeNotificationCenter:postNotification("city_resources_update")
        end
    end
    CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.refreshView")
    CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.refreshView")
end

--设置守护阵法
function TacticalDepController:sendSetProtectTacById(itemId)
    local cmd = TacitalDepSetProtectCMD.create(itemId)
    cmd:send()
end

--取消守城
function TacticalDepController:cancelProtectTacById(itemId)
    local cmd = TacitalDepCancelCMD.create(itemId)
    cmd:send()
end

function TacticalDepController:getSetProtectTacRes( tbl )
    local info = tbl.guardList
    for k, v in pairs(info or {}) do
        local id = v.aormationId
        local state = tonumber(v.state) or -1
        self.TacticalActData[id].state = state
    end
    CCSafeNotificationCenter:postNotification("TacticalDepMainView.refreshView",CCString:create("1"))
end


--读取和整理XML表数据
function TacticalDepController:initInfo()
    self.SoldirePositionTbl = {}--士兵队列信息
    self.TacticalActData={}--当前激活阵法详情
    self.TacticalXMLInfo={}--阵法主表信息描述
    self.TacticalPropInfo = {}--阵法属性详情索引表,8个阵法球属性加成数据

    self.SoldirePositionTbl = CCCommonUtilsForLua:getGroupByKey("Aormation_Arms_Array")
    table.sort( self.SoldirePositionTbl, 
    function(a,b)
        if tonumber(a.id) == tonumber(b.id) then
            return tonumber(a.start_x) > tonumber(b.start_x)
        else
            return tonumber(a.id)< tonumber(b.id) 
        end
    end )

    local Aormation_Arms_Effect = CCCommonUtilsForLua:getGroupByKey("Aormation_Arms_Effect")
    for k, v in pairs(Aormation_Arms_Effect or {}) do
        local key = v.Aormation_id.."_"..v.arms.."_"..v.level
        v.index=key
        self.TacticalPropInfo[key]=v
    end

    local XMLData = CCCommonUtilsForLua:getGroupByKey("Aormation_info")
    for k,v in pairs(XMLData or {}) do
        table.insert(self.TacticalXMLInfo,v)
    end
    table.sort( self.TacticalXMLInfo, function(a,b) return tonumber(a.index)<tonumber(b.index) end )
--[[
阵法ID  Aormation_id  对应的阵法ID
对应兵种  arms  1-8和arms一样
等级  level  科技的等级
最大等级  max_level  科技的最大等级
兵种名称  arms_name  对应兵种的名称Dialog
科技名称  science_name  科技的名称
科技描述  description  科技的描述
作用号名称  effect_name|effect_name|effect_name  作用号的名称
作用号值  effect_value|effect_value|effect_value  作用号的值
色值    color|color|color
]]
end

--获取当前守护阵法ID
function TacticalDepController:getGuardAormationId()
    local id = ""
    for k, v in pairs(self.TacticalActData) do
        local state = v.state
        if state == 1 then
            id = k
        end
    end
    return id
end

function TacticalDepController:checkRedTipState(aormationId,armyType,level)
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_AORMATION)
    if qid ~= QID_MAX then
        return false
    end
    local pre_key = aormationId.."_"..tostring(armyType).."_"..tostring(level)
    local pre_info = self.TacticalPropInfo[pre_key]
    if pre_info then
        local max_level = tonumber(pre_info.max_level) or 0
        if level == max_level then
            self.TacticalPropInfo[pre_key].tip_state = 0
            return false
        end

        --如果已有缓存，不再遍历
        local cache = pre_info.tip_state or -1
        if cache ~= -1 then
            if cache == 0 then
                return false
            else
                return true
            end
        end
    else
        return false
    end
    local state = false
    local key = aormationId.."_"..tostring(armyType).."_"..tostring(level + 1)
    local info = self.TacticalPropInfo[key] 
    if info then
        local research_need = info.research_need or "" --道具消耗
        local science_condition = info.science_condition or "" --前置条件消耗
        if research_need == "" and science_condition == "" then
            return true
        end
        --前置条件
        if science_condition ~= "" then
            local condictions1 = string.split(science_condition,"|")
            for k, v in pairs(condictions1 or {} )do
                local id = v
                local AormationId = CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", id, "Aormation_id")
                local armyType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", id, "arms"))
                local level = tonumber(CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", id, "level"))
                local Info = self.TacticalActData[AormationId].propInfo
                local currentLevel = Info[armyType].level
                if level > currentLevel then
                    self.TacticalPropInfo[pre_key].tip_state = 0
                    return false
                end
            end
        end

        --检查道具
        local condictions2 = string.split(research_need,"|")
        for k, v in pairs(condictions2 or {} )do
            local costTools = string.split(v,";")
            local goodsId = tonumber(costTools[1]) or nil
            local cost = tonumber(costTools[2]) or 0
            if goodsId == nil then
                self.TacticalPropInfo[pre_key].tip_state = 0
                return false
            end
            local tinfo = ToolController:call("getToolInfoByIdForLua", goodsId)
            if tinfo then
                local number = tinfo:call("getCNT")
                if number < cost then
                    self.TacticalPropInfo[pre_key].tip_state = 0
                    return false
                end
            else
                self.TacticalPropInfo[pre_key].tip_state = 0
                return false
            end
        end
        self.TacticalPropInfo[pre_key].tip_state = 1
        state = true
    end
    return state   
end

--出征界面提供默认阵法，无可选项返回 ""
function TacticalDepController:setBattleSel(dict, isSkip)
    local res = ""   
    if isSkip then
		if utils.isAppVersionBigThan('10.08') then
			isSkip = false
		end
	end 
    if isFunOpenByKey('formation_train_close_1') and not isSkip then
		dict:setObject(CCString:create(res),"aormationId")
		return
    end
    local canUseAormations = {}
    local params = dictToLuaTable(dict)
    local searchType =  0 --0:出征界面检查  1:MarchFormationView
    if params.type and params.type == "MarchFormation" then
        searchType = 1
    end
    local function getAorTotalLv( propInfo )
        local _level = 0
        for armyType, info in pairs(propInfo or {}) do
            _level = _level + (tonumber(info.level) or 0)
        end
        return _level
    end
    if searchType == 0 then

        for id, v in pairs(self.TacticalActData) do       
            --可用于出征的阵法
            if tonumber(v.state) == 0 then
                local totalLv = getAorTotalLv(v.propInfo)
                table.insert( canUseAormations, {id = id, weight = totalLv} )
            end
        end
        if #canUseAormations ~= 0 then
            table.sort( canUseAormations, function(a,b) return a.weight > b.weight end )
            res = canUseAormations[1].id
        end
    elseif searchType == 1 then
        for id, v in pairs(self.TacticalActData) do       
            --可用于出征的阵法
            if tonumber(v.state) ~= -1 then
                res = id
                break
            end
        end
    end
    dict:setObject(CCString:create(res),"aormationId")
end

--出征界面选择阵法
function TacticalDepController:checkAormationState(dict)
    local dictData = dictToLuaTable(dict)
    if dictData.aormationId ~= nil then
        local Id = dictData.aormationId
        local info = self.TacticalActData[Id]
        if info then
            local state = info.state or -1
            if state == -1 then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
                CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(""))
            elseif state == 0 then
                CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(Id))
            elseif state == 1 then                
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700224"))
                CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(""))
            elseif state == 2 then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700221"))
                CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(""))              
            end
        end
    end
end

--获取阵法数据
function TacticalDepController:getAormationData(aormationId)
    return self.TacticalActData[aormationId]
end

function TacticalDepController:purgeData()
    self:initInfo()
end

return TacticalDepController

local CrownManager = class("CrownManager")

CrownManager.crownState_notActive = "0"
CrownManager.crownState_active = "1"
CrownManager.crownState_notHave = "2"
CrownManager.usedForType_Entrance = 1   --入口使用
CrownManager.usedForType_Top = 2        --主页使用
CrownManager.usedForType_Detail = 3        --神器详情
CrownManager.msg_upgradeSubClass = "msg.upgradeSubClass"

CrownManager.classConfig = {}
CrownManager.lvConfig = {}
CrownManager.skillConfig = {}
CrownManager.baseSlotSkill = {}
--------------- 神域相关start ---------------
CrownManager.dominionConfig = {} 
CrownManager.dominionIndexMap = {}
CrownManager.DominionType = {
    -- 0未解锁 1解锁 2隐藏 3主神域 4副神域
    LOCK    = "0",
    UNLOCK  = "1",
    NONE    = "2",
    MAIN    = "3",
    -- DEPUTY  = "4",
}
--------------- 神域相关end ---------------

------王冠解锁
local unlockCrownCommand = class("unlockCrownCommand", LuaCommandBase)
CrownManager.msg_unlockCrownCommand = "crown.unlock"
function unlockCrownCommand:create(crownId)
    MyPrint("unlockCrownCommand:create", crownId)
  local ret = unlockCrownCommand.new()
  ret:initWithName(CrownManager.msg_unlockCrownCommand)
  ret:putParam("crownId", CCInteger:create(crownId))
  return ret
end

 -- "unlockCrownCommand params" = {
 --     "_cok_"      = "542027000060"
 --     "addingTime" = "1540542120"
 --     "crownId"    = "30033502"
 --     "infoDic" = {
 --         "crownId" = 30033502
 --     }
 --     "state"      = "0"
 -- }
function unlockCrownCommand:handleReceive( dict )
    MyPrint("unlockCrownCommand:handleReceive")
    local tbl, params = self:parseMsg(dict, true)
    Dprint("unlockCrownCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "unlockCrownCommand params")
    CrownManager.updateData(tbl)
    CCSafeNotificationCenter:postNotification(CrownManager.msg_unlockCrownCommand)
    return true
end

------获取王冠解锁条件
local getUnlockConditionsCommand = class("getUnlockConditionsCommand", LuaCommandBase)
CrownManager.msg_getunlockCrownCommand = "crown.unlockinfo"
function getUnlockConditionsCommand:create(crownId)
    MyPrint("getUnlockConditionsCommand:create", crownId)
  local ret = getUnlockConditionsCommand.new()
  ret.crownId = crownId
  ret:initWithName(CrownManager.msg_getunlockCrownCommand)
  ret:putParam("crownId", CCInteger:create(crownId))
  return ret
end

function getUnlockConditionsCommand:handleReceive( dict )
    MyPrint("getUnlockConditionsCommand:handleReceive")
    local tbl, params = self:parseMsg(dict, true)
    Dprint("getUnlockConditionsCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "getUnlockConditionsCommand params")
    if tbl.conditions then 
        CrownManager.processUnlockConditions(self.crownId, tbl)
        CCSafeNotificationCenter:postNotification(CrownManager.msg_getunlockCrownCommand)
    end
    return true
end

------王冠升级
local upgradeCommand = class("upgradeCommand", LuaCommandBase)

function upgradeCommand:create(crownId)
    MyPrint("upgradeCommand:create", crownId)
  local ret = upgradeCommand.new()
  ret:initWithName("crown.upgrade")
  ret:putParam("crownId", CCInteger:create(crownId))
  return ret
end

function upgradeCommand:handleReceive( dict )
    MyPrint("upgradeCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("upgradeCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("crown.remove")
        end
        return tbl
    end

    dump(tbl, "upgradeCommand params")

    CrownManager.updateData(tbl)
    if CrownManager.isOpenDominion() then
        CCSafeNotificationCenter:postNotification("crown.upgrade.success")
    else
        CCSafeNotificationCenter:postNotification("crown.resp")
    end
    return true
end

------王冠进阶
local advanceCommand = class("advanceCommand", LuaCommandBase)

function advanceCommand:create(crownId)
    MyPrint("advanceCommand:create", crownId)
    local ret = advanceCommand.new()
    ret:initWithName("crown.advance")
    ret:putParam("crownId", CCInteger:create(crownId))
    return ret
end

function advanceCommand:handleReceive( dict )
    Dprint("advanceCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("advanceCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("crown.remove")
        end
        return tbl
    end

    -- dump(tbl, "advanceCommand params")
    CrownManager.updateData(tbl)
    if CrownManager.isOpenDominion() then
        CCSafeNotificationCenter:postNotification("crown.advance.success")
    else
        local bsuccess = CrownManager.checkAdvanceResult(tbl)
        CCSafeNotificationCenter:postNotification("crown.resp")
        if bsuccess then
            CCSafeNotificationCenter:postNotification("crown.advance.success")
        else
            CCSafeNotificationCenter:postNotification("crown.advance.fail")
        end
    end
    return true
end

------升级技能
local upgradeSkillCommand = class("upgradeSkillCommand", LuaCommandBase)

function upgradeSkillCommand:create(slot, id, crownId)
  local ret = upgradeSkillCommand.new()
  MyPrint("upgradeSkillCommand:create", slot, id, crownId)
  ret:initWithName("crown.upgradeSkill")
  ret:putParam("slot", CCInteger:create(atoi(slot)))
  ret:putParam("id", CCString:create(tostring(id)))
  ret:putParam("crownId", CCInteger:create(crownId))
  return ret
end

function upgradeSkillCommand:handleReceive( dict )
    Dprint("upgradeSkillCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("upgradeSkillCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("crown.remove")
            CCCommonUtilsForLua:call("flyHint", "", getLang("5600174"))
        end
        return tbl
    end

    -- dump(tbl, "upgradeSkillCommand params")

    CrownManager.updateData(tbl)
    CCSafeNotificationCenter:postNotification("crown.resp")
    CCCommonUtilsForLua:call("flyHint", "", getLang("5600175"))

    return true
end

------幸运值清空时间
local updateTimeCommand = class("updateTimeCommand", LuaCommandBase)

function updateTimeCommand:create(crownId)
    local ret = updateTimeCommand.new()
    ret:initWithName("crown.luckPointTime")
    ret:putParam("crownId", CCInteger:create(crownId))
    return ret
end

function updateTimeCommand:handleReceive( dict )
    Dprint("updateTimeCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("updateTimeCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("crown.remove")
        end
        return tbl
    end

    dump(tbl, "updateTimeCommand params")

    CrownManager.updateData(tbl)
    CCSafeNotificationCenter:postNotification("crown.resp")

    return true
end
----------------装备或卸下 神器

local equipCrownCommand = class("equipCrownCommand", LuaCommandBase)

function equipCrownCommand:create(crownId)
    local ret = equipCrownCommand.new()
    ret:initWithName("crown.equip")
    ret:putParam("crownId", CCInteger:create(crownId))
    return ret
end

function equipCrownCommand:handleReceive( dict )
    Dprint("equipCrownCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("equipCrownCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("crown.remove")
        end
        return tbl
    end

    dump(tbl, "equipCrownCommand params")
    if CrownManager.isOpenDominion() then
        CrownManager.updateDominionData(tbl) 
    end
    CrownManager.updateData(tbl)
    local crownId = (tbl.infoDic and tbl.infoDic.crownId) and tbl.infoDic.crownId or ""
    CCSafeNotificationCenter:postNotification("crown.active", CCString:create(crownId))
    return true
end


--************************************************************************
--*********************          神器共鸣-协议         *********************
--************************************************************************
--[[
    获取某个神器的共鸣数据
    crown.resonanceInfo     单个神器共鸣界面
        参数
            crownId     String      神器id
        返回
            crownId     String          传来的神器id
            goods       array           需要的道具和数量
                itemId      String      道具id
                num         int         需要的数量
]]
local CrownGetResonateInfoCmd = class("CrownGetResonateInfoCmd", LuaCommandBase)
function CrownGetResonateInfoCmd:create(crownId)
    local ret = CrownGetResonateInfoCmd.new()
    ret:initWithName("crown.resonanceInfo")
    ret:putParam("crownId", CCInteger:create(atoi(crownId)))
    return ret
end

function CrownGetResonateInfoCmd:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local index = CrownManager.getIndexById(params.crownId)
    local crownData = CrownManager.crown_list[index]
    if not crownData.resonanceInfo then
        crownData.resonanceInfo = {}
    end
    
    crownData.resonanceInfo.goods = params.goods

    CCSafeNotificationCenter:postNotification("CrownResonateView:refreshView", CCBool:create(false))
end


-- 神器共鸣-调律
--[[
    crown.resonance     调律
        参数
            crownId     String      神器id
        返回
            crownId     String      传来的神器id
            changeList  array       下次升级同步率变化数组
                crownId     String      神器id
                delta       double      变化值
                resonance   double      同步率 变化后的值
            goods       array       需要的道具和数量
                itemId      String      道具id
                num         int         需要的数量
]]
local CrownResonateCmd = class("CrownResonateCmd", LuaCommandBase)
function CrownResonateCmd:create(crownId)
    local ret = CrownResonateCmd.new()
    ret:initWithName("crown.resonance")
    ret:putParam("crownId", CCInteger:create(atoi(crownId)))
    return ret
end

function CrownResonateCmd:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local index = CrownManager.getIndexById(params.crownId)
    local crownData = CrownManager.crown_list[index]
    if not crownData.resonanceInfo then
        crownData.resonanceInfo = {}
    end
    crownData.resonanceInfo.changeList = params.changeList
    crownData.resonanceInfo.goods = params.goods

    for _, value in ipairs(params.changeList) do
        local index = CrownManager.getIndexById(value.crownId)
        local crownData = CrownManager.crown_list[index]
        crownData.resonance = value.resonance
    end

    CCSafeNotificationCenter:postNotification("CrownResonateView:refreshView")
    CCSafeNotificationCenter:postNotification("CrownResonateView:crownResonateCallback")
    CCSafeNotificationCenter:postNotification("CrownResonateCell:showUpSpine", CCString:create(crownData.crown_id))
end

------解锁神域
--[[
    入参
	    dominionId 	int 神域id
    反参
        dominionId 	int 神域id
        -- state		int 神域状态 0 待解锁 1 已解锁 
        state		int 0未解锁 1解锁 2隐藏 3主神域 4副神域
        unlockCrown obj 解锁神器
            crownId	  int 神器id
            state	  int 神器状态 0 未激活
]]
local unlockDominionCommand = class("unlockDominionCommand", LuaCommandBase)
CrownManager.msg_unlockDominionCommand = "crown.unlockDominion"
function unlockDominionCommand:create(dominionId)
    MyPrint("unlockDominionCommand:create", dominionId)
    local ret = unlockDominionCommand.new()
    ret:initWithName(CrownManager.msg_unlockDominionCommand)
    ret:putParam("dominionId", CCInteger:create(dominionId))
    return ret
end

function unlockDominionCommand:handleReceive( dict )
    MyPrint("unlockDominionCommand:handleReceive")
    local tbl, params = self:parseMsg(dict, true)
    Dprint("unlockDominionCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    -- dump(tbl, "unlockDominionCommand tbl")
    CrownManager.updateDominionData(tbl)
    CCSafeNotificationCenter:postNotification(CrownManager.msg_unlockDominionCommand)
    return true
end

----------------------------
function CrownManager.initConfig(params)
    if not CrownManager.isInit then
        CrownManager.isInit = false
    end

    if params then
        local openDominion = CCCommonUtilsForLua:isFunOpenByKey("dominion")
        CrownManager.initDataConfig()
        local dominiList = params:objectForKey("domini_list")
        if dominiList ~= nil then
            CrownManager.initDominionList(dominiList)
        end
        local crownConfig = params:objectForKey("crown_list")
        if crownConfig ~= nil then
            if not openDominion then CrownManager.isInit = true end
            CrownManager.crown_list = arrayToLuaTable(crownConfig)
            table.sort(CrownManager.crown_list, function (a, b)
                return tonumber(a.crown_id) < tonumber(b.crown_id)
            end)

            if openDominion and table.isNilOrEmpty(CrownManager.dominionConfig) == false then
                for k,v in pairs(CrownManager.crown_list) do 
                    v.dominionIndex = CrownManager.getDominionDataByCrownId(v.crown_id).index
                    -- v.dominionId = 
                end
                -- dump(CrownManager.crown_list, "initConfig CrownManager.crown_list----")
            end
        end

        if openDominion and CrownManager.crown_list ~= nil and CrownManager.domini_list ~= nil then
            CrownManager.isInit = true
        end

        local crownEffectConfig = params:objectForKey("crown_effects")
        if crownEffectConfig ~= nil then 
            crownEffectConfig = arrayToLuaTable(crownEffectConfig)
            CrownManager.updateEffects(crownEffectConfig)
        end
        CrownManager.switch = CCCommonUtilsForLua:isFunOpenByKey("imperial_crown_on")
    end
end

--前台表数据
function CrownManager.initDataConfig()
    if table.isNilOrEmpty(CrownManager.classConfig) then
        local tempTable = LocalController:call("DBXMLManager"):call("getGroupByKey", "imperial_crown_class")
        CrownManager.classConfig = dictToLuaTable(tempTable)
    end
    if table.isNilOrEmpty(CrownManager.dominionConfig) then
        local _xmlData = CCCommonUtilsForLua:getGroupByKey("imperial_dominion")
        CrownManager.dominionConfig = _xmlData
        for k,v in pairs(CrownManager.dominionConfig) do
            CrownManager.dominionIndexMap[v.index] = v
        end
        -- dump(CrownManager.dominionIndexMap, "CrownManager.dominionConfig dominionIndexMap")
    end
end

---------------请求---------------
function CrownManager.upgrade(crownId)
    local cmd = upgradeCommand:create(crownId)
    cmd:send()
end

function CrownManager.advance(crownId)
    local cmd = advanceCommand:create(crownId)
    cmd:send()
end

function CrownManager.upgradeSkill(slot, crownId)
    local index = CrownManager.getIndexById(crownId)
    local skillId = CrownManager.crown_list[index].skills[slot].id
    if skillId then
        local cmd = upgradeSkillCommand:create(slot, skillId, crownId)
        cmd:send()
    end
end

function CrownManager.updateResetTime(crownId)
    local cmd = updateTimeCommand:create(crownId)
    cmd:send()
end

function CrownManager.getResonateInfo(crownId)
    local cmd = CrownGetResonateInfoCmd:create(crownId)
    cmd:send()
end

function CrownManager.resonateCrown(crownId)
    local cmd = CrownResonateCmd:create(crownId)
    cmd:send()
end

function CrownManager.reqUnlockDominion(dominionId)
    local cmd = unlockDominionCommand:create(dominionId)
    cmd:send()
end

---------------请求---------------

function CrownManager.updateData(crownData)
    local checkSkill =  true

    local crownId = crownData.crownId
    local index = CrownManager.getIndexById(crownId)
    if crownData.crownId then 
        CrownManager.crown_list[index].crownId = crownData.crownId
    end
    if crownData.lv then 
        CrownManager.crown_list[index].lv = crownData.lv
    end
    if crownData.class then 
        CrownManager.crown_list[index].class = crownData.class
    end
    if crownData.state then 
        CrownManager.crown_list[index].state = crownData.state
    end
    if crownData.subClass then 
        CrownManager.crown_list[index].subClass = crownData.subClass
    end
    if crownData.isMax then 
        CrownManager.crown_list[index].isMax = crownData.isMax
    end
    if crownData.goodsJinJie then 
        CrownManager.crown_list[index].goodsJinJie = crownData.goodsJinJie
    end
    if crownData.totalSubClass then 
        CrownManager.crown_list[index].totalSubClass = crownData.totalSubClass
    end
    if crownData.exp then 
        CrownManager.crown_list[index].exp = crownData.exp
    end
    if crownData.expUp then 
        CrownManager.crown_list[index].expUp = crownData.expUp
    end
    if crownData.goods then 
        CrownManager.crown_list[index].goods = crownData.goods
    end
    if crownData.status then 
        CrownManager.crown_list[index].status = crownData.status
    end
    if crownData.desc then 
        CrownManager.crown_list[index].desc = crownData.desc
    end
    if crownData.value then 
        CrownManager.crown_list[index].value = crownData.value
    end
    if crownData.level then 
        CrownManager.crown_list[index].level = crownData.level
    end
    if crownData.reduceItemCount then 
        CrownManager.crown_list[index].reduceItemCount = crownData.reduceItemCount
    end
    if crownData.increaseLuckyCount then 
        CrownManager.crown_list[index].increaseLuckyCount = crownData.increaseLuckyCount
    end
    if crownData.reduce_item_pre then 
        CrownManager.crown_list[index].reduce_item_pre = crownData.reduce_item_pre
    end
    if crownData.multiple_lucky_pre then 
        CrownManager.crown_list[index].multiple_lucky_pre = crownData.multiple_lucky_pre
    end
    if crownData.nextLvDesc then 
        CrownManager.crown_list[index].nextLvDesc = crownData.nextLvDesc
    end
    if crownData.nextLvValue then 
        CrownManager.crown_list[index].nextLvValue = crownData.nextLvValue
    end
    if crownData.skills then 
        CrownManager.crown_list[index].skills = crownData.skills
    end
    if crownData.result then 
        for i=1, #crownData.result do
            local index = CrownManager.getIndexById(crownData.result[i].crownId) 
            CrownManager.crown_list[index].state = crownData.result[i].state
        end
    end
    if crownData.luckyPoint then 
        CrownManager.crown_list[index].luckyPoint = crownData.luckyPoint
    end
    if crownData.luckyPointResetTime then 
        CrownManager.crown_list[index].luckyPointResetTime = crownData.luckyPointResetTime
    end

    CCSafeNotificationCenter:postNotification("crown.remove")
end

function CrownManager.canUpSkill(crownIdx, skillSlot)
    MyPrint(crownIdx,skillSlot,"canUpSkill+++")
    local yes = false
    if crownIdx and skillSlot and CrownManager.crown_list and CrownManager.crown_list[crownIdx] 
        and CrownManager.crown_list[crownIdx].skills and CrownManager.crown_list[crownIdx].skills[skillSlot] then
        local skillData = CrownManager.crown_list[crownIdx].skills[skillSlot]
        if skillData.nextName then
            local goods = skillData.goods
            if goods ~= "" then
                local goodsTab = string.split(goods, ";")
                if #goodsTab >= 2 then
                    local itemId = goodsTab[1]
                    local itemNum = goodsTab[2]
                    MyPrint(itemId,itemNum,"canUpSkill+++1")
                    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
                    if tinfo then
                        local count = tinfo:call("getCNT")
                        MyPrint(itemId,itemNum,count,"canUpSkill+++2")
                        if count >= tonumber(itemNum) then
                            yes=true
                        end
                    end
                end
            end
        end
    end
    return yes
end

function CrownManager.chkAllCanUpSkill(crownIdx)
    MyPrint(crownIdx,skillSlot,"canUpSkill+++")
    local yes = false
    if crownIdx and CrownManager.crown_list and CrownManager.crown_list[crownIdx] then
        local skills = CrownManager.crown_list[crownIdx].skills
        if skills then 
            for k,v in pairs(skills) do
                if CrownManager.canUpSkill(crownIdx, k) then 
                    return true
                end
            end
        end
    end
    return yes
end

function CrownManager.updateSkills(skills, crownId)
    local index = CrownManager.getIndexById()
    CrownManager.crown_list[index].skills = {}

    for _, skill in ipairs(skills or {}) do
        CrownManager.crown_list[index].skills[skill.slot] = skill.id
    end
end

function CrownManager.updateOrgState(unlockCrowns)
    for i = 1, #unlockCrowns do
        local index = CrownManager.getIndexById(unlockCrowns[i])
        CrownManager.crown_list[index].state = "0"
    end
   

end

function CrownManager.updateEffects(effects)
    CrownManager.effects = {}
    if effects == nil then return 0 end
    for i=1, #effects do 
        CrownManager.effects[tostring(effects[i].k)] = effects[i].v
    end
    -- dump(CrownManager.effects,"CrownManager.updateEffects")
    if CrownManager.switch then
        local luaEffectCtr = DataController.LuaEffectController
        luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.Crown,CrownManager.effects)
    end
end

function CrownManager.getCurrentSkillData(slot, crownId)
    local index = CrownManager.getIndexById()
    if CrownManager.crown_list[index].skills then
        return CrownManager.crown_list[index].skills
    end
end

function CrownManager.getNextSkillData(slot)
    if CrownManager.skills then
        local id = CrownManager.baseSlotSkill[tostring(slot)]
        local currentSkillData = CrownManager.skillConfig[id]
        local nextId = currentSkillData.nextID
        if nextId then
            return CrownManager.skillConfig[nextId]
        else
            return nil
        end
    end
end

--检查是否进阶成功
function CrownManager.checkAdvanceResult(crownData)
    if CrownManager.isNewCrown() then --新的王冠进阶必定成功
        return crownData.subClass ~= nil and crownData.totalSubClass ~= nil
    end
    local crownId = crownData.crownId
    local index = CrownManager.getIndexById(crownId)
    if crownData.class then 
        if CrownManager.crown_list[index].class < crownData.class then
            return true
        end
    end
    return false
end


--检查技能是否升级成功
function CrownManager.checkUpgradeSkillResult(skills, crownId)
    local success = false
    --检查技能槽
    local index = CrownManager.getIndexById(crownId)

    if CrownManager.crown_list[index].crownId == crownId then 
        for _, skill in ipairs(skills or {}) do
            if CrownManager.crown_list[index].skills[skill.slot] and CrownManager.crown_list[index].skills[skill.slot] ~= skill.id then
                success = true
                break
            end
        end 
    end

    if success then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600172"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600173"))
    end
end

function CrownManager.isNewCrown()
   return CCCommonUtilsForLua:isFunOpenByKey("new_crown2")
end 

function CrownManager.initCrownEntranceTableView(dict)
    local m_selfInfoNode = dict:objectForKey("m_selfInfoNode")
    local m_nodeCrownNew = dict:objectForKey("m_nodeCrownNew")
    local m_nodeBotTitle = dict:objectForKey("m_nodeBotTitle") 
    local m_armedNode = dict:objectForKey("m_armedNode")
    local isDataOk = CrownManager.isCrownDataReady()
    MyPrint("m_selfInfoNode,m_selfInfoNode,m_nodeBotTitle,isDataOk:",m_selfInfoNode, m_selfInfoNode, m_nodeBotTitle, m_armedNode,isDataOk)
    if isDataOk and CrownManager.isNewCrown() and m_selfInfoNode and m_nodeCrownNew and m_nodeBotTitle and m_armedNode then
        m_selfInfoNode = tolua.cast(m_selfInfoNode, "cc.Node")
        m_nodeCrownNew = tolua.cast(m_nodeCrownNew, "cc.Node")
        m_armedNode = tolua.cast(m_armedNode, "cc.Node")

        local view = nil
        if CCCommonUtilsForLua:isFunOpenByKey("lord_head_new") then   --开关开了以后，主界面原来的军衔转移到CrownAndArmedView中
            m_armedNode:setVisible(false)
            view = Drequire("game.crown.CrownAndArmedEntrance"):create()
        else
            view = Drequire("game.crown.CrownEntranceNew"):create()
        end

        if view then 
            local m_scrollContainer = dict:objectForKey("m_scrollContainer")
            m_nodeCrownNew:removeAllChildren()
            if m_scrollContainer then
                m_scrollContainer:setContentSize(CCSize(640, 720+180))
            end
            m_armedNode:setPositionY(10)
            view:setAnchorPoint(0.5,1)
            m_nodeCrownNew:addChild(view)
            if CCCommonUtilsForLua:isFunOpenByKey("lord_head_new") then
                m_nodeBotTitle:setVisible(false)
            else
                m_selfInfoNode:setPositionY(-550)
                view:setPositionY(140)
                m_nodeBotTitle:setVisible(true)
            end
        end
    end
end

function CrownManager.checkCrownConditonOk(crownId, data)
    for k, crown in pairs(CrownManager.crown_list) do 
        if crown.crown_id == data.preCrownId then
            data.crownSmallPic = CrownManager.getCrownSmallPic(crown.crown_id)
            data.crownName = getLang(CrownManager.getCrownNameByClassAndId(crown.class, crown.crown_id))
            data.class = crown.class
            data.index = k
            data.isConditionOk= tonumber(data.class) >= tonumber(data.preClass)
        end
    end
end

function CrownManager.getCrownSmallPic(crownId)
    if CrownManager.isOpenDominion() then
        return crownId.."_crown_small_icon.png"
    end
   
    if tonumber(crownId) == 30033503 then -- 弗雷的神船
        return "fulei_icon.png"
    else
        return crownId.."_crown_small_icon.png"
    end
end

-- "conditions" = {
--     1 = {
--         "preClass"   = "3"
--         "preCrownId" = "30033500"
--         "type"       = "4"
--     }
--     2 = {
--         "preClass"   = "3"
--         "preCrownId" = "30033501"
--         "type"       = "4" --表示王冠解锁条件
--     }
-- }
function CrownManager.processUnlockConditions(crownId, data)
    CrownManager.isCanUnlockReqCrown = true
    CrownManager.tblUnlockConditions = {}
    for k,con in pairs(data.conditions) do 
        if con.type == "4" then 
            CrownManager.checkCrownConditonOk(crownId, con)
            CrownManager.tblUnlockConditions[#CrownManager.tblUnlockConditions+1] = con
            if not con.isConditionOk then 
                CrownManager.isCanUnlockReqCrown = false
            end
        end
    end
end

function CrownManager.getUnlockConditions(crownId)
    local cmd = getUnlockConditionsCommand:create(crownId)
    cmd:send()
end

function CrownManager.unlockCrown(crownId)
    local cmd = unlockCrownCommand:create(crownId)
    cmd:send()
end

function CrownManager.getAssistPreValue(crownId)
    for k,v in pairs(CrownManager.crown_list) do 
        if v.crown_id == crownId then 
            return (tonumber(v.assist_pre) / 100)
        end
    end
    return 0
end 

function CrownManager.getCurrentActiveCrownId()
    for k,v in pairs(CrownManager.crown_list) do 
        if v.state == CrownManager.crownState_active then 
            return v.crown_id
        end
    end
    return "-1"
end 

-- "tblAllDesValues+++" = {
--     "113808" = 7
--     "113811" = 7
--     "113814" = 7
--     "113817" = 7
-- }
function CrownManager.getActiveCrownTipInfo(crownIdBeActived, pageIdxNum)
    local curActCrownId = CrownManager.getCurrentActiveCrownId()
    local assistValue = CrownManager.getAssistPreValue(curActCrownId)
    local contentTip = getLang("5600253",assistValue.."%") 
    local tblBufs = {}
    local tblAllDesValues1,tblAllDesValueTails1 = CrownManager.getTotalEffect(tostring(curActCrownId), tostring(crownIdBeActived), pageIdxNum)      
    local tblAllDesValues2,tblAllDesValueTails2 = CrownManager.getTotalEffect(tostring(crownIdBeActived), tostring(curActCrownId), pageIdxNum)

    local function getValue( tblData, skillName )
        for k,v in pairs(tblData) do 
            if k == skillName then 
                return v
            end
        end
        return nil
    end

    local function getTail( skillName )
        for k,tail in pairs(tblAllDesValueTails1) do 
            if k == skillName then 
                return tail
            end
        end
        for k,tail in pairs(tblAllDesValueTails2) do 
            if k == skillName then 
                return tail
            end
        end
        return ""
    end

    for k1,v1 in pairs(tblAllDesValues1) do
        local v2 = getValue(tblAllDesValues2, k1)
        local itemData = {}
        if v2 == nil then 
            itemData.skill = k1
            itemData.value = v1
            itemData.tail = getTail(k1)
            itemData.isNewSkill = true
            itemData.isUpSkill = true
            tblBufs[#tblBufs+1] = itemData
        else
            if v1 > v2 then 
                itemData.skill = k1
                itemData.value = v1-v2
                itemData.tail = getTail(k1)
                itemData.isUpSkill = true
                tblBufs[#tblBufs+1] = itemData
            elseif v1 < v2 then
                itemData.skill = k1
                itemData.value = v2-v1
                itemData.tail = getTail(k1)
                itemData.isUpSkill = false
                tblBufs[#tblBufs+1] = itemData
            end
        end
    end

   table.sort( tblBufs, function ( a,b )
        if not a.isUpSkill and b.isUpSkill then 
            return true
        end
        if a.isUpSkill and b.isUpSkill and a.value < b.value then 
            return true
        end
        if not a.isUpSkill and not b.isUpSkill and a.value < b.value then 
            return true
        end
        return false
    end )

    return contentTip,tblBufs
end 

function CrownManager.getActiveCrownTipInfoV2020(crownIdBeActived, curActCrownId, pageIdxNum)
    if curActCrownId == nil then
        curActCrownId = "-1"
    end
    local assistValue = CrownManager.getAssistPreValue(curActCrownId)
    local contentTip = getLang("5600253", assistValue.."%") 
    local tblBufs = {}
    local tblAllDesValues1,tblAllDesValueTails1 = CrownManager.getTotalEffect(tostring(curActCrownId), tostring(crownIdBeActived), pageIdxNum)      
    local tblAllDesValues2,tblAllDesValueTails2 = CrownManager.getTotalEffect(tostring(crownIdBeActived), tostring(curActCrownId), pageIdxNum)

    local function getValue( tblData, skillName )
        for k,v in pairs(tblData) do 
            if k == skillName then 
                return v
            end
        end
        return nil
    end

    local function getTail( skillName )
        for k,tail in pairs(tblAllDesValueTails1) do 
            if k == skillName then 
                return tail
            end
        end
        for k,tail in pairs(tblAllDesValueTails2) do 
            if k == skillName then 
                return tail
            end
        end
        return ""
    end

    for k1,v1 in pairs(tblAllDesValues1) do
        local v2 = getValue(tblAllDesValues2, k1)
        local itemData = {}
        if v2 == nil then 
            itemData.skill = k1
            itemData.value = v1
            itemData.tail = getTail(k1)
            itemData.isNewSkill = true
            itemData.isUpSkill = true
            tblBufs[#tblBufs+1] = itemData
        else
            if v1 > v2 then 
                itemData.skill = k1
                itemData.value = v1-v2
                itemData.tail = getTail(k1)
                itemData.isUpSkill = true
                tblBufs[#tblBufs+1] = itemData
            elseif v1 < v2 then
                itemData.skill = k1
                itemData.value = v2-v1
                itemData.tail = getTail(k1)
                itemData.isUpSkill = false
                tblBufs[#tblBufs+1] = itemData
            end
        end
    end

   table.sort( tblBufs, function ( a,b )
        if not a.isUpSkill and b.isUpSkill then 
            return true
        end
        if a.isUpSkill and b.isUpSkill and a.value < b.value then 
            return true
        end
        if not a.isUpSkill and not b.isUpSkill and a.value < b.value then 
            return true
        end
        return false
    end )

    return contentTip,tblBufs
end 

function CrownManager.isCrownDataReady()
    return CrownManager.crown_list and (#CrownManager.crown_list > 0)
end

function CrownManager.hasRedPoint(crownId)
    local function isJinJie(curCrown)
        local bJinJie = false
        local upper_limit = CrownManager.getCrownUpperLimitByClassAndId(curCrown.class, curCrown.crownId)
        if tostring(curCrown.lv) == upper_limit then --class is full
        local nextClassStr = CrownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
            if nextClassStr=="" then 
                nextClassStr = CrownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
            end
            if nextClassStr ~= "" then
                bJinJie = true
            end
        end
        return bJinJie
    end
    local function getCrownById(crownId)
        for k,v in pairs(CrownManager.crown_list) do 
            if v.crown_id == tostring(crownId) then 
                return v
            end
        end
        return nil
    end
    local hasRedPt = false
    local crownData = getCrownById(crownId)
    -- dump(crownId, "crownData682+++",10)
    -- dump(crownData, "crownData683+++",10)

    -- 未获得不显示红点
    if crownData.state == CrownManager.crownState_notHave then 
        return false
    end

    if crownData and crownData.isMax ~= "1" then 
        local needGoods = crownData.goods
        local jinjie = isJinJie(crownData)
        if jinjie then 
            needGoods = crownData.goodsJinJie
        end
        local tblGoods = string.split(needGoods, ";") --"212961;85"
        if tblGoods and #tblGoods > 1 then
            local myItemCnt = getToolCount(tblGoods[1])
            local itemNum = tonumber(tblGoods[2])
            MyPrint("myItemCnt, itemNum+++1",myItemCnt, itemNum)
            if not jinjie then  
                local reduce_item_pre = tonumber(crownData.reduce_item_pre)
                local reduceItemCount = tonumber(crownData.reduceItemCount)
                MyPrint("myItemCnt, itemNum+++22",myItemCnt, itemNum)
                if reduceItemCount > 0 then
                    itemNum = math.floor(itemNum*(1-reduce_item_pre/100))
                    MyPrint("myItemCnt, itemNum+++2",myItemCnt, itemNum)
                end
            end
            hasRedPt = myItemCnt >= itemNum
        end
    end
    return hasRedPt
end 

function CrownManager.getCrownSamllCellData(usedForType)
    local tbl = {}
    local tblState = {["0"]=getLang("5600222"),["1"]=getLang("5600221"),["2"]=getLang("5600250")}
    local averageResonance = CrownManager.getAverageResonance()
    for k,v in pairs(CrownManager.crown_list) do 
        local data = {}
        data.class = v.class
        data.index = k
        data.usedForType = usedForType 
        data.crownId = v.crown_id
        data.orgState = v.state --原始状态码 0未激活，1激活中，2未获得
        data.crownSmallPic = CrownManager.getCrownSmallPic(v.crown_id)
        data.crownName =  getLang(CrownManager.getCrownNameByClassAndId(v.class, v.crown_id, v.subClass))
        data.crowState = tblState[v.state] 
        if v.state == CrownManager.crownState_active then 
            data.crowStatePercent = "100%"
            data.resonanceStr = "100%"
        elseif v.state == CrownManager.crownState_notHave then 
            data.crowStatePercent = "0%"
            data.resonanceStr = "0%"
        else
            data.crowStatePercent = (tonumber(v.assist_pre) / 100).."%" 
            if v.resonance then
                data.resonanceStr = string.format("%.2f%%", atoi(averageResonance))
            end
        end
        tbl[k] = data
    end
    return tbl
end 

function CrownManager.getAverageResonance(pageIdxNum)
    local totalValue = 0
    local totalCount = 0
    for k, crown in pairs(CrownManager.crown_list or {}) do
        if CrownManager.isOpenDominion() then
            if crown.state ~= CrownManager.crownState_notHave and crown.dominionIndex == tostring(pageIdxNum) then
                totalCount = totalCount + 1
                totalValue = totalValue + atoi(crown.resonance)
                -- Dprint('crown.index:', crown.index, 'crown.resonance:', crown.resonance)
            end
        else
            if crown.state ~= CrownManager.crownState_notHave then
                totalCount = totalCount + 1
                totalValue = totalValue + atoi(crown.resonance)
            end
        end
    end

    if totalCount <= 0 then
        return 0
    end

    return totalValue/totalCount
end

function CrownManager.getTotalEffect(notActivedCrownId,toBeActivedCrownId, pageIdxNum)
    local averageResonance = CrownManager.getAverageResonance(pageIdxNum)
    local tblAllDesValues = {} --{des1=2.5,des2=2.5}
    local tblAllDesValueTails = {}
    local listData = CrownManager.crown_list
    if CrownManager.isOpenDominion() then
        if not pageIdxNum then
            pageIdxNum = 1
        end
        listData = CrownManager.getCrownListByDominionIdx(pageIdxNum)
    end
   
    for k, crown in pairs(listData) do
        local tblDesJie = {}
        local tblValuesJie = {}
        local descJie = CrownManager.getCrownDesc(crown.class, crown.subClass, crown.crownId)
        local valuesJie = CrownManager.getCrownValue(crown.class, crown.subClass, crown.crownId)
        if descJie and descJie ~= "" and valuesJie and valuesJie ~= "" then
            tblDesJie = string.split(descJie, "|")
            tblValuesJie = string.split(valuesJie, "|")
        end 
        local tblDes = string.split(crown.desc, "|")
        local tblValues = string.split(crown.value, "|")
        if (#tblDes == #tblValues) and (crown.state ~= CrownManager.crownState_notHave) then 
            if #tblDesJie > 0 and #tblDesJie == #tblValuesJie then
                for k,v in pairs(tblValuesJie) do
                    tblValues[#tblValues+1] = v
                end
                for k,v in pairs(tblDesJie) do
                    tblDes[#tblDes+1] = v
                end
            end
            local tmpNewValues = {}
            for k,val in pairs(tblValues) do --去掉%
                local q = string.find(val, "%%")
                local parValue = 0
                local strTail = ""
                if q == string.len(val) then
                    local strValue = string.sub(val, 1,string.len(val)-1)
                    parValue = tonumber(strValue)
                    strTail = "%"
                else
                    parValue = tonumber(val)
                end
                -- dump(parValue,"parValue1+++")
                if not notActivedCrownId then
                    if crown.state == CrownManager.crownState_notActive then 
                        parValue = CrownManager.getCrownResonanceValue(averageResonance, parValue, crown, pageIdxNum)
                    end
                else
                    if crown.crownId ~= toBeActivedCrownId then 
                        parValue = CrownManager.getCrownResonanceValue(averageResonance, parValue, crown, pageIdxNum)
                    end
                end
                tmpNewValues[k] = parValue
                tblAllDesValueTails[tblDes[k]]=strTail
            end

            for k,des in pairs(tblDes) do 
                if tblAllDesValues[des] then 
                    tblAllDesValues[des] = tblAllDesValues[des] + tmpNewValues[k]
                else
                    tblAllDesValues[des] = tmpNewValues[k]
                end
            end
            -- dump(tblAllDesValues,"tblAllDesValues+++")
        end
    end
    return tblAllDesValues,tblAllDesValueTails 
end

function CrownManager.getIndexById( crownId )
    for i=1, #CrownManager.crown_list do
        if tonumber(crownId) == tonumber(CrownManager.crown_list[i].crownId) then 
            return i
        end
    end
    return 1
end

function CrownManager.getEffectValueByNum(num)
    if CrownManager.switch == false then
        return 0
    end
    if CrownManager.effects == nil then 
        return 0 
    end
    if CrownManager.effects[tostring(num)] ~= nil then 
        -- MyPrint("CrownManager.getEffectValueByNum", num, tonumber(CrownManager.effects[tostring(num)]))
        return tonumber(CrownManager.effects[tostring(num)])
    end
    return 0
end

function CrownManager.makeEffectMsgNode(dialogs, values, idx)
    local crownResonanceOpen = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance")
    local averageResonance = CrownManager.getAverageResonance()

    local tbl1 = string.split(dialogs, "|")
    local tbl2 = string.split(values, "|")
    local node = cc.Node:create()
    if #tbl1 ~= #tbl2 then
        return node
    end
    local curY = 0
    for i=1,#tbl1 do
        local msg1 = cc.Label:createWithSystemFont(getLang(tbl1[i]), "Helvetica", 18, cc.size(0,0))
        msg1:setColor(cc.c3b(147, 147, 147))
        msg1:setAnchorPoint(cc.p(0, 0))
        msg1:setDimensions(300, 0)
        msg1:setPosition(ccp(50, curY))
        node:addChild(msg1)

        local msg2 = cc.Label:createWithSystemFont(tbl2[i], "Helvetica", 18, cc.size(0,0))
        msg2:setColor(cc.c3b(124, 187, 148))
        msg2:setAnchorPoint(cc.p(1, 0))
        msg2:setDimensions(0, 0)
        msg2:setPosition(ccp(500, curY))
        
        node:addChild(msg2)
        if idx ~= nil then 
            if tonumber(CrownManager.crown_list[idx].state) == 0 then

                local q = string.find(tostring(tbl2[i]), "%%")
                local parValue = 0
                if q == string.len(tbl2[i]) then
                    local strValue = string.sub(tbl2[i], 1,string.len(tbl2[i])-1)
                    parValue = tonumber(strValue)
                else
                    parValue = tonumber(tbl2[i])
                end

                local tempValue = 0
                if crownResonanceOpen then
                    tempValue = parValue * averageResonance / 100
                else
                    tempValue = parValue * tonumber(CrownManager.crown_list[idx].assist_pre) / 10000
                end
                local reduceValue = string.format("%.1f", tempValue)
                -- setLabelReduce(msg2, 1, reduceValue, 1)
                local subMsgValue = tostring(reduceValue)
                if q then
                    subMsgValue = subMsgValue.."%"
                end

                local line = CCLoadSprite:call("createSprite","Recharge_cha1.png")
                line:setScaleX(msg2:getContentSize().width/line:getContentSize().width);
                line:setAnchorPoint(cc.p(1, 0))
                line:setPosition(ccp(500, curY+5));
                node:addChild(line)

                local msg3 = cc.Label:createWithSystemFont(subMsgValue, "Helvetica", 18, cc.size(0,0))
                msg3:setColor(cc.c3b(0, 255, 0))
                msg3:setAnchorPoint(cc.p(0, 0))
                msg3:setDimensions(0, 0)
                msg3:setPosition(ccp(530, curY))
                node:addChild(msg3)
            end
        end
        curY = curY+msg1:getContentSize().height
    end
    node:setContentSize(cc.size(500, curY+10))
    return node
end

function CrownManager.makeEffectMsgNodeSkill(dialogs, values, idx)
    local crownResonanceOpen = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance")
    local averageResonance = CrownManager.getAverageResonance()
    local tbl1 = string.split(dialogs, "|")
    local tbl2 = string.split(values, "|")
    local node = cc.Node:create()
    if #tbl1 ~= #tbl2 then
        return node
    end
    local curY = 0
    for i=1,#tbl1 do
        local msg1 = cc.Label:createWithSystemFont(getLang(tbl1[i]), "Helvetica", 18, cc.size(0,0))
        msg1:setColor(cc.c3b(147, 147, 147))
        msg1:setAnchorPoint(cc.p(0, 0))
        msg1:setDimensions(300, 0)
        msg1:setPosition(ccp(50, curY))
        node:addChild(msg1)

        local msg2 = cc.Label:createWithSystemFont("+"..tbl2[i], "Helvetica", 18, cc.size(0,0))
        msg2:setColor(cc.c3b(124, 187, 148))
        msg2:setAnchorPoint(cc.p(1, 0))
        msg2:setDimensions(0, 0)
        msg2:setPosition(ccp(500, curY))
        
        node:addChild(msg2)
        if idx ~= nil then 
            if tonumber(CrownManager.crown_list[idx].state) == 0 then

                local q = string.find(tostring(tbl2[i]), "%%")
                local parValue = 0
                if q == string.len(tbl2[i]) then
                    local strValue = string.sub(tbl2[i], 1,string.len(tbl2[i])-1)
                    parValue = tonumber(strValue)
                else
                    parValue = tonumber(tbl2[i])
                end

                local tempValue = 0
                if crownResonanceOpen then
                    tempValue = parValue * averageResonance / 100
                else
                    tempValue = parValue * tonumber(CrownManager.crown_list[idx].assist_pre) / 10000
                end
                local reduceValue = string.format("%.1f", tempValue)
                -- setLabelReduce(msg2, 1, reduceValue, 1)
                local subMsgValue = tostring(reduceValue)
                if q then
                    subMsgValue = subMsgValue.."%"
                end

                local line = CCLoadSprite:call("createSprite","Recharge_cha1.png")
                line:setScaleX(msg2:getContentSize().width/line:getContentSize().width);
                line:setAnchorPoint(cc.p(1, 0))
                line:setPosition(ccp(500, curY+5));
                node:addChild(line)

                local msg3 = cc.Label:createWithSystemFont(subMsgValue, "Helvetica", 18, cc.size(0,0))
                msg3:setColor(cc.c3b(0, 255, 0))
                msg3:setAnchorPoint(cc.p(0, 0))
                msg3:setDimensions(0, 0)
                msg3:setPosition(ccp(530, curY))
                node:addChild(msg3)
            end
        end
        curY = curY+msg1:getContentSize().height
    end
    node:setContentSize(cc.size(500, curY+10))
    return node
end

--  "makeEffectMsgNodeEx+++1" = "113808|113811|113814|113817|113827|113828
--  "makeEffectMsgNodeEx+++2" = "5.0%|4.5%|5.0%|4.5%|1.2%|1.2%"
--  "makeEffectMsgNodeEx+++3" = 1
--  "makeEffectMsgNodeEx+++4" = {
--      "endDes"   = "113811|113817"
--      "endVal"   = "4.5%|4.5%"
--      "isEmpty"  = false
--      "strValue" = "5.0%|5.0%"
--  }
function CrownManager.makeEffectMsgNodeEx(dialogs, values, idx,tblNextLvParams, pageIdxNum)
    local listData = CrownManager.crown_list
    if CrownManager.isOpenDominion() then
        listData = CrownManager.getCrownListByDominionIdx(pageIdxNum)
    end
    -- local crownResonanceOpen = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance")
    local averageResonance = CrownManager.getAverageResonance(pageIdxNum)
    -- dump(dialogs, "makeEffectMsgNodeEx+++1")
    -- dump(values, "makeEffectMsgNodeEx+++2")
    -- dump(idx, "makeEffectMsgNodeEx+++3")
    -- dump(tblNextLvParams, "makeEffectMsgNodeEx+++4")
    CrownManager.tblUpNodes = {}
    local tbl1 = string.split(dialogs, "|")
    local tbl2 = string.split(values, "|")
    local node = cc.Node:create()
    if #tbl1 ~= #tbl2 then
        return node
    end

    local function hasItemName( itemNameId )
        for k,v in pairs(tbl1) do 
            if v == itemNameId then 
                return true
            end
        end
        return false
    end 

    local tblUpValues = {}
    if tblNextLvParams and tblNextLvParams.isEmpty == false then 
        -- dump("not isEmpty+++")
        local tbl11 = string.split(tblNextLvParams.endDes,"|")
        local tbl22 = string.split(tblNextLvParams.endVal,"|")
        local tbl33 = string.split(tblNextLvParams.strValue,"|")
        if #tbl11 == #tbl22 and #tbl11 == #tbl33 then 
            for i,v in pairs(tbl11) do 
                MyPrint("tbl11++", i, v, tbl11[i], tbl22[i], tbl33[i])
                local hasPercent = false
                local q = string.find(tostring(tbl22[i]), "%%")
                local fromValue = 0
                if q == string.len(tbl22[i]) then
                    hasPercent = true
                    local strValue = string.sub(tbl22[i], 1, string.len(tbl22[i])-1)
                    fromValue = tonumber(strValue)
                else
                    fromValue = tonumber(tbl22[i])
                end

                local q = string.find(tostring(tbl33[i]), "%%")
                local toValue = 0
                if q == string.len(tbl33[i]) then
                    local strValue = string.sub(tbl33[i], 1, string.len(tbl33[i])-1)
                    toValue = tonumber(strValue)
                else
                    toValue = tonumber(tbl33[i])
                end
                local upVal = toValue-fromValue
                local q = string.find(tostring(upVal), "%.")
                if q then
                    upVal=math.floor(upVal * 100 + 0.5) / 100
                end
                if upVal~=0 then
                    if hasPercent then 
                        upVal = "+"..upVal.."%"
                    end
                    tblUpValues[v]={upVal}
                end
               
                if not hasItemName(v) then --是一个新属性
                    local newVal = "0"
                    if hasPercent then 
                        newVal = newVal.."%"
                    end
                    tbl1[#tbl1+1] = v
                    tbl2[#tbl2+1] = newVal
                    MyPrint("add new value+++", v, newVal)
                end
            end
        end
    end
    -- dump(tblUpValues,"tblUpValues+++")
    local tblDescValueTbl = CrownManager.sortTblAllDesValues(pageIdxNum,tbl1, tbl2)
    local curY = 0
    for i=1,#tblDescValueTbl do
        local v = tblDescValueTbl[i]
        local msg1 = cc.Label:createWithSystemFont(getLang(v.desc), "Helvetica", 18, cc.size(0,0)) --属性名称
        msg1:setColor(cc.c3b(147, 147, 147))
        msg1:setAnchorPoint(cc.p(0, 0))
        msg1:setDimensions(290, 0)
        msg1:setPosition(ccp(20, curY))
        node:addChild(msg1)

        local descValue = v.value
        local msg2 = cc.Label:createWithSystemFont(descValue, "Helvetica", 18, cc.size(0,0)) --激活时获得的属性值
        msg2:setColor(cc.c3b(151,132,97))
        msg2:setAnchorPoint(cc.p(1, 0))
        msg2:setDimensions(0, 0)
        msg2:setPosition(ccp(390, curY))
        node:addChild(msg2)
        local isCrownActive = true
        if idx ~= nil then 
            if tonumber(listData[idx].state) == 0 then
                isCrownActive = false
                local q = string.find(tostring(descValue), "%%")
                local parValue = 0
                if q == string.len(descValue) then
                    local strValue = string.sub(descValue, 1,string.len(descValue)-1)
                    parValue = tonumber(strValue)
                else
                    parValue = tonumber(descValue)
                end

                local tempValue = 0
                tempValue = CrownManager.getCrownResonanceValue(averageResonance, parValue, listData, pageIdxNum)
                   

                local reduceValue = string.format("%.1f", tempValue)
                local subMsgValue = tostring(reduceValue)
                if q then
                    subMsgValue = subMsgValue.."%"
                end
                msg2:setString(subMsgValue) --未激活时获得的属性

                local msg3 = cc.Label:createWithSystemFont("("..descValue..")", "Helvetica", 18, cc.size(0,0)) --激活时获得的属性
                msg3:setColor(cc.c3b(147, 147, 147))
                msg3:setAnchorPoint(cc.p(0, 0))
                msg3:setDimensions(0, 0)
                msg3:setPosition(ccp(400, curY))
                node:addChild(msg3)
            end
        end
        local itemName = v.desc
        if tblUpValues[tostring(itemName)] then --up属性
            local k = tblUpValues[tostring(itemName)][1]
            if type(k) == "number" then
                k = string.format("%.2f", k)
            end
            local msg4 = cc.Label:createWithSystemFont(k, "Helvetica", 18, cc.size(0,0))
            msg4:setColor(cc.c3b(124, 187, 148))
            msg4:setAnchorPoint(cc.p(1, 0))
            msg4:setDimensions(0, 0)
            msg4:setPosition(ccp(570, curY))
            node:addChild(msg4)

            local new_crown_up = CCLoadSprite:call("createSprite","new_crown_up.png")
            new_crown_up:setAnchorPoint(cc.p(1, 0))
            new_crown_up:setPosition(ccp(600, curY));
            node:addChild(new_crown_up)

            local upMainNode = cc.Node:create()
            local upPosY = CrownManager.isOpenDominion() and (curY+10) or curY
            upMainNode:setPosition(ccp(320, upPosY));
            node:addChild(upMainNode)
            CrownManager.tblUpNodes[#CrownManager.tblUpNodes+1] = upMainNode
        end
        curY = curY+msg1:getContentSize().height+20
    end
    node:setContentSize(cc.size(600, curY+10))
    return node
end

function CrownManager.makeChangeEffectMsgNode(dialogs, values1, values2)
    local tbl1 = string.split(dialogs, "|")
    local tbl2 = string.split(values1, "|")
    local tbl3 = string.split(values2, "|")
    local node = cc.Node:create()
    if #tbl1 ~= #tbl2 and #tbl1 ~= #tbl3 then
        return node
    end
    local curY = 0
    for i=1,#tbl1 do
        local msg1 = cc.Label:createWithSystemFont(getLang(tbl1[i]), "Helvetica", 18, cc.size(0,0))
        msg1:setColor(cc.c3b(147, 147, 147))
        msg1:setAnchorPoint(cc.p(0, 0))
        msg1:setDimensions(300, 0)
        msg1:setPosition(ccp(50, curY))
        node:addChild(msg1)

        local msg2 = cc.Label:createWithSystemFont(tbl2[i].." → "..tbl3[i], "Helvetica", 18, cc.size(0,0))
        msg2:setColor(cc.c3b(124, 187, 148))
        msg2:setAnchorPoint(cc.p(1, 0))
        msg2:setDimensions(0, 0)
        msg2:setPosition(ccp(560, curY))
        node:addChild(msg2)
        curY = curY+msg1:getContentSize().height
    end
    node:setContentSize(cc.size(500, curY+10))
    return node
end


function CrownManager.addPropTitleNode(propTitle, curY)
    local node = cc.Node:create()
    local title1 = cc.Label:createWithSystemFont(getLang(propTitle), "Helvetica", 20, cc.size(0,0))
    title1:setColor(cc.c3b(236, 220, 170))
    title1:setAnchorPoint(cc.p(20, 0))
    title1:setPosition(ccp(0, curY))
    node:addChild(title1)
    node:setContentSize(cc.size(500, curY+30))
    return node
end

-- 相同属性处理
function CrownManager.delSameBufDesc(desc, values, desc2, values2)
    local effectDesc = desc
    local effectValues = values
    if effectDesc ~="" and desc2 ~= "" then
        local function hasItemName( descTbl, itemNameId )
            for k,v in pairs(descTbl) do 
                if v == itemNameId then 
                    return k
                end
            end
            return -1
        end 
        local function getVal(val)
            local q = string.find(tostring(val), "%%")
            local parValue = 0
            local strTail = ""
            if q == string.len(val) then
                local strValue = string.sub(val, 1,string.len(val)-1)
                parValue = tonumber(strValue)
                strTail = "%"
            else
                parValue = tonumber(val)
            end
            -- Dprint('delSameBufDesc parValue:', parValue, "strTail:", strTail)
            return parValue, strTail
        end 

        local effectDescTbl1 = string.split(effectDesc, "|")
        local effectValuesTbl1 = string.split(effectValues, "|")
        local classDescTbl2 = string.split(desc2, "|")
        local classValuesTbl2 = string.split(values2, "|")
        if #classDescTbl2 == #classValuesTbl2 then
            for i,v in pairs(classDescTbl2) do 
                local hasIdx = hasItemName(effectDescTbl1, v)
                if hasIdx == -1 then --是一个新属性
                    effectDescTbl1[#effectDescTbl1+1] = v
                    effectValuesTbl1[#effectValuesTbl1+1] = classValuesTbl2[i]
                    -- MyPrint("delSameBufDesc add new value+++", v, classValuesTbl2[i])
                else
                    local val1,strTail1 =  getVal(effectValuesTbl1[hasIdx])
                    local val2,strTail2 =  getVal(classValuesTbl2[i])
                    if strTail1 == strTail2 then
                        local val = val1 + val2
                        effectValuesTbl1[hasIdx] = val .. strTail1
                    else
                        effectDescTbl1[#effectDescTbl1+1] = v
                        effectValuesTbl1[#effectValuesTbl1+1] = classValuesTbl2[i]
                    end
                end
            end
        end
        effectDesc = table.concat(effectDescTbl1, "|")
        effectValues = table.concat(effectValuesTbl1, "|")
    end
    return effectDesc, effectValues
end

function CrownManager.sortTblAllDesValues(pageIdxNum, tblData, valueTblData)
    local temp = { }
    if not table.isNilOrEmpty(valueTblData) then
        for i,v in pairs(tblData) do
            table.insert(temp,{desc= v, value=valueTblData[i]})
        end
    else
        for i,v in pairs(tblData) do
            table.insert(temp,{desc= i, value=v})
        end
    end
    if CrownManager.isOpenDominion() and tonumber(pageIdxNum) > 1 then
        table.sort(temp,function(a,b)
            return tonumber(a.desc) > tonumber(b.desc)
        end)
    end
    return temp
end

function CrownManager.purge()
    CrownManager.effects = {}
    CrownManager.classConfig = nil
    CrownManager.dominionConfig = nil
    CrownManager.crown_list = {}
    CrownManager.domini_list = {}
end


function CrownManager.getCrownArray(  )
    return CrownManager.crown_list
end


function CrownManager.equipCrown( crownId )
    local cmd = equipCrownCommand:create( crownId)
    cmd:send()
end

function CrownManager.getLeftIdx( index )
    if CrownManager.crown_list[index-1] ~= nil then 
        return index-1
    end
    return #CrownManager.crown_list
end

function CrownManager.getRightIdx( index )
    if CrownManager.crown_list[index+1] ~= nil then 
        return index+1
    end
    return 1
end

function CrownManager.getCrownNameByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.name
        end
    end
    return ""
end
function CrownManager.getCrownDescByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.desc
        end
    end
    return ""
end

function CrownManager.getCrownValueByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.value
        end
    end
    return ""
end

function CrownManager.getCrownDesc(class, subClass, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) and v.subclass == tostring(subClass) then
            return v.desc
        end
    end
    return ""
end

function CrownManager.getCrownValue(class, subClass, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) and v.subclass == tostring(subClass) then
            return v.value
        end
    end
    return ""
end

--class:阶级
--subClass:品阶
function CrownManager.getCrownGoods(class, subClass, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) and v.subclass == tostring(subClass) then
            return v.goods
        end
    end
    return ""
end

function CrownManager.getCrownGoodsByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.goods
        end
    end
    return ""
end
function CrownManager.getCrownUpperLimitByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.upper_limit
        end
    end
    return ""
end
function CrownManager.getCrownLowerLimitByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.lower_limit
        end
    end
    return ""
end
function CrownManager.getCrownLuckyValueByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.lucky_value
        end
    end
    return ""
end
function CrownManager.getCrownSuccessRateByClassAndId(class, crownId)
    for k,v in pairs(CrownManager.classConfig) do
        if v.class == tostring(class) and v.crown_id == tostring(crownId) then
            return v.success_rate
        end
    end
    return ""
end

-------------------------- 神域 --------------------------
-- 神域数据
function CrownManager.initDominionList(dominiList) 
    local tbl = arrayToLuaTable(dominiList)
    local temp = {}
    for k,v in pairs(tbl) do
        local cfg = CrownManager.dominionConfig[v.dominionId]
        if not table.isNilOrEmpty(cfg) then
            v.dominionCfg = cfg
            v.index = cfg.index
            temp[tonumber(cfg.index)] = v
        end
    end
    CrownManager.domini_list = temp
    -- dump(CrownManager.domini_list, "CrownManager.initDominionList domini_list")
end

-- 更新神域
function CrownManager.updateDominionData(data) 
    -- dump(CrownManager.domini_list,"CrownManager.domini_list=====0")
    local updDominion = function(cData)
        for k,v in pairs(CrownManager.domini_list) do
            if v.dominionId == cData.dominionId then
                v.state = cData.state
            end
        end
    end

    if data.state then
        updDominion(data)
    end
   
    if data.domini_list then
        for i=1, #data.domini_list do
            updDominion(data.domini_list[i])
        end
    end

    if not table.isNilOrEmpty(data.unlockCrown) then
        for _,v in pairs(data.unlockCrown) do 
            CrownManager.updateData(v)
        end
    end
    -- dump(CrownManager.domini_list,"CrownManager.domini_list=====1")
end


-- usedForType 1入口即领主页; 2神器页; 3神器详情
-- pageIndex 神域页
function CrownManager.getCrownSamllCellData2023(usedForType, pageIdxNum)
    if not pageIdxNum then
        pageIdxNum = 1
    end
    Dprint("getCrownSamllCellData pageIdxNum:" , pageIdxNum, "usedForType:", usedForType)
    local tbl = {}
    local tblState = {["0"]=getLang("5600222"),["1"]=getLang("5600221"),["2"]=getLang("5600250")}
    local averageResonance = CrownManager.getAverageResonance(pageIdxNum)
    local idx = 1
    for k,v in pairs(CrownManager.crown_list) do 
        if usedForType == 1 or ((usedForType == 2 or usedForType == 3) and v.dominionIndex == tostring(pageIdxNum)) then
            local data = {}
            data.class = v.class
            data.index = idx
            data.listIndex = k
            data.usedForType = usedForType 
            data.crownId = v.crown_id
            data.orgState = v.state --原始状态码 0未激活，1激活中，2未获得
            data.crownSmallPic = CrownManager.getCrownSmallPic(v.crown_id)
            data.crownName =  getLang(CrownManager.getCrownNameByClassAndId(v.class, v.crown_id, v.subClass))
            data.crowState = tblState[v.state] 
            local dominionData = CrownManager.domini_list[tonumber(pageIdxNum)]
            local dominionState = dominionData.state
            if v.state == CrownManager.crownState_active then 
                data.crowStatePercent = "100%"
                data.resonanceStr = "100%"
            elseif v.state == CrownManager.crownState_notHave then
                data.crowStatePercent = "0%"
                data.resonanceStr = "0%"
            else
                local activeRateNum = tonumber(dominionData.dominionCfg.main_dominion)
                if dominionState ~= CrownManager.DominionType.MAIN then
                    activeRateNum = tonumber(dominionData.dominionCfg.vice_dominion)
                end
                data.crowStatePercent = ((tonumber(v.assist_pre) / 100) * (activeRateNum/100)).."%"
                if v.resonance then
                    data.resonanceStr = string.format("%.2f%%", atoi(averageResonance * (activeRateNum/100)))
                end
            end
            tbl[idx] = data
            idx = idx + 1
        end
    end
    return tbl
end 

-- 获取满级属性
function CrownManager.getTotalEffectMax(notActivedCrownId,toBeActivedCrownId, pageIdxNum)
    local averageResonance = CrownManager.getAverageResonance()--mark
    local tblAllDesValues = {}
    local tblAllDesValueTails = {}
    local listData = CrownManager.crown_list
    if CrownManager.isOpenDominion() then
        if not pageIdxNum then
            pageIdxNum = 1
        end
        listData = CrownManager.getCrownListByDominionIdx(pageIdxNum)
    end
   
    for k, crown in pairs(listData) do
        local tblDesMax = {}
        local tblValuesMax = {}

        local max_class = CCCommonUtilsForLua:getPropById(crown.crownId, "max_class")
        local max_desc = CCCommonUtilsForLua:getPropById(max_class, "desc")
        local max_value = CCCommonUtilsForLua:getPropById(max_class, "value")
        local maxDesc = crown.maxLvDesc
        local maxValues = crown.maxLvValue
        if max_desc and max_desc ~= "" then
            maxDesc = maxDesc.."|"..max_desc
        end
        if max_value and max_value ~= "" then
            maxValues = maxValues.."|"..max_value
        end

        if maxDesc and maxDesc ~= "" and maxValues and maxValues ~= "" then
            tblDesMax = string.split(maxDesc, "|")
            tblValuesMax = string.split(maxValues, "|")
        end 
        if #tblDesMax == #tblValuesMax then 
            local tmpNewValues = {}
            for k,val in pairs(tblValuesMax) do --去掉%
                local q = string.find(val, "%%")
                local parValue = 0
                local strTail = ""
                if q == string.len(val) then
                    local strValue = string.sub(val, 1,string.len(val)-1)
                    parValue = tonumber(strValue)
                    strTail = "%"
                else
                    parValue = tonumber(val)
                end
                -- dump(parValue,"parValue1+++")
                if not notActivedCrownId then
                    if crown.state == CrownManager.crownState_notActive then 
                        parValue = CrownManager.getCrownResonanceValue(averageResonance, parValue, crown, pageIdxNum)
                    end
                else
                    if crown.crownId ~= toBeActivedCrownId then
                        parValue = CrownManager.getCrownResonanceValue(averageResonance, parValue, crown, pageIdxNum)
                    end
                end
                tmpNewValues[k] = parValue
                tblAllDesValueTails[tblDesMax[k]]=strTail
            end

            for k,des in pairs(tblDesMax) do 
                if tblAllDesValues[des] then 
                    tblAllDesValues[des] = tblAllDesValues[des] + tmpNewValues[k]
                else
                    tblAllDesValues[des] = tmpNewValues[k]
                end
            end
            -- dump(tblAllDesValues,"tblAllDesValues+++")
        end
    end
    return tblAllDesValues,tblAllDesValueTails 
end

-- 获取共鸣值
function CrownManager.getCrownResonanceValue(averageResonance, parValue, crown, pageIdxNum)
    local crownResonanceOpen = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance")
    -- local averageResonance = CrownManager.getAverageResonance(pageIdxNum)
    if crownResonanceOpen then
        if CrownManager.isOpenDominion() then
            local dominionCfg = CrownManager.dominionIndexMap[tostring(pageIdxNum)]
            local state = CrownManager.getDominionState(dominionCfg.id)
            local activeRateNum = state == CrownManager.DominionType.UNLOCK and tonumber(dominionCfg.vice_dominion) or tonumber(dominionCfg.main_dominion) 
            parValue = parValue * (averageResonance * (activeRateNum/100)) / 100
        else
            parValue = parValue * averageResonance / 100
        end
    else
        parValue = parValue * tonumber(crown.assist_pre) / 10000
    end
    return parValue
end

-- 获取神域最大页数
function CrownManager.getDominionMaxPage()
    if CrownManager.dominionMaxPage then
        return CrownManager.dominionMaxPage
    end
    local maxIndex = 1
    for k,v in pairs(CrownManager.dominionConfig) do
        if tonumber(v.index) > maxIndex then
            maxIndex = tonumber(v.index)
        end
    end
    CrownManager.dominionMaxPage = maxIndex
    -- Dprint('getDominionMaxPage:', maxIndex)
    return maxIndex
end

function CrownManager.getSortDominionList()
    local tbl = {}
    for k,v in pairs(CrownManager.domini_list) do
        tbl[k] = v
    end
    table.sort(tbl, function (a, b)
        return tonumber(a.state) > tonumber(b.state)
    end)
    return tbl
end

-- 获取其他神域
function CrownManager.getOtherDominionId(dominionId)
    if string.isNilOrEmpty(dominionId) or  table.isNilOrEmpty(CrownManager.domini_list) then return end
    local tbl = {}
    for k,v in pairs(CrownManager.domini_list) do
        if v.dominionId ~= dominionId then
            tbl[k] = v
        end
    end
    table.sort(tbl, function (a, b)
        return tonumber(a.state) > tonumber(b.state)
    end)
    -- dump(tbl, " getOtherDominionId tbl")
    local otherDominions = {}
    for k,v in pairs(tbl) do
        if tonumber(v.state) > 0 then
            table.insert(otherDominions, v)
        end
    end
    return otherDominions
end

-- 获取神域状态
function CrownManager.getDominionState(dominionId)
    if string.isNilOrEmpty(dominionId) or table.isNilOrEmpty(CrownManager.domini_list) then return end
    for k,v in pairs(CrownManager.domini_list) do
        if v.dominionId == dominionId then
            return v.state
        end
    end
    return nil
end

function CrownManager.getDominiStateByCrownId(crownId) 
    local v = CrownManager.getDominionDataByCrownId(crownId)
    if v and CrownManager.domini_list[tonumber(v.index)] then
        return CrownManager.domini_list[tonumber(v.index)].state
    end
    return
end

function CrownManager.getDominionDataByCrownId(crownId) 
    for k,v in pairs(CrownManager.dominionConfig) do
        local crownIds = v.crown_id
        local crownIdTbl = string.split(crownIds , "|")
        for _,value in pairs(crownIdTbl) do
            if crownId == value then
                return v
            end
        end
    end
    return 
end

-- 检查是否已有主神域
function CrownManager.checkHasDominion() 
    if table.isNilOrEmpty(CrownManager.domini_list) then return false end
    for k,v in pairs(CrownManager.domini_list) do
        if v.state == CrownManager.DominionType.MAIN then
            return true
        end
    end
    return false
end

-- 获取神域页神器信息通过页数
function CrownManager.getCrownListByDominionIdx(dominionIdx)
    local tbl = {}
    local idx = 1
    for k,v in pairs(CrownManager.crown_list) do 
        if v.dominionIndex == tostring(dominionIdx) then
            tbl[idx] = v
            idx = idx + 1
        end
    end
    -- Dprint('dominionIdx:', dominionIdx)
    -- dump(tbl, ' getCrownListByDominionIdx')
    return tbl
end

-- 获取神域状态图
function CrownManager.getDominionStatePic(state)
    if state == CrownManager.DominionType.MAIN then
        return 'ICF_shenqi_guangqiu3.png' 
    else
        return 'ICF_shenqi_guangqiu.png'
    end
end

-- 添加神器ani
function CrownManager.addCrownEff(aniName, aniPNode)
    if string.isNilOrEmpty(aniName) or not aniPNode then return end
    aniPNode:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "imperial_crown_face_" .. aniName .. ".json" --zsy_zhuangshi
    local atlas = rootPath .. "sk_imperial_crown_face_" .. aniName .. ".atlas" --zsy_zhuangshi
    local animationObj = nil
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        animationObj = IFSkeletonAnimation:call("create", json, atlas)		
        -- animationObj:setAnimation(0, "animation", true)
        aniPNode:addChild(animationObj)
    end	
    return animationObj
end

function CrownManager.isOpenDominion()
    local state = CCCommonUtilsForLua:isFunOpenByKey("dominion") and CrownManager.domini_list ~= nil
    return state
end
-------------------------- 神域 --------------------------

return CrownManager
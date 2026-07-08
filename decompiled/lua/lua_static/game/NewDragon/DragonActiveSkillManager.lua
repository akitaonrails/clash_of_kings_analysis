local DragonConfig = require('game.NewDragon.DragonConfig')

-- 龙的天赋技能管理器 暂时只管理
DragonActiveSkillManager = class("DragonActiveSkillManager")
-- xml基类
DragonSkillInfoBase = class("DragonSkillInfoBase")
-- 天赋主动技能
DragonActiveSkillInfo = class("DragonActiveSkillInfo", DragonSkillInfoBase)

-- 请求数据
DragonActiveSkillDataCmd = class("DragonActiveSkillDataCmd", LuaCommandBase)
-- 解锁
DragonActiveSkillUnlockCmd = class("DragonActiveSkillUnlockCmd", LuaCommandBase)
-- 升级
DragonActiveSkillAddExpCmd = class("DragonActiveSkillAddExpCmd", LuaCommandBase)
-- 使用
DragonActiveSkillUseCmd = class("DragonActiveSkillUseCmd", LuaCommandBase)

function DragonSkillInfoBase:ctor( id )
    -- body
    self.id = id

end

-- 返回string
function DragonSkillInfoBase:getId(  )
    -- body
    return self.id
end

function DragonSkillInfoBase:getName(  )
    -- body
    return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "name"))
end

function DragonSkillInfoBase:getInitLevel(  )
    local str = CCCommonUtilsForLua:call("getPropById", self.id, "init_lv")
    if str == "" then
        return 1
    end
    return math.tonumber(str)
end

function DragonSkillInfoBase:getValueByLevel( level )
    -- body
    local initLevel = self:getInitLevel()
    local baseNum = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "desc_num"))
    local addNum = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "desc_num_add"))
    return baseNum + addNum * math.max(0, level - initLevel)
end

function DragonSkillInfoBase:getDescriptionByLevel( level )
    return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "desc"), tostring(self:getValueByLevel(level)))
end

function DragonSkillInfoBase:getDetailByLevel( level )
    -- body
    return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "detail"), tostring(self:getValueByLevel(level)))
end

function DragonSkillInfoBase:getPic(  )
    -- body
    return CCCommonUtilsForLua:call("getPropById", self.id, "icon") .. ".png"
end

-- //技能类型 1为被动技能 属性加成 2为战斗技能 出战有效
function DragonSkillInfoBase:getType(  )
    -- body
    return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "type"))
end

function DragonSkillInfoBase:getMaxLv(  )
    -- body
    return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "maxlv"))
end

function DragonSkillInfoBase:getQuality(  )
    -- body
    return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "quality"))
end

function DragonSkillInfoBase:getDragonId(  )
    -- body
    return CCCommonUtilsForLua:call("getPropById", self.id, "born_dragon")
end

function DragonSkillInfoBase:getCommonSkill()
    local config = CCCommonUtilsForLua:call("getPropById", self.id, "commonSkill")
    local group = string.split(config, "|")
    local datas = {}
    for i, str in pairs(group) do
        local dragonIdSkillId = string.split(str, ";")
        table.insert(datas, dragonIdSkillId)
    end
    return datas
end

function DragonActiveSkillInfo:ctor( id )
    self.super.ctor(self, id)
    self.isUnLocked = false
    self.cdEndTime = 0
    self.actEndTime = 0
    self.curExp = 0
    self.stat = 0
    self.level = 1
    self.base_add = nil
    self.skillType = math.tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", id, "type")) or 0
    -- 是否是主动技能
    self.isManual = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", id, "isactive")) or 0
    -- 是否是升阶技能
    self.isUpgrade = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", id, "isupgrade")) or 0
end

function DragonActiveSkillInfo:getCurExp(  )
    -- body
    return self.curExp
end

function DragonActiveSkillInfo:getLevel(  )
    -- body
    if self:getIsUnLocked() == false then
        return self:getInitLevel()
    end
    return self.level
end

function DragonActiveSkillInfo:getNextLevelNeedExp(  )
    -- body
    MyPrint("DragonActiveSkillInfo:getNextLevelNeedExp")
    local expTable = DragonActiveSkillManager.getInstance():getExpTable()
    if nil == expTable then
        return 0
    end
    for k,v in pairs(expTable) do
        if v.quality == tostring(self:getQuality()) and v.level == tostring(self:getLevel()) then
            MyPrint("return >> ", math.tonumber(v.exp))
            return math.tonumber(v.exp)
        end
    end
    return 0
end

function DragonActiveSkillInfo:getIsUnLocked(  )
    return self.isUnLocked
end

function DragonActiveSkillInfo:updateFromServer( dict )
    -- body
    -- MyPrint("updateFromServer ", self.id)
    if nil == dict then
        return
    end
    self.isUnLocked = true
    self.actEndTime = dict:valueForKey("actTime"):doubleValue() / 1000
    self.cdEndTime = dict:valueForKey("endTime"):doubleValue() / 1000
    if self.cdEndTime > 3000000000 then
        self.cdEndTime = 0
    end
    if dict:objectForKey("stat") then
        self.stat = dict:valueForKey("stat"):intValue()
    end
    if dict:objectForKey("level") then
        self.level = dict:valueForKey("level"):intValue()
    end
    if dict:objectForKey("exp") then
        self.curExp = dict:valueForKey("exp"):intValue()
    end
    -- dump(self.stat,"hxq stat is")
    if self.stat == 3 then
        self.isUnLocked = false
    end
end

--【awen】更新状态
function DragonActiveSkillInfo:updateStateFromServer( data )
    Dprint('DragonActiveSkillInfo:updateStateFromServer')
    if data==nil then
        return
    end
    self.stat = tonumber(data.stat)
    if self.stat == 3 then
        self.isUnLocked = false
    end
end

function DragonActiveSkillInfo:getActEndTime(  )
    return self.actEndTime
end

function DragonActiveSkillInfo:isActive(  )
    if self.stat==2 then    --0:未使用 1: 特殊技能，比如决斗，单次CD时间内无敌，使用后进入此状态。当攻打玩家后才进入cd  2:冷却中
        return false
    end

    local now = GlobalData:call("getTimeStamp")
    if now < self.actEndTime then
        return true
    end
    return false
end

function DragonActiveSkillInfo:getUnLockItemIdAndCnt(  )
    -- body
    local talentskill_item_condition = CCCommonUtilsForLua:call("getPropById", self.id, "talentskill_item_condition")
    talentskill_item_condition = string.split(talentskill_item_condition, ";")
    if #talentskill_item_condition ~= 2 then
        return 0, 0
    end
    return math.tonumber(talentskill_item_condition[1]), math.tonumber(talentskill_item_condition[2])
end

function DragonActiveSkillInfo:getUnLockDragonLevel(  )
    return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "talentskill_level_condition"))
end

function DragonActiveSkillInfo:getUpLevelCostItemIds(  )
    talentskill_item_levelup = CCCommonUtilsForLua:call("getPropById", self.id, "talentskill_item_levelup")
    if talentskill_item_levelup == "" then
        return {}
    end
    talentskill_item_levelup = string.split(talentskill_item_levelup, ";")
    local ret = {}
    for i,v in ipairs(talentskill_item_levelup) do
        ret[#ret + 1] = math.tonumber(v)
    end
    return ret
end

function DragonActiveSkillInfo:getXMLCDTime(  )
    -- body
    return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "cd_times"))
end

function DragonActiveSkillInfo:getCDEndTime(  )
    -- body
    return self.cdEndTime
end

function DragonActiveSkillInfo:isInCD(  )
    -- body
    local now = GlobalData:call("getTimeStamp")
    MyPrint("self.cdEndTime now", self.cdEndTime, now)
    return self.cdEndTime > now
end

function DragonActiveSkillInfo:getDragonInfo(  )
    -- body
    return DragonController:call("getDragonInfoByDragonBaseId", self:getDragonId())
end

function DragonActiveSkillInfo:initBaseEffect(  )
    -- body
    if nil ~= self.baseEff then
        return
    end
    self.baseEff = {}
    if self:getType() ~= 12 then
        return
    end
    local base = CCCommonUtilsForLua:call("getPropById", self.id, "base")
    base = string.split(base, "|")
    for i,v in ipairs(base) do
        local vv = string.split(v, ";")
        if #vv == 2 then
            self.baseEff[tonumber(vv[1])] = tonumber(vv[2])
        end
    end
end

function DragonActiveSkillInfo:getAllEffectIds(  )
    -- body
    local ret = {}
    self:initBaseEffect()
    for k,v in pairs(self.baseEff) do
        ret[#ret + 1] = k
    end
    return ret
end

function DragonActiveSkillInfo:getBaseEffectValue( num )
    -- body
    self:initBaseEffect()
    return math.tonumber(self.baseEff[num])
end

function DragonActiveSkillInfo:getEffectValueByNum( num )
    -- MyPrint("DragonActiveSkillInfo:getEffectValueByNum ", num)
    if self:getIsUnLocked() == false then
        -- MyPrint("i am locked")
        return 0
    end
    if self:isActive() == false then
        -- MyPrint("i am not active")
        return 0
    end
    if nil == self.baseEff[num] then
        -- MyPrint("base eff not have ", num)
        return 0
    end
    if self.base_add == nil then
        self.base_add = 0
        local str = CCCommonUtilsForLua:call("getPropById", self.id, "base_add")
        if str ~= "" then
            str = string.split(str, "|")
            if #str > 0 then
                self.base_add = math.tonumber(str[1])
            end
        end
    end
    local ret = self:getBaseEffectValue(num) + self.base_add * (self:getLevel() - self:getInitLevel())
    -- MyPrint("ret ", ret)
    return ret
end

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- command
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------


function DragonActiveSkillUnlockCmd:ctor( skillId )
    -- body
    MyPrint("DragonActiveSkillUnlockCmd:ctor ", skillId)
    self.super.ctor(self, "dragonskill.unlock")
    self:putParam("skillId", CCString:create(tostring(skillId)))
    self:putParam("id", CCString:create(CCCommonUtilsForLua:call("getPropById", tostring(skillId), "born_dragon")))
end

function DragonActiveSkillUnlockCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragonskill.unlock" then
        return false
    end
    MyPrint("DragonActiveSkillUnlockCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        MyPrint("DragonActiveSkillUnlockCmd:handleReceive ... errorCode .. " .. errorCode)
        CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        return true
    end

    DragonActiveSkillManager.getInstance():endUnlockSkill(params)
    return true
end

function DragonActiveSkillAddExpCmd:ctor( skillId, itemId, num )
    -- body
    MyPrint("DragonActiveSkillAddExpCmd:ctor ", skillId, itemId, num)
    self.super.ctor(self, "dragonskill.eatitem")
    self:putParam("skillId", CCString:create(tostring(skillId)))
    self:putParam("id", CCString:create(CCCommonUtilsForLua:call("getPropById", tostring(skillId), "born_dragon")))
    self:putParam("itemId", CCString:create(tostring(itemId)))
    self:putParam("num", CCInteger:create(num))
    self.skillId = tostring(skillId)
end

function DragonActiveSkillAddExpCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragonskill.eatitem" then
        return false
    end
    MyPrint("DragonActiveSkillAddExpCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        MyPrint("DragonActiveSkillAddExpCmd:handleReceive ... errorCode .. " .. errorCode)
        CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        return true
    end
    params:setObject(CCString:create(self.skillId), "skillId")
    DragonActiveSkillManager.getInstance():endFeedItem(params)
    return true
end

function DragonActiveSkillUseCmd:ctor( skillId )
    MyPrint("DragonActiveSkillUseCmd:ctor ", skillId)
    self.super.ctor(self, "dragonskill.use")
    self:putParam("skillId", CCString:create(tostring(skillId)))
    self:putParam("id", CCString:create(CCCommonUtilsForLua:call("getPropById", tostring(skillId), "born_dragon")))
    
end

function DragonActiveSkillUseCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragonskill.use" then
        return false
    end
    MyPrint("DragonActiveSkillUseCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
	    -- local tbl = dictToLuaTable(params)
        -- dump(tbl)
        -- if tbl.errorSkillId ~= nil then 
        --     local skillId = tbl.errorSkillId
        --     local dragonName = ""
        --     local skillInfo = DragonActiveSkillManager.getInstance():getDataById(skillId)
		--     if nil ~= skillInfo then
		--     	local dragonInfo = skillInfo:getDragonInfo()
		--     	if nil ~= dragonInfo then
		--     		dragonName = getLang(dragonInfo:call("getName"))
		--     	end
		--     end

        --     CCCommonUtilsForLua:call("flyText", getLang(tbl.errorData, dragonName, skillInfo:getName()))
        -- else
        --     local errorCode = params:valueForKey("errorCode"):getCString()
        --     MyPrint("DragonActiveSkillUseCmd:handleReceive ... errorCode .. " .. errorCode)
        --     CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        -- end
        local errorCode = params:valueForKey("errorCode"):getCString()
        MyPrint("DragonActiveSkillUseCmd:handleReceive ... errorCode .. " .. errorCode)
        CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        return true
    end

    DragonActiveSkillManager.getInstance():endUseSkill(params)
    return true
end

function DragonActiveSkillDataCmd:ctor(  )
    -- body
    MyPrint("DragonActiveSkillDataCmd:ctor")
    self.super.ctor(self, "dragonskill.openUi")
end

function DragonActiveSkillDataCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragonskill.openUi" then
        return false
    end
    MyPrint("DragonActiveSkillDataCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        MyPrint("DragonActiveSkillDataCmd:handleReceive ... errorCode .. " .. errorCode)
        -- CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        return true
    end

    DragonActiveSkillManager.getInstance():endGetData(params)
    return true
end


-----------------------------------------------------------------------------------
-----------------------------DragonController------------------------------------
-----------------------------------------------------------------------------------

local __instance = nil

function DragonActiveSkillManager:ctor(  )
    -- body
    self.activeSkillData = {}
    self.activeSkillDataInit = false
    self.activeSkillServerCacheData = nil
    self.hasRequestData = false
    self.isRequestingData = false
    self.expTable = nil
    self.itemExpChange = {}
    self.effectMp = {}
end

function DragonActiveSkillManager.purge(  )
    if __instance then
        __instance:dtor()
    end
    __instance = nil
end

function DragonActiveSkillManager.getInstance(  )
    if nil == __instance then
        __instance = DragonActiveSkillManager.new()
    end
    return __instance
end

function DragonActiveSkillManager:getExpTable(  )
    -- bod
    MyPrint("DragonActiveSkillManager:getExpTable")
    if nil == self.expTable then
        self.expTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
    end
    self.expTable = self.expTable or {}
    return self.expTable
end

function DragonActiveSkillManager:dtor(  )
    -- body
    if nil ~= self.activeSkillServerCacheData then
        self.activeSkillServerCacheData:release()
        self.activeSkillServerCacheData = nil
    end
end

function DragonActiveSkillManager:getAllActiveIdsByDragonId( dragonId )
    -- body
    MyPrint("DragonActiveSkillManager:getAllActiveIdsByDragonId ", dragonId)
    if dragonId == "" or dragonId == nil then
        return {}
    end
    local ret = {}
    dragonId = tostring(dragonId)
    local data = self:getActiveSkillData()
    for k,info in pairs(data) do
        if info:getDragonId() == dragonId then
            ret[#ret + 1] = info:getId()
        end
    end
    return ret
end

function DragonActiveSkillManager:getDataById( id )
    -- body
    -- MyPrint("DragonActiveSkillManager:getDataById ", id)
    local data = self:getActiveSkillData()
    -- dump(data, "data")
    return data[tostring(id)]
end

function DragonActiveSkillManager:startRequestData(  )
    -- body
    MyPrint("DragonActiveSkillManager:startRequestData")
    if self.hasRequestData then
        return
    end
    self.hasRequestData = true
    self.isRequestingData = true
    local cmd = DragonActiveSkillDataCmd.new()
    cmd:send()
end

function DragonActiveSkillManager:endGetData( params )
    -- body
    MyPrint("DragonActiveSkillManager:endGetData")
    if nil == params then
        return
    end
    self.isRequestingData = false

    self.activeSkillServerCacheData = params:objectForKey("dragonTalentSkill")
    if self.activeSkillServerCacheData then
        MyPrint("self.activeSkillServerCacheData ok")
        self.activeSkillServerCacheData:retain()
    end
    local data = self:getActiveSkillData()

    for i,v in pairs(data) do
        if v.actEndTime > 0 then 
            local commonSkillData = v:getCommonSkill(i)
            for ci, cv in pairs(commonSkillData) do
                local commonSkillInfo = self:getDataById(cv[2])
                if commonSkillInfo ~= nil then
                    commonSkillInfo.cdEndTime = math.max(v.actEndTime, commonSkillInfo.cdEndTime)
                end
            end
        end
    end

    CCSafeNotificationCenter:call("postNotification", "msg_dragonactiveskill_data_back")
end

-- function DragonActiveSkillManager:getCommonSkill(id)
--     local config = CCCommonUtilsForLua:call("getPropById", id, "commonSkill")
--     local group = string.split(config, "|")
--     local datas = {}
--     for i, str in pairs(group) do
--         local dragonIdSkillId = string.split(str, ";")
--         table.insert(datas, dragonIdSkillId)
--     end
--     return datas
-- end

function DragonActiveSkillManager:initData( dataConfig )
    if nil == dataConfig then
        return
    end
    local dragon = dataConfig:objectForKey("dragon")
    if nil == dragon then
        return
    end
    MyPrint("DragonActiveSkillManager:initData 1111")
    local str = dragon:valueForKey("k3"):getCString()
    MyPrint("str ", str)
    local t = string.split(str, "|")
    for i,v in ipairs(t) do
        local tt = string.split(v, ";")
        if #tt == 3 then
            self.itemExpChange[tonumber(tt[2])] = tonumber(tt[3])
        end
    end
    -- dump(self, "self")
end

function DragonActiveSkillManager:getItemExp( itemId )
    -- body
    local ret = self.itemExpChange[itemId]
    return ret or 0
end


function DragonActiveSkillManager:startUnlockSkill( skillId )
    -- body
    MyPrint("DragonActiveSkillManager:startUnlockSkill ", skillId)
    local cmd = DragonActiveSkillUnlockCmd.new(skillId)
    cmd:send()
end

function DragonActiveSkillManager:endUnlockSkill( params )
    -- body
    MyPrint("DragonActiveSkillManager:endUnlockSkill")
    if nil == params then
        return
    end
    local skillInfo = params:objectForKey("skillInfo")
    if nil == skillInfo then
        MyPrint("nil !!!! skillInfo")
        return
    end
    local skillId = skillInfo:valueForKey("skillid"):getCString()
    MyPrint("skillId ", skillId)
    local data = self:getDataById(skillId)
    if nil == data then
        MyPrint("nil == data !!!!")
        return
    end
    data:updateFromServer(skillInfo)
    CCSafeNotificationCenter:call("postNotification", "msg_dragonactiveskill_unlock_back", CCString:create(skillId))

end

function DragonActiveSkillManager:startFeedItem( skillId, itemId, num )
    -- body
    MyPrint("DragonActiveSkillManager:startFeedItem")
    local cmd = DragonActiveSkillAddExpCmd.new(skillId, itemId, num or 1)
    cmd:send()
end

function DragonActiveSkillManager:endFeedItem( params )
    -- body
    MyPrint("DragonActiveSkillManager:endFeedItem")
    if nil == params then
        return
    end
    -- local skillInfo = params:objectForKey("skillInfo")
    -- if nil == skillInfo then
    --     return
    -- end
    -- local skillId = skillInfo:valueForKey("skillid"):getCString()
    local skillId = params:valueForKey("skillId"):getCString()
    local data = self:getDataById(skillId)
    if nil == data then
        return
    end
    -- data:updateFromServer(skillInfo)
    data.curExp = params:valueForKey("exp"):intValue()
    data.level = params:valueForKey("level"):intValue()
    CCSafeNotificationCenter:call("postNotification", "msg_dragonactiveskill_feed_back", CCString:create(skillId))
end

function DragonActiveSkillManager:startUseSkill( skillId )
    -- body
    MyPrint("DragonActiveSkillManager:startUseSkill")
    local cmd = DragonActiveSkillUseCmd.new(skillId)
    cmd:send()
end

function DragonActiveSkillManager:endUseSkill( params )
    -- body
    MyPrint("DragonActiveSkillManager:endUseSkill")
    if nil == params then
        return
    end
    local skillInfo = params:objectForKey("skillInfo")
    if nil == skillInfo then
        MyPrint("nil == skillInfo")
        return
    end
    local skillId = skillInfo:valueForKey("skillid"):getCString()
    MyPrint("skillId ", skillId)
    local data = self:getDataById(skillId)
    if nil == data then
        MyPrint("data == nil ")
        return
    end
    data:updateFromServer(skillInfo)
    
    local commonSkillData = data:getCommonSkill()
    for i, v in ipairs(commonSkillData) do
        local commonSkillInfo = self:getDataById(v[2])
        if commonSkillInfo ~= nil then
            local act_time = skillInfo:valueForKey("actTime"):doubleValue() / 1000
            commonSkillInfo.cdEndTime = math.max(act_time, commonSkillInfo.cdEndTime)
        end
    end

    CCSafeNotificationCenter:call("postNotification", "msg_dragonactiveskill_use_back", CCString:create(skillId))
end

--【awen】更新状态
function DragonActiveSkillManager:pushUpdateState( params )
    Dprint('DragonActiveSkillManager:pushUpdateState')
    local _dataTbl = dictToLuaTable(params)

    local _skillId = _dataTbl.skillid
    MyPrint("skillId ", _skillId)
    local _data = self:getDataById(_skillId)
    if nil == _data then
        MyPrint("data == nil ")
        return
    end
    _data:updateStateFromServer(_dataTbl)
    CCSafeNotificationCenter:call("postNotification", "msg_dragonactiveskill_use_back", CCString:create(_skillId))
end

-- 获取已经获取的龙的主动技能
function DragonActiveSkillManager:getOwnDragonActiveSkillIds(  )
    -- Dprint("DragonActiveSkillManager:getOwnDragonActiveSkillIds")
    local ret = {}
    local data = self:getActiveSkillData()
    for k,v in pairs(data) do
        local dinfo = v:getDragonInfo()
        if dinfo then
            -- Dprint('DragonActiveSkillManager:getOwnDragonActiveSkillIds ======================',v.isManual)
            -- Dprint('DragonActiveSkillManager:getOwnDragonActiveSkillIds getId',dinfo:call("getBaseId"),dinfo:call("getLevel"))
            -- 判断是否主动技能
            if v.isManual>0 then
                -- 【awen】判断是否进阶
                local _isUpgrade = false
                if DragonConfig:isUpgradeOpen(dinfo:call("getBaseId"),dinfo:call("getLevel")) then
                    local _dragonStage = dinfo:call("getGrade")             --当前阶
                    local _dragonMaxGrade = dinfo:call("getMaxGrade")       --当前最大阶
                    -- Dprint('DragonActiveSkillManager:getOwnDragonActiveSkillIds grade',_dragonStage, _dragonMaxGrade)
                    _isUpgrade = _dragonStage>=_dragonMaxGrade
                end
            
                if (_isUpgrade and v.isUpgrade==1) then
                    DragonActiveSkillManagerNew.getInstance():reqDataAI(dinfo:call("getUuid"))
                end

                if ((not _isUpgrade) and v.isUpgrade==0) or (_isUpgrade and v.isUpgrade==1) then
                    if dinfo and dinfo:call("getState") == DragonState.Normal then
                        ret[#ret + 1] = k
                    end
                end
            end
        end
    end
    return ret
end

function DragonActiveSkillManager:getActiveSkillData(  )
    -- MyPrint("DragonActiveSkillManager:getActiveSkillData")
    if self.hasRequestData == false then
        self:startRequestData()
        return {}
    end

    if self.isRequestingData == true then
        return {}
    end

    -- body
    self:initActiveSkillData()
    return self.activeSkillData
end

function DragonActiveSkillManager:initActiveSkillData(  )
    -- body
    -- MyPrint("DragonActiveSkillManager:initActiveSkillData")
    if self.activeSkillDataInit == true then
        return
    end
    self.activeSkillData = {}
    self.activeSkillDataInit = true
    local xmlmanager = LocalController:call("DBXMLManager")
    local dict = xmlmanager:call("getGroupByKey", "dragon_skill")
    if nil == dict then
        return
    end

    local allKeys = dict:allKeys()
    if nil == allKeys then
        return
    end

    local data = arrayToLuaTable(allKeys)
    if nil == data then
        return
    end
    for i,v in ipairs(data) do
        local t = math.tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill",v, "type"))
        if t >= 10 then
            local info = DragonActiveSkillInfo.new(v)
            self.activeSkillData[v] = info
        end
    end

    if nil ~= self.activeSkillServerCacheData then
        local cnt = self.activeSkillServerCacheData:count()
        MyPrint("cnt >>> ", cnt)
        for i=1,cnt do
            local item = self.activeSkillServerCacheData:objectAtIndex(i - 1)
            if nil ~= item then
                local id = item:valueForKey("skillid"):getCString()
                local info = self.activeSkillData[id]
                if nil ~= info then
                    info:updateFromServer(item)
                    -- info.skillType = type
                end
            end
        end
    end
    -- 反向索引表
    -- k 是num   v是skillid
    self.effectMp = {}
    for k,v in pairs(self.activeSkillData) do
        local ids = v:getAllEffectIds()
        for i,vv in ipairs(ids) do
            self.effectMp[vv] = self.effectMp[vv] or {}
            local ttt = self.effectMp[vv]
            ttt[#ttt + 1] = k
        end
    end
end



function DragonActiveSkillManager:getEffectValueByNum( num )
    -- body
    if self.activeSkillDataInit == false then
        return 0
    end
    local ids = self.effectMp[num]
    if nil == ids then
        return 0
    end
    local ret = 0
    for i,v in ipairs(ids) do
        local info = self:getDataById(v)
        if info then
            ret = ret + info:getEffectValueByNum(num)
        end
    end
    return ret
end


function DragonActiveSkillManager:processStrenBuff(skillId,strenLevel)  
    --4906101 旧的强化技能，配置格式和新的不同，特殊处理    
    local buffStrTbl = {}    
    local maxStrenLv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level")) or 0
    for i=1, maxStrenLv do
        buffStrTbl[i] = {}
    end

    --旧的技能4906101
    if skillId == "4906101" then
        buffStrTbl[1]["164815"] = 4
        buffStrTbl[2]["164815"] = 4
        buffStrTbl[3]["164815"] = 4
        buffStrTbl[3]["164816"] = 4
        buffStrTbl[4]["164815"] = 4
        buffStrTbl[4]["164816"] = 4
        buffStrTbl[5]["164815"] = 4
        buffStrTbl[5]["164816"] = 4
        return buffStrTbl
    end
    
    --新技能解析
    --强化等级对应的文本描述 "1065201" "1065201|1065202"
    local buff_desc_str = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "stren_desc")    
    local effDescList = string.split(buff_desc_str,"|")

    --作用基础值"1061;0.95|1062;0.95"
    local effNumStr = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "stren_base")
    --作用值根据文本去取
    local effNumList = string.split(effNumStr,"|")

    -- 每级强化提升值 "2.5|2.5;1.5|1.5;1.5|1.5;1.5|1.5"
    local effNumAddStr = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "stren_add")
    local allEffNumAddList = string.splitNSep(effNumAddStr, ";|")

    --是否显示百分号
    local isShowPercent = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "desc_num_percent") == "1" and true or false

    for i=1, maxStrenLv do
        local numOfDesc = #effDescList
        --这里根据配置的文本号个数取值，存在两个作用号而一个文本的情况
        for index=1,numOfDesc do            
            local eff_info = string.split(effNumList[index],";")
            local base_value = tonumber(eff_info[2]) or 0
            local showValue = base_value
            if #allEffNumAddList > 1 and i > 1 then              
                for tmp_idx = 2, i do
                    effNumAddList = allEffNumAddList[tmp_idx-1] or {}
                    local add = tonumber(effNumAddList[index]) or 0
                    showValue = showValue + add
                end
            else
                local effNumAddList = allEffNumAddList[1]
                local add = tonumber(effNumAddList[index]) or 0
                showValue = base_value + (i-1)*add
            end
            local dialog = effDescList[index] or ""
            if dialog ~= "" then
                if nil == buffStrTbl[i] then                  
                    buffStrTbl[i] = {}
                end
                local percent = isShowPercent and "%" or ""
                buffStrTbl[i][dialog] = string.pointNf(showValue, 2)..percent
            end
        end                
    end
    return buffStrTbl
end








-- 龙的天赋技能管理器 暂时只管理
DragonActiveSkillManagerNew = class("DragonActiveSkillManagerNew")

-- 请求数据
local DragonActiveTanlentDataCmd = class("DragonActiveTanlentDataCmd", LuaCommandBase)
local DragonActiveTanlentUpgradCmd = class("DragonActiveTanlentUpgradCmd", LuaCommandBase)
local DragonActiveTanlentEatItemCmd = class("DragonActiveTanlentEatItemCmd", LuaCommandBase)
local ResetDragonTalentCMD = class("ResetDragonTalentCMD", LuaCommandBase)

-----------------------------------------------------------------------------------
-----------------------------Commond--------------------------
-----------------------------------------------------------------------------------
-- 
function DragonActiveTanlentDataCmd:ctor(uuid)
    Dprint('DragonActiveTanlentDataCmd:ctor',uuid)
    self.super.ctor(self, "dragontalent.openui")
    self:putParam("dragonid", CCString:create(uuid))
end

function DragonActiveTanlentDataCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragontalent.openui" then
        return false
    end
    Dprint("DragonActiveTanlentDataCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        Dprint("DragonActiveTanlentDataCmd:handleReceive ... errorCode .. " .. errorCode)
        return true
    end

    params = dictToLuaTable(params)
    -- dump(params, "DragonActiveTanlentDataCmd:handleReceive")
    DragonActiveSkillManagerNew.getInstance():ackData(params)
    return true
end


function DragonActiveTanlentUpgradCmd:ctor(uuid, talentID, flag)
    self.super.ctor(self, "dragontalent.usepoint")
    self:putParam("dragonid", CCString:create(uuid))
    self:putParam("skillid", CCString:create(talentID))
    self:putParam("type", CCInteger:create(tonumber(flag)))
    Dprint("DragonActiveTanlentUpgradCmd.ctor",uuid, talentID, flag)
end

function DragonActiveTanlentUpgradCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragontalent.usepoint" then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
		LuaController:flyHint("", "", getLang(errorCode))
        return true
    end

    params = dictToLuaTable(params)
    -- dump(params, "DragonActiveTanlentUpgradCmd:handleReceive")
    DragonActiveSkillManagerNew.getInstance():ackUpgrade(params)
    return true
end

-- num：消耗几个道具组，表里配的是一份道具组
function DragonActiveTanlentEatItemCmd:ctor( uuid,num  )
    Dprint('DragonActiveTanlentEatItemCmd.ctor',uuid,num)
    self.super.ctor(self, "dragontalent.eatitem")
    self:putParam("dragonid", CCString:create(uuid))
    self:putParam("num", CCInteger:create(tonumber(num)))
end

function DragonActiveTanlentEatItemCmd:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragontalent.eatitem" then
        return false
    end
    Dprint("DragonActiveTanlentEatItemCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        Dprint("DragonActiveTanlentEatItemCmd:handleReceive ... errorCode .. " .. errorCode)
        return true
    end

    params = dictToLuaTable(params)
    -- dump(params, "DragonActiveTanlentEatItemCmd:handleReceive")

    DragonActiveSkillManagerNew.getInstance():ackEatItem(params)
    return true
end

function ResetDragonTalentCMD.create(uuid,callback)
    local ret = ResetDragonTalentCMD.new()
    ret:initWithName("dragontalent.resettalent")
    ret:putParam("dragonid",CCString:create(uuid))
    ret._callback = callback
    return ret
end

function ResetDragonTalentCMD:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "dragontalent.resettalent" then
        return false
    end
    local flag, params = self:parseMsg(dict)

    if (type(flag) == "boolean") then
        return flag
    end

    if (flag["gold"] ~= nil) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        playerInfo:setProperty("gold", tonumber(flag["gold"]))
        UIComponent:call("updateGold", playerInfo:getProperty("gold"))
    end

    self._callback(flag)
    return true
end
-----------------------------------------------------------------------------------
-----------------------------DragonActiveSkillManagerNew--------------------------
-----------------------------------------------------------------------------------

local __instance = nil

function DragonActiveSkillManagerNew:ctor(  )
    self.dragonMap = {}
    self.config = {}
end

function DragonActiveSkillManagerNew.purge(  )
    if __instance then
        __instance:dtor()
    end
    __instance = nil
end

function DragonActiveSkillManager:dtor(  )
    -- body
end

function DragonActiveSkillManagerNew.getInstance( )
    if nil == __instance then
        __instance = DragonActiveSkillManagerNew.new()
        __instance:init()
    end
    return __instance
end

function DragonActiveSkillManagerNew:init( )
    Dprint('DragonActiveSkillManagerNew:init')
    local xmlData = CCCommonUtilsForLua:getGroupByKey("dragon_talent")
    if nil == xmlData then
        return
    end
    self.config = {}
    for k,v in pairs(xmlData) do
        local dragonId = v.dragon_id
        local talentId = v.skillid
        local level = v.level

        if self.config[dragonId]==nil then
            self.config[dragonId] = {}
        end
        if self.config[dragonId]['ids']==nil then
            self.config[dragonId]['ids'] = {}
        end
        if self.config[dragonId][talentId]==nil then
            self.config[dragonId][talentId] = {}
            table.insert(self.config[dragonId]['ids'], talentId)
        end

        self.config[dragonId].points = 0            -- 当前可用的天赋点
        self.config[dragonId].exchgPoint = 0        -- 当前已兑换的天赋点
        self.config[dragonId].exchgMaxPoint = 0     -- 当前可兑换的天赋点上限
        self.config[dragonId].exp = 0               -- 兑换时当前经验值
        self.config[dragonId].expMax = 0            -- 兑换时当前最大经验值   
        self.config[dragonId].needReqData = true    -- 是否需要请求数据
        self.config[dragonId].costRestGold = 0      --重置龙天赋点数需要扣除的金币
        self.config[dragonId].isPointClear = true
        self.config[dragonId][talentId].name = v.name
        self.config[dragonId][talentId].pos = v.postion
        self.config[dragonId][talentId].relation = v.relation
        self.config[dragonId][talentId].curLevel = '0'          -- 当前等级
        self.config[dragonId][talentId].maxLevel = v.maxlevel
        self.config[dragonId][talentId].type = v.skillType      -- 技能类型，用于显示不同的粒子
        self.config[dragonId][talentId].desc = v.desc               -- 用于龙天赋升级技能界面
        self.config[dragonId][talentId].description =v.description  -- 用于龙天赋技能描述界面

        self.config[dragonId][talentId][level] = {isper = v.isper,param=v.param, icon=v.icon, condition=v.talent_condition}

        -- extSkill = "desc;description;param;isper|" 
        if not string.isNilOrEmpty(v.extSkill) then
            self.config[dragonId][talentId].descExt = {}
            self.config[dragonId][talentId].descriptionExt = {}
            self.config[dragonId][talentId][level].isperExt = {}
            self.config[dragonId][talentId][level].paramExt = {}
            local strTbl = string.split(v.extSkill, "|")
            for key, value in ipairs(strTbl) do
                local vTbl = string.split(value, ";")
                self.config[dragonId][talentId].descExt[key] = vTbl[1]
                self.config[dragonId][talentId].descriptionExt[key] = vTbl[2]
                self.config[dragonId][talentId][level].paramExt[key] = vTbl[3]
                self.config[dragonId][talentId][level].isperExt[key] = vTbl[4]
            end
        end
    end

    -- dump(self.config, 'DragonActiveSkillManagerNew:init.  config')
end

-- 智能请求龙数据
function DragonActiveSkillManagerNew:reqDataAI( uuid )
    -- Dprint('DragonActiveSkillManagerNew:reqDataAI',uuid)
    if uuid=="" or uuid==nil then
       return nil
    end

    local dragonId = self:getDragonId(uuid)
    local conf = self.config[dragonId]
    if conf and conf.needReqData then
         self:reqData( uuid )
    else
        -- Dprint('DragonActiveSkillManagerNew:reqDataAI not need req data', uuid )
    end
end

-- 请求龙数据
function DragonActiveSkillManagerNew:reqData( uuid )
    local cmd = DragonActiveTanlentDataCmd.new(uuid)
    cmd:send()
end

function DragonActiveSkillManagerNew:getTalentResetCost(dragonId)
    if self.config[dragonId] then
        return self.config[dragonId].costRestGold
    end
    return 0
end

function DragonActiveSkillManagerNew:resetTanlenCommand(uuid,callback)
    local cmd = ResetDragonTalentCMD.create(uuid,callback)
    cmd:send()
end

function DragonActiveSkillManagerNew:getResetButState(dragonId)
    if self.config[dragonId] then
        return self.config[dragonId].isPointClear
    end
    return true
end

-- 解析龙数据
function DragonActiveSkillManagerNew:ackData(params)
    if params==nil then
        Dprint('DragonActiveSkillManagerNew:ackData【error】params is nil')
        return
    end

    local uuid = params.dragonid    --后端返回的dragonid，其实是龙的uuid
    local dragonId = self:getDragonId(uuid)
    Dprint('DragonActiveSkillManagerNew:ackData dragonid=',dragonId,uuid)
    if self.config[dragonId] then
        self.config[dragonId].points = tonumber(params.points) or 0
        self.config[dragonId].exchgPoint = tonumber(params.getpoints) or 0
        self.config[dragonId].exchgMaxPoint = tonumber(params.maxpoints) or 0
        self.config[dragonId].exp = tonumber(params.exp) or 0
        self.config[dragonId].expMax = tonumber(params.expmax) or 0
        self.config[dragonId].needReqData = false
        self.config[dragonId].costRestGold = tonumber(params.resettalentCost) or 0
        self.config[dragonId].isPointClear = true
        local talentinfo = params.talentinfo
        if talentinfo then
            local setPassKey = true
            for k,v in pairs(talentinfo) do
                local talentId = v.skillid
                if self.config[dragonId][talentId] then
                    self.config[dragonId][talentId].curLevel = v.level
                    if setPassKey and tonumber(v.level) > 0 then
                        self.config[dragonId].isPointClear = false
                        setPassKey = false
                    end
                    if tonumber(self.config[dragonId][talentId].curLevel)>tonumber(self.config[dragonId][talentId].maxLevel) then
                        self.config[dragonId][talentId].curLevel = self.config[dragonId][talentId].maxLevel
                        Dprint('DragonActiveSkillManagerNew:ackData【error】curLevel>maxLevel')
                    end
                else
                    Dprint('DragonActiveSkillManagerNew:ackData【error】can not find dragonid|talentId',dragonId,talentId)
                end
            end
        end
        -- dump(self.config, 'DragonActiveSkillManagerNew:ackData.  config')
        -- 消息触发
        CCSafeNotificationCenter:call("postNotification", "dragonTalentInfo", CCString:create(dragonId))
        CCSafeNotificationCenter:postNotification("dragon_talent_popup_update")
        CCSafeNotificationCenter:postNotification("DragonBuffView:getBuffData")
    else
        Dprint('DragonActiveSkillManagerNew:ackData【error】can not find dragonid=',dragonId,uuid)
    end
end
--[[
    升天赋技能
    flag： "1" 单次升级 “2” 多次升级
]]
function DragonActiveSkillManagerNew:reqUpgrade(uuid, talentId, flag)
    local cmd = DragonActiveTanlentUpgradCmd.new(uuid, talentId, flag)
    cmd:send()
end

function DragonActiveSkillManagerNew:ackUpgrade(params)
    Dprint('DragonActiveSkillManagerNew:ackUpgrade')

    local uuid = params.dragonid    --后端返回的dragonid，其实是龙的uuid
    local dragonId = self:getDragonId(uuid)
    Dprint('DragonActiveSkillManagerNew:ackUpgrade dragonid=',dragonId,uuid)
    if self.config[dragonId] then
        self.config[dragonId].points = tonumber(params.points)
        self.config[dragonId].exchgPoint = tonumber(params.getpoints)
        self.config[dragonId].exchgMaxPoint = tonumber(params.maxpoints)
        self.config[dragonId].isPointClear = false
        if self.config[dragonId][params.skillid] then
            self.config[dragonId][params.skillid].curLevel = params.level
        end
        CCSafeNotificationCenter:call("postNotification", "dragonTalentInfo", CCString:create(dragonId))
        CCSafeNotificationCenter:postNotification("DragonTalentSkillView.refresh")
    else
        Dprint('DragonActiveSkillManagerNew:ackUpgrade【error】can not find dragonid',dragonId,uuid)
    end
end

--[[
    吃道具兑换天赋点
    num：道具的份数
]] 
function DragonActiveSkillManagerNew:reqEatItem( dragonId,num )
    local cmd = DragonActiveTanlentEatItemCmd.new(dragonId, num)
    cmd:send()
end

function DragonActiveSkillManagerNew:ackEatItem( params )
    Dprint("DragonActiveSkillManagerNew:ackEatItem")
    local uuid = params.dragonid    --后端返回的dragonid，其实是龙的uuid
    local dragonId = self:getDragonId(uuid)
    Dprint('DragonActiveSkillManagerNew:ackEatItem dragonid=',dragonId,uuid)
    if self.config[dragonId] then
        self.config[dragonId].points = tonumber(params.points)
        self.config[dragonId].exchgPoint = tonumber(params.getpoints)
        self.config[dragonId].exchgMaxPoint = tonumber(params.maxpoints)
        self.config[dragonId].exp = tonumber(params.exp)
        self.config[dragonId].expMax = tonumber(params.expmax)

        CCSafeNotificationCenter:postNotification("dragon_talent_popup_update")
        CCSafeNotificationCenter:postNotification("DragonTalentSkillView.refresh")
        CCSafeNotificationCenter:call("postNotification", "dragonTalentInfo", CCString:create(dragonId))
    else
        Dprint('DragonActiveSkillManagerNew:ackEatItem【error】can not find dragonid',dragonId,uuid)
    end
end

-- 龙升级之后更新数据
function DragonActiveSkillManagerNew:updateData( params )
    Dprint("DragonActiveSkillManagerNew:updateData")
    local uuid = params.dragonid    --后端返回的dragonid，其实是龙的uuid
    local dragonId = self:getDragonId(uuid)
    Dprint('DragonActiveSkillManagerNew:updateData dragonid=',dragonId,uuid)
    if self.config[dragonId] then
        self.config[dragonId].points = tonumber(params.points)
        self.config[dragonId].exchgPoint = tonumber(params.getpoints)
        self.config[dragonId].exchgMaxPoint = tonumber(params.maxpoints)
        self.config[dragonId].exp = tonumber(params.exp)
        self.config[dragonId].expMax = tonumber(params.expmax)
        self.config[dragonId].isPointClear = true
        local talentinfo = params.talentinfo
        if talentinfo then
            for k,v in pairs(talentinfo) do
                local talentId = v.skillid
                if self.config[dragonId][talentId] then
                    self.config[dragonId][talentId].curLevel = v.level
                    if tonumber(v.level) > 0 then
                        self.config[dragonId].isPointClear = false
                    end
                    if tonumber(self.config[dragonId][talentId].curLevel)>tonumber(self.config[dragonId][talentId].maxLevel) then
                        self.config[dragonId][talentId].curLevel = self.config[dragonId][talentId].maxLevel
                        Dprint('DragonActiveSkillManagerNew:ackData【error】curLevel>maxLevel')
                    end
                else
                    Dprint('DragonActiveSkillManagerNew:ackData【error】can not find dragonid|talentId',dragonId,talentId)
                end
            end
        end
    else
        Dprint('DragonActiveSkillManagerNew:updateData【error】can not find dragonid',dragonId,uuid)
    end
end

-- 获取龙天赋技能的所有id
function DragonActiveSkillManagerNew:getTalentIds( dragonId )
    if self.config[dragonId] then
        return self.config[dragonId]['ids']
    end

    return nil
end

-- 获取龙可用的天赋点
function DragonActiveSkillManagerNew:getTalentPoints(dragonId)
    Dprint('DragonActiveSkillManagerNew:getTalentPoints', dragonId)
    if self.config[dragonId] then
        if self.config[dragonId].points < 0 then
            self.config[dragonId].points = 0
        end
        Dprint('DragonActiveSkillManagerNew:getTalentPoints points',self.config[dragonId].points)
        return self.config[dragonId].points
    end

    Dprint('DragonActiveSkillManagerNew:getTalentPoints【error】not find dragonId',dragonId)
    return 0
end

-- 设置龙可用的天赋点
function DragonActiveSkillManagerNew:setTalentPoints( uuid, point )
    Dprint('DragonActiveSkillManagerNew:setTalentPoints', uuid,point)
    local dragonId = self:getDragonId(uuid)
    if self.config[dragonId] then
        self.config[dragonId].points = point
    else
        Dprint('DragonActiveSkillManagerNew:setTalentPoints【error】not find dragonId',dragonId)
    end
end

-- 设置龙兑换的天赋点
function DragonActiveSkillManagerNew:setTalentExchgPoints( uuid, point )
    Dprint('DragonActiveSkillManagerNew:setTalentExchgPoints', uuid,point)
    local dragonId = self:getDragonId(uuid)
    if self.config[dragonId] then
        self.config[dragonId].exchgPoint = point
    else
        Dprint('DragonActiveSkillManagerNew:setTalentExchgPoints【error】not find dragonId',dragonId)
    end
end

-- 获取已经兑换的天赋点
function DragonActiveSkillManagerNew:getTalentExchgPoints(dragonId )
    if self.config[dragonId] then
        if self.config[dragonId].exchgPoint < 0 then
            self.config[dragonId].exchgPoint = 0
        end

        return self.config[dragonId].exchgPoint
    end

    Dprint('DragonActiveSkillManagerNew:getTalentExchgPoints【error】not find dragonId',dragonId)
    return 0
end

-- 获取可兑换的天赋点上限
function DragonActiveSkillManagerNew:getTalentExchgPointsMax(dragonId )
    if self.config[dragonId] then
        if self.config[dragonId].exchgMaxPoint < 0 then
            self.config[dragonId].exchgMaxPoint = 0
        end

        return self.config[dragonId].exchgMaxPoint
    end

    Dprint('DragonActiveSkillManagerNew:getTalentExchgPointsMax【error】not find dragonId',dragonId)
    return 0
end

-- 获取龙兑换时当前经验值
function DragonActiveSkillManagerNew:getExp(dragonId)
    if self.config[dragonId] then
        if self.config[dragonId].exp < 0 then
            self.config[dragonId].exp = 0
        end

        return self.config[dragonId].exp
    end

    Dprint('DragonActiveSkillManagerNew:getExp【error】not find dragonId',dragonId)
    return 0
end

-- 获取兑换时当前最大经验值
function DragonActiveSkillManagerNew:getMaxExp(dragonId)
    if self.config[dragonId] then
        if self.config[dragonId].expMax < 0 then
            self.config[dragonId].expMax = 0
        end

        return self.config[dragonId].expMax
    end

    Dprint('DragonActiveSkillManagerNew:getMaxExp【error】not find dragonId',dragonId)
    return 0
end

-- 获取龙某天赋技能的当前等级
function DragonActiveSkillManagerNew:getTalentCurLevel(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return self.config[dragonId][talentId].curLevel
    end

    Dprint('DragonActiveSkillManagerNew:getTalentCurLevel【error】not find dragonId',dragonId,talentId)
    return '0'
end

function DragonActiveSkillManagerNew:getCurLevel( talentId )
    local dragonId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", talentId, "born_dragon")
    return tonumber(self:getTalentCurLevel(dragonId, talentId)) or 0
end

-- 获取龙某天赋技能的最大等级
function DragonActiveSkillManagerNew:getTalentMaxLevel(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return self.config[dragonId][talentId].maxLevel
    end

    Dprint('DragonActiveSkillManagerNew:getTalentMaxLevel【error】not find dragonId',dragonId,talentId)
    return '0'
end

function DragonActiveSkillManagerNew:getConfTalentDesc(conf, showLevel)
    local des = ""
    local desc = conf.desc
    local descExt = conf.descExt
    local tmpConf = conf[showLevel]
    local text = tmpConf.param
    if tmpConf.isper=='1' then --如果是1则代表是百分比，需在原数值后面增加一个%
        text = text .. '%'
    end
    des = getLang(desc, text)
    if not table.isNilOrEmpty(descExt) then
        for k, v in ipairs(descExt) do
            local tmpDesc = v
            local tmpText = tmpConf.paramExt[k]
            if tmpConf.isperExt[k]=='1' then
                tmpText = tmpText .. '%'
            end
            des = string.format("%s\n%s", des, getLang(tmpDesc, tmpText))
        end
    end
    return des
end

-- 获取龙某天赋技能当前等级的描述
function DragonActiveSkillManagerNew:getCurTalentDesc(dragonId, talentId)
    Dprint('DragonActiveSkillManagerNew:getCurTalentDesc',dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        if self.config[dragonId] and self.config[dragonId].needReqData then
            local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", dragonId)
            local uuid = dragonInfo:call("getUuid")
            self:reqData( uuid )
        end

        local conf = self.config[dragonId][talentId]
        local showLevel = conf.curLevel=='0' and '1' or conf.curLevel
        local desStr = self:getConfTalentDesc(conf, showLevel)
        return desStr
    end

    Dprint('DragonActiveSkillManagerNew:getCurTalentDesc【error】not find dragonId',dragonId,talentId)
    return ''
end

--获取龙某天赋的技能描述文本号和作用值
function DragonActiveSkillManagerNew:getTalantDescAndEffect(dragonId,talentId)
    local res = {}
    if self.config[dragonId] and self.config[dragonId][talentId] then
        if self.config[dragonId] and self.config[dragonId].needReqData then
            local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", dragonId)
            local uuid = dragonInfo:call("getUuid")
            self:reqData( uuid )
        end

        local conf = self.config[dragonId][talentId]
        local desc = conf.desc
        local descExt = conf.descExt
        if conf.curLevel=='0' then
            return res
        end
        conf = conf[conf.curLevel]
        if conf then
            local text = conf.param
            if conf.isper=='1' then     --如果是1则代表是百分比，需在原数值后面增加一个%
                percent = 1
            else
                percent = 0
            end
            local tmpRes = {percent=percent,desc = desc, effect = text}
            table.insert(res, tmpRes)

            if not table.isNilOrEmpty(descExt) then
                for k, v in ipairs(descExt) do
                    local tmpDesc = v
                    local tmpText = conf.paramExt[k]
                    local tmpPercent = conf.isperExt[k] == "1" and 1 or 0
                    tmpRes = {percent=tmpPercent,desc = tmpDesc, effect = tmpText}
                    table.insert(res, tmpRes)
                end
            end
        end
    end
    return res
end

function DragonActiveSkillManagerNew:getDescInBook( talentId )
    Dprint('DragonActiveSkillManagerNew:getDescInBook', talentId)
    local dragonId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", talentId, "born_dragon")
    return self:getTalentName(dragonId, talentId)..': '..self:getCurTalentDesc(dragonId, talentId)
end

-- 获取龙某天赋技能下一级的描述
function DragonActiveSkillManagerNew:getNextTalentDesc(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local conf = self.config[dragonId][talentId]
        local desc = conf.desc
        local level = tostring(math.min(tonumber(conf.maxLevel), tonumber(conf.curLevel)+1))
        conf = conf[level]
        local text = conf.param
        if conf.isper=='1' then     --如果是1则代表是百分比，需在原数值后面增加一个%
            text = text .. '%'
        end
        return getLang(desc, text)
    end

    Dprint('DragonActiveSkillManagerNew:getNextTalentDesc【error】not find dragonId',dragonId,talentId)
    return ''
end

-- 获取龙某天赋技能最大等级的描述
function DragonActiveSkillManagerNew:getMaxTalentDesc(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local conf = self.config[dragonId][talentId]
        local desc = conf.desc
        conf = conf[conf.maxLevel]
        local text = conf.param
        if conf.isper=='1' then     --如果是1则代表是百分比，需在原数值后面增加一个%
            text = text .. '%'
        end
        return getLang(desc, text)
    end

    Dprint('DragonActiveSkillManagerNew:getMaxtalentDesc【error】not find dragonId',dragonId,talentId)
    return ''
end

function DragonActiveSkillManagerNew:getDescInDetail( dragonId, talentId )
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return getLang(self.config[dragonId][talentId].description)
    end
    return ''
end

function DragonActiveSkillManagerNew:getExtDescInDetail( dragonId, talentId )
    local des = ""
    if self.config[dragonId] and self.config[dragonId][talentId] then
        if not table.isNilOrEmpty(self.config[dragonId][talentId].descriptionExt) then
            local tbl = self.config[dragonId][talentId].descriptionExt
            for k, v in ipairs(tbl) do 
                if k == 1 then
                    des = getLang(v)
                else
                    des = string.format("%s/%s", des, getLang(v))
                end
            end
        end
    end
    return des
end

-- 获取龙某天赋技能的位置
function DragonActiveSkillManagerNew:getTalentPos(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return self.config[dragonId][talentId].pos
    end

    Dprint('DragonActiveSkillManagerNew:getTalentPos【error】not find dragonId',dragonId,talentId)
    return '1,3'
end

-- 获取龙某天赋技能的关联技能位置
function DragonActiveSkillManagerNew:getTalentRelation(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return self.config[dragonId][talentId].relation
    end

    Dprint('DragonActiveSkillManagerNew:getTalentRelation【error】not find dragonId',dragonId,talentId)
    return '1,3'
end

-- 获取龙某天赋技能的名称
function DragonActiveSkillManagerNew:getTalentName(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return getLang(self.config[dragonId][talentId].name)
    end

    Dprint('DragonActiveSkillManagerNew:getTalentName【error】not find dragonId',dragonId,talentId)
    return ''
end

-- 获取龙某天赋技能当前等级的图标
function DragonActiveSkillManagerNew:getPic(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local conf = self.config[dragonId][talentId]
        -- dump(conf, 'DragonActiveSkillManagerNew:getPic')
        if conf.curLevel=='0' then
            return conf['1'].icon..'.png'
        end
        return conf[conf.curLevel].icon..'.png'
    end

    Dprint('DragonActiveSkillManagerNew:getPic【error】not find dragonId',dragonId,talentId)
    return nil
end

-- 获取龙某天赋技能类型，用于显示不同的粒子
function DragonActiveSkillManagerNew:getSkillType( dragonId, talentId )
    if self.config[dragonId] and self.config[dragonId][talentId] then
        return self.config[dragonId][talentId].type
    end

    Dprint('DragonActiveSkillManagerNew:getSkillType【error】not find dragonId',dragonId,talentId)
    return nil
end

-- 获取龙某天赋技能当前等级的Param
function DragonActiveSkillManagerNew:getParam( dragonId, talentId )
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local conf = self.config[dragonId][talentId]
        local curLevel = conf.curLevel
        if curLevel=='0' then
            return 0,nil
        end
        conf = conf[curLevel]
        return tonumber(conf.param),conf.isper
    end

    Dprint('DragonActiveSkillManagerNew:getParam【error】not find dragonId',dragonId,talentId)
    return 0,nil
end

-- 获取龙某天赋技能当前等级的Param
function DragonActiveSkillManagerNew:getParamWithLevel( dragonId, talentId, level )
    if self.config[dragonId] and self.config[dragonId][talentId] then
        level = tostring(level)
        local conf = self.config[dragonId][talentId]
        if conf[level] then
            local paramExt = conf[level].paramExt
            local isperExt = conf[level].isperExt
            return tonumber(conf[level].param),conf[level].isper,paramExt,isperExt
        end
    end

    Dprint('DragonActiveSkillManagerNew:getParamWithLevel【error】not find dragonId',dragonId,talentId,level)
    return 0,nil,nil,nil
end

-- 获取龙某天赋技能下一级的Param
function DragonActiveSkillManagerNew:getNextLevelParam(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local conf = self.config[dragonId][talentId]
        local level = math.min(tonumber(conf.maxLevel), tonumber(conf.curLevel)+1)
        conf = conf[tostring(level)]
        return tonumber(conf.param),conf.isper
    end

    Dprint('DragonActiveSkillManagerNew:getNextLevelParam【error】not find dragonId',dragonId,talentId)
    return ''
end

-- 获取解锁描述
function DragonActiveSkillManagerNew:getUnlockDesc(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local _conf = self.config[dragonId][talentId]
        local _curLevel = tonumber(_conf.curLevel)
        local _maxLevel = tonumber(_conf.maxLevel)

        Dprint('DragonActiveSkillManagerNew:getLockDesc _curLevel',_curLevel, _maxLevel)
        if (_curLevel == _maxLevel) then
            return ''
        end

        local _nextLevel = tostring(math.min(_maxLevel, _curLevel + 1))
        local _condition = _conf[_nextLevel].condition
        if _condition then
            local _ids = string.split(_condition, ";")
            if _ids then
                local _strDesc = ""
                for i=1,#_ids do
                    if (_ids[i] == nil) then
                        return false
                    end

                    local _needTalentID = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "skillid")
                    local _needLevel = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "level"))
                    local _destLevel = tonumber(self.config[dragonId][_needTalentID].curLevel)

                    if (_needLevel > _destLevel ) then
                        local _name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "name"))
                        if _strDesc ~= "" then
                            _strDesc = _strDesc..","
                        end
                        _strDesc = _strDesc.._name .. " Lv." .. _needLevel
                    end
                end

                return _strDesc
            end
        end
    end

    return ''
end

-- 判断龙天赋技能是否解锁
function DragonActiveSkillManagerNew:isUnlock(dragonId, talentId)
    Dprint('DragonActiveSkillManagerNew:isUnlock',dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local _conf = self.config[dragonId][talentId]
        local _curLevel = tonumber(_conf.curLevel)
        local _maxLevel = tonumber(_conf.maxLevel)

        Dprint('DragonActiveSkillManagerNew:isUnlock _curLevel',_curLevel, _maxLevel)
        if (_curLevel == _maxLevel) then
            return true,nil
        end

        -- if _curLevel>0 then
        --     return true,nil,nil
        -- end

        local _nextLevel = tostring(math.min(_maxLevel, _curLevel + 1))
        local _condition = _conf[_nextLevel].condition
        Dprint('DragonActiveSkillManagerNew:isUnlock _condition',_condition)
        if _condition then
            local _ids = string.split(_condition, ";")
            if _ids then
                for i=1,#_ids do
                    if (_ids[i] == nil) then
                        return false,_condition
                    end

                    local _needTalentID = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "skillid")
                    local _needLevel = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "level"))
                    local _destLevel = tonumber(self.config[dragonId][_needTalentID].curLevel)
                    Dprint('DragonActiveSkillManagerNew:isUnlock _needTalentID',_ids[i],talentId,_needTalentID, _needLevel,_destLevel)
                    if (_needLevel > _destLevel) then
                        return false,_condition
                    end
                end

            end
        end
        return true,nil
    end

    return false,nil
end

-- 判断龙天赋技能能否升级
function DragonActiveSkillManagerNew:canUpgrad(dragonId, talentId)
    if self.config[dragonId] and self.config[dragonId][talentId] then
        local _conf = self.config[dragonId][talentId]
        local _curLevel = tonumber(_conf.curLevel)
        local _maxLevel = tonumber(_conf.maxLevel)

        if (_curLevel == _maxLevel) then
            return false, "MaxLevel"
        end

        if self:isUnlock(dragonId, talentId) then
            if self.config[dragonId].points>0 then
                return true, "OK"
            else
                return false, "PointNotEough"
            end
        else
            return false, "NeedLock"
        end
    end

    return false,''
end


-- 通过uuid获取的龙的baseID
function DragonActiveSkillManagerNew:getDragonId( uuid )
    if self.dragonMap[uuid] then
        return self.dragonMap[uuid]
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", uuid )
    dragonId = dragonInfo:call("getBaseId")
    self.dragonMap[uuid] = dragonId
    --dump(self.dragonMap, 'DragonActiveSkillManagerNew:getDragonId')
    return dragonId
end

function DragonActiveSkillManagerNew:isNewSkillType( skillId )
    local _isUpgrade = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "isupgrade")
    return _isUpgrade=='1'
end

return DragonActiveSkillManagerNew




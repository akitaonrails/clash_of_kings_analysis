MagicManager = MagicManager or {}
MagicManager.m_EffectAtlasTbl = {}
MagicManager.m_EffectTbl = {}
MagicManager.m_EffectCDTbl = {}
MagicManager.m_EffectStarTbl = {}
MagicManager.m_MagicWearInfo = {}
MagicManager.m_MagicStarMap = {}

--判断魔法学院是否有提示
function checkMagicTips(  )
    return checkMagicLuckyDrawTips() or checkMagicBookTips()
end

function checkMagicWearTips(  )
    -- 开关
    if not CCCommonUtilsForLua:isFunOpenByKey("magic_skill_assembly") then
        return false
    end
    for k,v in pairs(MagicManager.m_MagicWearInfo) do
        if v.magicId and v.magicId == "" then -- 只要有未佩戴，则提示红点
            return true
        end
    end
    return false
end

--判断魔法抽卡是否有提示
function checkMagicLuckyDrawTips( )
    -- 魔法抽卡 添加开关判断
    if not isMagicDrawOpen() then
        return false
    end
    --检查普通免费次数
    -- Dprint("checkMagicLuckyDrawTips 1 ", MagicLuckDrawController.v_normalFreeCurCount, MagicLuckDrawController.v_normalFreeTotalCount, MagicLuckDrawController.v_normalFreeTime )
    local now = GlobalData:call("getTimeStamp")
    if MagicLuckDrawController.v_normalFreeTotalCount > 0 and MagicLuckDrawController.v_normalFreeCurCount < MagicLuckDrawController.v_normalFreeTotalCount then
        local diffTime = MagicLuckDrawController.v_normalFreeTime - now
        Dprint("MagicLuckDrawView:setNormalFree diffTime=",diffTime, now)
        if diffTime < 0 then
            return true
        end
    end
    --检查高级免费次数
    -- Dprint("checkMagicLuckyDrawTips 2", MagicLuckDrawController.v_seniorFreeCurCount, MagicLuckDrawController.v_seniorFreeTotalCount, MagicLuckDrawController.v_seniorFreeTime )
    if MagicLuckDrawController.v_seniorFreeTotalCount > 0 and MagicLuckDrawController.v_seniorFreeCurCount < MagicLuckDrawController.v_seniorFreeTotalCount then
        local diffTime = MagicLuckDrawController.v_seniorFreeTime - now
        if diffTime < 0 then
            Dprint("MagicLuckDrawView:setSeniorFree diffTime=",diffTime, now)
            return true
        end
    end

    --没有免费次数
    local scene = ImperialScene:call("getInstance")
    if scene ~= nil then 
        scene:call("setNeedRefreshMagicIconTips", 0);
        MyPrint("now check status ")
    end
    return false    
end

--判断魔法书是否有提示
function checkMagicBookTips(  )
    for k,v in pairs(MagicManager.m_skillTbl) do
        if checkCanActiveById(k) or checkCanUpStarById(k) or checkCanAwakenById(k) or checkMagicWearTips() then
            return true
        end
    end
    return false
end

--判断该技能是否可以激活
function checkCanActiveById( skillId )
    -- Dprint("checkCanActiveById ", skillId)
    if nil == skillId or "" == skillId then
        return false
    end
    --是否已经被激活
    local isActived = MagicManager.m_skillTbl[tostring(skillId)].isActived
    if isActived then
        return false
    end
    local itemId = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", tostring(skillId), "item_id")
    local itemNum = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_activation", tostring(skillId), "num"))
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if tinfo ~= nil then
        local count = tinfo:call("getCNT")
        if count >= itemNum then
            -- Dprint("checkCanActiveById true")
            return true
        end
    end
    return false
end

--判断该技能是否可以升级
function checkCanUpLevelById( skillId )
    --升级暂时不显示红点 return false
    -- -- k11="213920;213921;213922;213923;213924;213925;213926;213927;213928;213929"
    -- if nil == skillId or "" == skillId then
    --     return false
    -- end
    -- --是否已经被激活
    -- local isActived = MagicManager.m_skillTbl[tostring(skillId)].isActived
    -- if not isActived then
    --     return false
    -- end
    -- --是否已经满级
    -- if MagicManager.m_magic_skill.k10 then
    --     local maxTbl = string.split(MagicManager.m_magic_skill.k10, "|")-- k10="30|5" 
    --     if maxTbl and maxTbl[1] then
    --         if tonumber(MagicManager.m_skillTbl[tostring(skillId)].level) >= tonumber(maxTbl[1]) then
    --             return false
    --         end
    --     end
    -- end
    -- local goodsStr = MagicManager.m_magic_skill.k11
    -- local goodsTbl = string.split(goodsStr, ";")
    -- for k,v in pairs(goodsTbl) do
    --     local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
    --     if tinfo ~= nil then
    --         local count = tinfo:call("getCNT")
    --         if count > 0 then
    --             return true
    --         end
    --     end
    -- end
    -- return false
end

--判断该技能是否可以升星
function checkCanUpStarById( skillId )
    -- item="213893" num="1;10|2;10|3;20|4;30|5;50"
    if nil == skillId or "" == skillId then
        return false
    end
    --是否已经被激活
    local isActived = MagicManager.m_skillTbl[tostring(skillId)].isActived
    if not isActived then
        return false
    end
    
    --是否已经满星
    if MagicManager.m_magic_skill.k10 then
        local maxTbl = string.split(MagicManager.m_magic_skill.k10, "|")-- k10="30|5" 
        if maxTbl and maxTbl[2] then
            if tonumber(MagicManager.m_skillTbl[tostring(skillId)].star) >= tonumber(maxTbl[2]) then
                return false
            end
        end
    end
    local needNum = 0
    local nowStar = tonumber(MagicManager.m_skillTbl[tostring(skillId)].star)
    -- local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    -- for k,v in ipairs4ScatteredT(magic_star) do
    --     if tonumber(v.skill_id) == tonumber(skillId) and tonumber(v.star) == tonumber(nowStar + 1) then
    --         local itemId = v.item
    --         local needNum = atoi(v.num)
    --         local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    --         if tinfo ~= nil then
    --             local count = tinfo:call("getCNT")
    --             if count >= needNum then
    --                 return true
    --             end
    --         end
    --     end
    -- end

    local config = MagicManager:getMagicStarCfgByIDAndStar(skillId, nowStar + 1)
    if config then
        local itemId = config.item
        local needNum = atoi(config.num)
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
        if tinfo ~= nil then
            local count = tinfo:call("getCNT")
            if count >= needNum then
                return true
            end
        end
    end
    return false
end

--判断该技能是否可以觉醒
function checkCanAwakenById( skillId )
    local canAwaken = false
    if nil == skillId or "" == skillId or not CCCommonUtilsForLua:isFunOpenByKey("magic_level_max50") then
        return canAwaken
    end
    --是否已经被激活
    local skillInfo = MagicManager.m_skillTbl[tostring(skillId)]
    local isActived = skillInfo.isActived
    if not isActived then
        return canAwaken
    end
    
    --是否已经满级
    local k10 = MagicManager.m_magic_skill.k10
    local k15 = MagicManager.m_magic_skill.k15
    local maxTblK10 = string.split(k10, "|")-- k10="30|5"
    local maxTblK15 = string.split(k15, ";")-- k10="40;50"
    
    if (skillInfo.awaken == 0 
        and atoi(maxTblK10[1]) > 0 
        and atoi(skillInfo.level) >= atoi(maxTblK10[1]))
    or  (skillInfo.awaken == 1 
        and atoi(maxTblK15[1]) > 0 
        and atoi(skillInfo.level) >= atoi(maxTblK15[1])) then
        local goodsId, needNum= MagicManager.getAwakenNeedItem(skillId, skillInfo.awaken+1)
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
        if tinfo ~= nil then
            local count = tinfo:call("getCNT")
            if count >= needNum then
                canAwaken = true
            end
        end
    end
    
    return canAwaken
end

function getMagicEffectValue(effectId)
    return MagicManager.getEffectValueByNum(effectId)
end

--魔典
function isMagicBookOpen( )
    if MagicManager.m_magic_skill then
        local mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
        return CCCommonUtilsForLua:isFunOpenByKey("magic_skill_lv") and (atoi(MagicManager.m_magic_skill.k12) <= mainCityLv)
    end
    return false
end

-- 魔法屋
function isMagicDrawOpen( )
    if MagicManager.m_magic_skill then
        local mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
        return CCCommonUtilsForLua:isFunOpenByKey("magic_skill") and (atoi(MagicManager.m_magic_skill.k12) <= mainCityLv)
    end
    return false
end

--------------------------- 解锁佩戴槽位 Start ---------------------------
local MagicWearUnlockCmd = class("MagicWearUnlockCmd", LuaCommandBase)
function MagicWearUnlockCmd.create(posNum)
    Dprint("MagicWearUnlockCmd posNum ", posNum)
    local ret = MagicWearUnlockCmd.new()
    ret:initWithName("magic.buyPosNum")
    ret:putParam("posNum", CCInteger:create(posNum))
    ret.posNum = posNum
    return ret
end

function MagicWearUnlockCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        -- dump(flag, "MagicWearUnlockCmd:error")
        return flag
    end

    -- dump(flag, "MagicWearUnlockCmd:handleReceive -->")

    -- --佩戴情况
    if flag.magicWearInfo then
        -- dump(flag.magicWearInfo, "flag.magicWearInfo")
        MagicManager.m_MagicWearInfo = {}
        for i,v in ipairs(flag.magicWearInfo) do
            local index = tonumber(v.index)
            MagicManager.m_MagicWearInfo[index] = v
            -- 补一个佩戴颜色初始化
            if not MagicManager.m_MagicPosColorInfo[index] then
                MagicManager.m_MagicPosColorInfo[index] = 1
            end
        end
        -- dump(MagicManager.m_MagicWearInfo, "MagicManager.m_MagicWearInfo")

        CCSafeNotificationCenter:postNotification("magic.skill.refresh")
    end

    CCSafeNotificationCenter:postNotification("magic.wear.posUnlock", CCInteger:create(self.posNum))

    return true
end
--------------------------- 解锁佩戴槽位 End ---------------------------
--------------------------- 升级佩戴槽位 Start ---------------------------
local MagicWearUpdateCmd = class("MagicWearUpdateCmd", LuaCommandBase)
function MagicWearUpdateCmd.create(posNum)
    Dprint("MagicWearUpdateCmd posNum ", posNum)
    local ret = MagicWearUpdateCmd.new()
    ret:initWithName("magic.upColor")
    ret:putParam("posNum", CCInteger:create(posNum))
    return ret
end

function MagicWearUpdateCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        -- dump(flag, "MagicWearUpdateCmd:error")
        return flag
    end

    -- dump(flag, "MagicWearUpdateCmd:handleReceive -->")

    -- --佩戴情况
    if flag.magicPosColorInfo then
        -- dump(flag.magicPosColorInfo, "flag.magicPosColorInfo")
        MagicManager.m_MagicPosColorInfo = {}
        for i,v in ipairs(flag.magicPosColorInfo) do
            if v.colorList then
                local maxColor = 1
                for kk,vv in pairs(v.colorList) do
                    maxColor = math.max(maxColor, tonumber(vv))
                end
                MagicManager.m_MagicPosColorInfo[tonumber(v.posNum)] = maxColor
            end
        end
        -- dump(MagicManager.m_MagicPosColorInfo, "MagicManager.m_MagicPosColorInfo")

        CCSafeNotificationCenter:postNotification("magic.skill.refresh")
    end
    return true
end
--------------------------- 升级佩戴槽位 End ---------------------------


--------------------------- 消息 Start ---------------------------
local MagicSkillUpLevelCmd = class("MagicSkillUpLevelCmd", LuaCommandBase)
function MagicSkillUpLevelCmd.create(skillId, itemId, num)
    Dprint("MagicSkillUpLevelCmd skillId, itemId, num ", skillId, itemId, num)
    local ret = MagicSkillUpLevelCmd.new()
    ret:initWithName("magic.upLevel")
    ret:putParam("skillId", CCString:create(skillId))
    ret:putParam("itemId", CCString:create(itemId))
    ret:putParam("num", CCInteger:create(num))
    return ret
end

function MagicSkillUpLevelCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        -- dump(flag, "MagicSkillUpLevelCmd:error")
        return flag
    end

    -- dump(flag, "MagicSkillUpLevelCmd:handleReceive -->")
    MagicManager:refreshInfo(flag)
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
local MagicSkillUpStarCmd = class("MagicSkillUpStarCmd", LuaCommandBase)
function MagicSkillUpStarCmd.create(skillId)
    Dprint("MagicSkillUpStarCmd skillId ", skillId)
    local ret = MagicSkillUpStarCmd.new()
    ret:initWithName("magic.star")
    ret:putParam("skillId", CCString:create(skillId))
    return ret
end

function MagicSkillUpStarCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        -- dump(flag, "MagicSkillUpStarCmd:error")
        return flag
    end

    -- dump(flag, "MagicSkillUpStarCmd:handleReceive -->")
    MagicManager:refreshInfo(flag)
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
local MagicSkillActiveCmd = class("MagicSkillActiveCmd", LuaCommandBase)
function MagicSkillActiveCmd.create(skillId)
    Dprint("MagicSkillActiveCmd skillId ", skillId)
    local ret = MagicSkillActiveCmd.new()
    ret:initWithName("magic.compose")
    ret:putParam("skillId", CCString:create(skillId))
    return ret
end

function MagicSkillActiveCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
         -- dump(flag, "MagicSkillActiveCmd:error")
        return flag
    end

    --  dump(flag, "MagicSkillActiveCmd:handleReceive -->")
    MagicManager:refreshInfo(flag)
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
local MagicBookInfoCmd = class("MagicBookInfoCmd", LuaCommandBase)
function MagicBookInfoCmd.create()
    local ret = MagicBookInfoCmd.new()
    ret:initWithName("magic.effectList")
    return ret
end

function MagicBookInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        --dump(flag, "MagicBookInfoCmd:error")
        return flag
    end

    -- dump(flag, "MagicBookInfoCmd:handleReceive -->")
    MagicManager:refreshInfo(flag)
    
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
local MagicWearCmd = class("MagicWearCmd", LuaCommandBase)
function MagicWearCmd.create(skillId, wearPos)
    local ret = MagicWearCmd.new()
    ret:initWithName("magic.wear")
    ret:putParam("skillId", CCString:create(skillId))
    ret:putParam("wearPos", CCInteger:create(wearPos))
    return ret
end

function MagicWearCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        -- dump(flag, "MagicWearCmd:error")
        return flag
    end

    -- ump(flag, "MagicWearCmd:handleReceive -->")
    MagicManager:refreshInfo(flag)
    
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
local MagicTakeOffCmd = class("MagicTakeOffCmd", LuaCommandBase)
function MagicTakeOffCmd.create(skillId)
    local ret = MagicTakeOffCmd.new()
    ret:initWithName("magic.remove")
    ret:putParam("skillId", CCString:create(skillId))
    return ret
end

function MagicTakeOffCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        -- dump(flag, "MagicTakeOffCmd:error")
        return flag
    end

    -- dump(flag, "MagicTakeOffCmd:handleReceive -->")
    MagicManager:refreshInfo(flag)
    
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 英雄复活时间校正 End ---------------------------

function MagicManager.getMagicInfo()
    
	return MagicManager.MagicInfo
end

function MagicManager.getMagicInfoById( heroId )
	
end

function MagicManager.getDataConfig()
	return MagicManager.dataConfig
end

function MagicManager.initMagicInfo(dict)
	
end

function MagicManager:initMagicStarMap()
    MagicManager.m_MagicStarMap = {}
    local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    for key, value in pairs(magic_star) do
        local keyNum = atoi(value.skill_id)
        local tbl = MagicManager.m_MagicStarMap[keyNum] or {}
        tbl[tonumber(value.star)] = value
        MagicManager.m_MagicStarMap[keyNum] = tbl
    end
end

function MagicManager:getMagicStarMap()
    if table_is_empty(MagicManager.m_MagicStarMap or {}) then
        MagicManager:initMagicStarMap()
    end

    return MagicManager.m_MagicStarMap
end

function MagicManager:getMagicStarCfgByID(skillID)
    local cfgMap = self:getMagicStarMap()
    if cfgMap then
        return cfgMap[tonumber(skillID)]
    end
end

function MagicManager:getMagicStarCfgByIDAndStar(skillID, star)
    local cfgSubmap = self:getMagicStarCfgByID(skillID)
    if cfgSubmap then
        return cfgSubmap[tonumber(star)]
    end
end

function MagicManager.initMagicDataConfigData(dict, dataConfig)
	if nil == dict then
		return
    end
    
    CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
    if table_is_empty(MagicManager.m_MagicStarMap or {}) then
        MagicManager:initMagicStarMap()
    end

	if dataConfig then
		--	魔法学院
        local magic_skill = dataConfig:objectForKey("magic_skill")
        if magic_skill then
            magic_skill = tolua.cast(magic_skill, "CCDictionary")
            MagicManager.m_magic_skill = dictToLuaTable(magic_skill)
        end
	end
    local luaEffectCtr = DataController.LuaEffectController	

    -- 图鉴属性
    local magicAtlasEffectList = dict:objectForKey("magicAtlasEffectList")
    if magicAtlasEffectList then
        magicAtlasEffectList = tolua.cast(magicAtlasEffectList, "CCArray")
        magicAtlasEffectList = arrayToLuaTable(magicAtlasEffectList)
        if magicAtlasEffectList ~= nil then
            for k,v in pairs(magicAtlasEffectList) do
                MagicManager.m_EffectAtlasTbl[tonumber(v.id)] = tonumber(v.value)                
            end            
            luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MagicAtlas,MagicManager.m_EffectAtlasTbl)
        end
    end
    
    local magicEffectList = dict:objectForKey("magicEffectList")
    if magicEffectList then
        magicEffectList = tolua.cast(magicEffectList, "CCArray")
        magicEffectList = arrayToLuaTable(magicEffectList)
        if magicEffectList ~= nil then
            for k,v in pairs(magicEffectList) do
                MagicManager.m_EffectTbl[tonumber(v.id)] = tonumber(v.value)
            end
            luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MagicLevel,MagicManager.m_EffectTbl)
        end
    end

    local magicEffectCdTime = dict:objectForKey("magicEffectCdTime")
    if magicEffectCdTime then
        magicEffectCdTime = tolua.cast(magicEffectCdTime, "CCArray")
        magicEffectCdTime = arrayToLuaTable(magicEffectCdTime)
        if magicEffectCdTime ~= nil then
            local now = GlobalData:call("getTimeStamp")
            for k,v in pairs(magicEffectCdTime) do
                MagicManager.m_EffectCDTbl[v.skillType] = tonumber(v.leftTime) + now
            end
        end
    end
    
    -- 升星作用号
    local magicStarEffectList = dict:objectForKey("magicStarEffectList")
    if magicStarEffectList then
        magicStarEffectList = tolua.cast(magicStarEffectList, "CCArray")
        magicStarEffectList = arrayToLuaTable(magicStarEffectList)
        if magicStarEffectList ~= nil then
            for k,v in pairs(magicStarEffectList) do
                MagicManager.m_EffectStarTbl[tonumber(v.id)] = tonumber(v.value)
            end
            luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MagicStar,MagicManager.m_EffectStarTbl)
        end
    end
    
    local magicWearInfo = dict:objectForKey("magicWearInfo")
    if magicWearInfo then
        magicWearInfo = tolua.cast(magicWearInfo, "CCArray")
        magicWearInfo = arrayToLuaTable(magicWearInfo)
        if magicWearInfo ~= nil then
            for i,v in ipairs(magicWearInfo) do
                MagicManager.m_MagicWearInfo[tonumber(v.index)] = v
            end
        end
    end

    local magicPosColorInfo = dict:objectForKey("magicPosColorInfo")
    if magicPosColorInfo then
        MagicManager.m_MagicPosColorInfo = {}
        magicPosColorInfo = tolua.cast(magicPosColorInfo, "CCArray")
        magicPosColorInfo = arrayToLuaTable(magicPosColorInfo)
        if magicPosColorInfo ~= nil then
            for i,v in ipairs(magicPosColorInfo) do
                if v.colorList then
                    local maxColor = 1
                    for kk,vv in pairs(v.colorList) do
                        maxColor = math.max(maxColor, tonumber(vv))
                    end
                    MagicManager.m_MagicPosColorInfo[tonumber(v.posNum)] = maxColor
                end
            end
        end
    end
    -- // 剩余免费抽卡次数   格式: 低级免费剩余次数;高级免费剩余次数
    local magicFreeNum = dict:objectForKey("magicFreeNum")
    if magicFreeNum then
        magicFreeNum = dict:valueForKey("magicFreeNum"):getCString()
        if magicFreeNum ~= nil then

            -- 招募倒计时总时间
            -- k2="1;300|2;0"     【1普通招募倒计时总时间，2高级招募倒计时总时间】
            if MagicManager.m_magic_skill and MagicManager.m_magic_skill.k2 then
                local list = string.split(tostring(MagicManager.m_magic_skill.k2), '|')
                if list then
                    for i=1,#list do
                        local item = string.split(list[i], ';')                            
                        if #item >= 2 then
                            if item[1] == "1"then
                                MagicLuckDrawController.v_normalFreeTotalTime = tonumber(item[2])        -- 普通招募倒计时总时间 300
                            elseif item[1] == "2"then
                                MagicLuckDrawController.v_seniorFreeTotalTime = tonumber(item[2])        -- 高级招募倒计时总时间 0
                            end
                        end
                    end
                end
            end

            -- 当日免费总次数
            -- k3="1;5|2;1"        【1普通招募   5每日5次】
            if MagicManager.m_magic_skill and MagicManager.m_magic_skill.k3 then
                local list = string.split(tostring(MagicManager.m_magic_skill.k3), "|")
                if list then
                    for i=1,#list do
                        local item = string.split(list[i], ";")
                        if #item >= 2 then
                            if item[1] == "1" then
                                MagicLuckDrawController.v_normalFreeTotalCount = tonumber(item[2])        -- 普通招募当日免费总次数 5
                            elseif item[1] == "2" then
                                MagicLuckDrawController.v_seniorFreeTotalCount = tonumber(item[2])        -- 高级招募当日免费总次数 1
                            end
                        end
                    end
                end
            end


            --解析推送数据
            -- 5;1254789|1;548762
            local tempTbl = string.split(magicFreeNum, "|")
            -- dump(tempTbl, "tempTbltempTbltempTbl cjy")
            for k,v in pairs(tempTbl) do
                local ttTbl = string.split(v, ";")
                    -- dump(ttTbl, "ttTbl cjy")
                if ttTbl and ttTbl[2] and ttTbl[1] then
                    if tonumber(k) == 1 then -- 普通
                        MagicLuckDrawController.v_normalFreeCurCount = MagicLuckDrawController.v_normalFreeTotalCount - tonumber(ttTbl[1]) -- 免费次数   0
                        MagicLuckDrawController.v_normalFreeTime = tonumber(ttTbl[2]) / 1000 + MagicLuckDrawController.v_normalFreeTotalTime -- 免费时间戳 301
                        -- Dprint("v_normalFreeCurCount ", MagicLuckDrawController.v_normalFreeCurCount, MagicLuckDrawController.v_normalFreeTime)
                    else  -- 特殊
                        MagicLuckDrawController.v_seniorFreeCurCount = MagicLuckDrawController.v_seniorFreeTotalCount - tonumber(ttTbl[1]) -- 免费次数  0
                        MagicLuckDrawController.v_seniorFreeTime = tonumber(ttTbl[2]) / 1000 + MagicLuckDrawController.v_seniorFreeTotalTime -- 免费时间戳 1
                        -- Dprint("v_seniorFreeCurCount ", MagicLuckDrawController.v_seniorFreeCurCount, MagicLuckDrawController.v_seniorFreeTime)
                    end
                end
            end
            -- Dprint("MagicLuckDrawController.v_normalFreeTotalTime ", MagicLuckDrawController.v_normalFreeTotalTime, MagicLuckDrawController.v_seniorFreeTotalTime, MagicLuckDrawController.v_normalFreeTotalCount, MagicLuckDrawController.v_seniorFreeTotalCount)
        end
    end
    MagicManager.initInfoFromXML()
end

function MagicManager.initInfoFromXML()
	if MagicManager.m_skillTbl ~= nil then
		return
	end
    local xmlData = CCCommonUtilsForLua:getGroupByKey("magic_activation")

    MagicManager.m_skillTbl = {}
    MagicManager.m_atlasEffectTbl = {} -- 作用号(值)table
    MagicManager.m_atlasPropTbl = {} -- 属性信息table
    MagicManager.m_sumDetailTbl = {}
    for k,v in pairs(xmlData) do
        if v.type then
            local tempTbl = {}
            tempTbl.type = v.type
            tempTbl.output_type = v.output_type
            tempTbl.level = 1
            tempTbl.star = 1
            tempTbl.isActived = false
            tempTbl.skillBaseId = k
            tempTbl.uuid = ""
            tempTbl.exp = 0
            tempTbl.wear = 0
            tempTbl.awaken = 0
            tempTbl.item_id = v.item_id
            tempTbl.effect_awake = v.effect_awake
            tempTbl.effect = v.effect
            MagicManager.m_skillTbl[tempTbl.skillBaseId] = tempTbl

            --sumDetail 属性总和
            -- effect="1011;0.8|1012;0.8|1013;0.8|1014;0.8|1015;0.8|1016;0.8|1017;0.8|1018;0.8"
            if v.effect then
                local tempSumDetailTbl = string.split(v.effect, "|")
                for a,b in pairs(tempSumDetailTbl) do
                    local tempSumTbl = string.split(b, ";")
                    if MagicManager.m_sumDetailTbl[tonumber(tempSumTbl[1])] then
                        MagicManager.m_sumDetailTbl[tonumber(tempSumTbl[1])] = MagicManager.m_sumDetailTbl[tonumber(tempSumTbl[1])] + tonumber(tempSumTbl[2])
                    else
                        MagicManager.m_sumDetailTbl[tonumber(tempSumTbl[1])] = tonumber(tempSumTbl[2])
                    end
                end
            end
        end
    end
    -- dump(MagicManager.m_skillTbl, "initInfoFromXML MagicManager.m_skillTbl")
    
    --红点提示
    MagicManager.m_tipsSkillTbl = {}
    MagicManager.getTipsSkillTbl()
    MagicManager.m_sumAtlasTbl = {} -- 图鉴总属性table
    MagicManager.m_tempSumAtlasTbl = {}
    MagicManager.m_atlasXmlTbl = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("magic_atlas")
    -- dump(xmlData, "initInfoFromXML11111111")
    for k,v in pairs(xmlData) do
        MagicManager.m_atlasXmlTbl[#MagicManager.m_atlasXmlTbl+1] = v
        --遍历图鉴的描述+作用号 MagicManager.m_tempSumAtlasTbl
        if v.desc and v.effect_id and v.value then
            local tempDescTbl = string.split(v.desc, "|") -- "176567|176567|176567|176567|176567"
            local tempEffectTbl = string.split(v.effect_id, "|")
            local tempValueTbl = string.split(v.value, "|") -- 0.1|0.1|0.2|0.3|0.5
            for a,b in pairs(tempDescTbl) do -- 176567|176567|176567|176567|176567
                local tempEffectTbl2 = string.split(tempEffectTbl[a], ";")
                local tempSumValue = 0
                for e,f in pairs(tempEffectTbl2) do
                    if not MagicManager.m_tempSumAtlasTbl[b] then
                        MagicManager.m_tempSumAtlasTbl[b] = {}
                    end
                    if not MagicManager.m_tempSumAtlasTbl[b][f] then
                        MagicManager.m_tempSumAtlasTbl[b][f] = tonumber(tempValueTbl[a])
                    else
                        MagicManager.m_tempSumAtlasTbl[b][f] = tonumber(tempValueTbl[a]) + MagicManager.m_tempSumAtlasTbl[b][f]
                    end
                end
            end
        end
    end
    table.sort(MagicManager.m_atlasXmlTbl, function(a, b)
            return tonumber(a.order) < tonumber(b.order)
    end)
    -- dump(MagicManager.m_atlasXmlTbl, "initInfoFromXML MagicManager.m_atlasXmlTbl")

    --m_sumAtlasTbl 图鉴总属性 取最大
    for k,v in pairs(MagicManager.m_tempSumAtlasTbl) do
        local tempSumValue = 0
        for a,b in pairs(v) do
            tempSumValue = math.max(tempSumValue, b)
        end
        MagicManager.m_sumAtlasTbl[k] = tempSumValue
    end

    --detail
    local magic_details = CCCommonUtilsForLua:getGroupByKey("magic_details")
    MagicManager.m_effectDetailDesTbl = {}
    MagicManager.m_magicDetailsSortTbl = {}
    for k,v in pairs(magic_details) do
        local tempTbl = {}
        tempTbl.description = v.description
        tempTbl.effectTbl = string.split(v.effect, ";")
        tempTbl.type = v.type
        MagicManager.m_effectDetailDesTbl[tempTbl.effectTbl[1]] = tempTbl
        table.insert(MagicManager.m_magicDetailsSortTbl, v)
    end
    function sortById(a,b)
        return tonumber(a.id) < tonumber(b.id)
    end
    table.sort( MagicManager.m_magicDetailsSortTbl, sortById )
    -- dump(MagicManager.m_effectDetailDesTbl, "MagicManager.m_effectDetailDesTbl")
end

function MagicManager:refreshInfo(tbl)
     -- * @r|uuid|utfString|是个uuid
     -- * @r|skillId|utfString|技能id
     -- * @r|level|int|技能等级
     -- * @r|star|int|技能星级
     -- * @r|exp|long|经验
     -- * @r|wear|int|是否穿戴  0,否;1,穿
     -- * @r|awaken|int|觉醒次数

    local tempSkillList = {}
    if tbl.skillList then 
        tempSkillList = tbl.skillList
    else
        table.insert(tempSkillList, tbl)
    end
    -- dump(tempSkillList, "cjy tempSkillListtempSkillListtempSkillList")
    for k,v in pairs(tempSkillList) do
        local tempTbl = MagicManager.m_skillTbl[v.skillId]
        tempTbl.level = v.level
        tempTbl.uuid = v.uuid
        tempTbl.star = v.star
        tempTbl.exp = v.exp
        tempTbl.wear = v.wear
        if v.allSkillValue then
            tempTbl.allSkillValue = v.allSkillValue
        end
        tempTbl.isActived = true
        tempTbl.awaken = atoi(v.awaken)
    end

    --红点提示
    MagicManager.m_tipsSkillTbl = {}
    MagicManager.getTipsSkillTbl()
    local luaEffectCtr = DataController.LuaEffectController
    if tbl.magicEffectList then
        for k,v in pairs(tbl.magicEffectList) do
            MagicManager.m_EffectTbl[tonumber(v.id)] = tonumber(v.value)
        end
        -- dump(MagicManager.m_EffectTbl, "MagicManager.m_EffectTbl")
        luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MagicLevel,MagicManager.m_EffectTbl)
    end
    if tbl.magicAtlasEffectList then
        for k,v in pairs(tbl.magicAtlasEffectList) do
            MagicManager.m_EffectAtlasTbl[tonumber(v.id)] = tonumber(v.value)
        end
        -- dump(MagicManager.m_EffectAtlasTbl, "MagicManager.magicAtlasEffectList")
        luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MagicAtlas,MagicManager.m_EffectAtlasTbl)
    end
    

    if tbl.magicEffectCdTime then
        -- dump(tbl.magicEffectCdTime, "tbl.magicEffectCdTime magicEffectCdTime")
        local now = GlobalData:call("getTimeStamp")
        for k,v in pairs(tbl.magicEffectCdTime) do
            MagicManager.m_EffectCDTbl[v.skillType] = tonumber(v.leftTime) + now
        end
        -- dump(MagicManager.m_EffectCDTbl, "MagicManager.m_EffectCDTbl")
    end
    --升星作用号
    if tbl.magicStarEffectList then
        for k,v in pairs(tbl.magicStarEffectList) do
            MagicManager.m_EffectStarTbl[tonumber(v.id)] = tonumber(v.value)
        end
        -- dump(MagicManager.m_EffectStarTbl, "MagicManager.m_EffectStarTbl")
        luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MagicStar,MagicManager.m_EffectStarTbl)
    end
    -- dump(MagicManager.m_skillTbl, "MagicManager.m_skillTbl after cmd")
    MagicManager:refreshAtlasInfo()

    -- --佩戴情况
    if tbl.magicWearInfo then
        -- dump(tbl.magicWearInfo, "tbl.magicWearInfo")
        MagicManager.m_MagicWearInfo = {}
        for i,v in ipairs(tbl.magicWearInfo) do
            MagicManager.m_MagicWearInfo[tonumber(v.index)] = v
        end
        -- dump(MagicManager.m_MagicWearInfo, "MagicManager.m_MagicWearInfo")
        
        CCSafeNotificationCenter:postNotification("magic.skill.refresh")
    end
    
    checkMagicTips()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tbl.hasAwaken or ""), "hasAwaken")
    CCSafeNotificationCenter:postNotification("magic.skill.refresh", dict)
end

--刷新魔法图册信息
function MagicManager:refreshAtlasInfo(  )
    MagicManager.m_atlasEffectTbl = {} -- 作用号(值)table
    MagicManager.m_atlasPropTbl = {} -- 属性信息table
    for k,v in ipairs (MagicManager.m_atlasXmlTbl) do
        local curStarLv = -1
        local needSkillVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", tostring(v.id), "skill_id"), "|")
        --获得所有所需技能的最低星级
        for kk,vv in pairs(needSkillVec) do 
            
            if MagicManager.m_skillTbl[vv].isActived == true then 
                if curStarLv >= 0 then 
                    curStarLv = math.min(curStarLv, tonumber(MagicManager.m_skillTbl[vv].star))
                else 
                    curStarLv = tonumber(MagicManager.m_skillTbl[vv].star)
                end
            else
                curStarLv = 0
            end
        end
        -- 将符合条件的属性信息和作用号值加入table
        -- if curStarLv >= 0 then
            local needStarVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas",v.id, "star"), "|")
            local descVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas",v.id, "desc"), "|")
            local numVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas",v.id, "value"), "|")
            local typeVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas",v.id, "type"), "|")

            -- local effectVec = string.split(CCCommonUtilsForLua:getPropById(v.id, "effect_id"), "|")
            for kk,vv in ipairs(needStarVec) do
                -- if tonumber(vv) <= curStarLv then -- 需求，展示所有属性，包括0数值的属性
                    local listObj = {}
                    if descVec[kk] == nil or numVec[kk] == nil or typeVec[kk] == nil then 
                        break
                    end
                    listObj.desc = descVec[kk]
                    listObj.num = numVec[kk]
                    if tonumber(vv) > curStarLv then
                        listObj.num = 0.0
                    end
                    listObj.type = typeVec[kk]
                    
                    local isExist = false
                    for kkk,vvv in pairs(MagicManager.m_atlasPropTbl) do 
                        if vvv.desc == descVec[kk] then 
                            if tonumber(vv) <= curStarLv then
                                vvv.num = tostring(tonumber(vvv.num) + tonumber(numVec[kk]))
                            end
                            isExist = true
                            break
                        end
                    end
                    if isExist == false then 
                        MagicManager.m_atlasPropTbl[#MagicManager.m_atlasPropTbl+1] = listObj
                    end
                    -- effectTmp = string.split(effectVec[kk],";")
                    -- for key,effectNum in pairs(effectTmp) do
                        -- if MagicManager.m_atlasEffectTbl[tonumber(effectNum)] == nil then 
                        --     MagicManager.m_atlasEffectTbl[tonumber(effectNum)] = tonumber(numVec[kk])
                        -- else
                        --     MagicManager.m_atlasEffectTbl[tonumber(effectNum)] = tonumber(numVec[kk]) + MagicManager.m_atlasEffectTbl[tonumber(effectNum)]
                        -- end
                    -- end

                -- end
            end
        -- end

    end

    if MagicManager.m_sumAtlasTbl then
        for k,v in pairs(MagicManager.m_atlasPropTbl) do
            v.max = MagicManager.m_sumAtlasTbl[v.desc]
        end
    end
    -- dump(MagicManager.m_atlasEffectTbl, "MagicManager:refreshAtlasInfo m_atlasEffectTbl")
    -- dump(MagicManager.m_atlasPropTbl, "MagicManager:refreshAtlasInfo m_atlasPropTbl")
end

function MagicManager.createMagicHead(id)
	
end

function MagicManager.createMagicBody(id)
	
end

function MagicManager.purge()
    MagicManager.m_skillTbl = nil
	MagicManager.MagicInfo = nil
    MagicManager.m_EffectAtlasTbl = {}
    MagicManager.m_EffectTbl = {}
    MagicManager.m_EffectCDTbl = {}
    MagicManager.m_EffectStarTbl = {}
    MagicManager.m_MagicWearInfo = {}
    MagicManager.m_MagicPosColorInfo = {}
    MagicManager.m_MagicStarMap = {}
end



function MagicManager.unLockWearByPos(posNum)
    local cmd = MagicWearUnlockCmd.create(posNum)
    cmd:send()
end

function MagicManager.updateWearByPos(posNum)
    local cmd = MagicWearUpdateCmd.create(posNum)
    cmd:send()
end

function MagicManager.getSkillInfoFromServer()
    local cmd = MagicBookInfoCmd.create()
    cmd:send()
end

function MagicManager.activeSkill(skillId)
    local cmd = MagicSkillActiveCmd.create(skillId)
    cmd:send()
end

function MagicManager.upLevelSkill(skillId, itemId, num)
    local cmd = MagicSkillUpLevelCmd.create(skillId, itemId, num)
    cmd:send()
end

function MagicManager.upStarSkill(skillId)
    local cmd = MagicSkillUpStarCmd.create(skillId)
    cmd:send()
end

function MagicManager.wearSkill(skillId, wearPos)
    local cmd = MagicWearCmd.create(skillId, wearPos)
    cmd:send()
end

function MagicManager.takeOffSkill(skillId)
    local cmd = MagicTakeOffCmd.create(skillId)
    cmd:send()
end

function MagicManager.getEffectValueByNum(num)
    local effectLevel = MagicManager.m_EffectTbl[num] or 0
    local effectStar = MagicManager.m_EffectStarTbl[num] or 0
    local effectAtlas = MagicManager.m_EffectAtlasTbl[num] or 0
    return effectLevel + effectStar + effectAtlas
end

function MagicManager.getStaffMethodById( skillColor, skillId )
    -- if tonumber(skillColor) == 5 then 
    local tempStaffGetId = CCCommonUtilsForLua:call("getPropByIdGroup", "magic_activation", skillId, "item_id")
    -- if tonumber(skillType) == 1 then
    --     tempStaffGetId = 213897
    -- elseif tonumber(skillType) == 2 then 
    --     tempStaffGetId = 213902
    -- elseif tonumber(skillType) == 3 then 
    --     tempStaffGetId = 213907
    -- elseif tonumber(skillType) == 4 then 
    --     tempStaffGetId = 213912
    -- elseif tonumber(skillType) == 5 then 
    --     tempStaffGetId = 213917
    -- end
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(atoi(tempStaffGetId)) -- 跳转魔法屋
    if view then
        PopupViewController:call("addPopupView", view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("176600"))
    end
    -- else
    --     local view = Drequire("game.magic.LuckDraw.MagicLuckDrawView"):create()
    --     PopupViewController:addPopupInView(view)
    -- end
end

--红点提示
function MagicManager.getTipsSkillTbl(  )
    for k,v in pairs(MagicManager.m_skillTbl) do
        local checkCanActiveById = checkCanActiveById(v.skillBaseId)
        local checkCanUpStarById = checkCanUpStarById(v.skillBaseId)
        local checkCanAwakenById = checkCanAwakenById(v.skillBaseId)
        if checkCanActiveById or checkCanUpStarById or checkCanAwakenById then
            if v.type and MagicManager.m_tipsSkillTbl[v.type] then
                local tempTbl = {}
                tempTbl["checkCanActiveById"] = checkCanActiveById
                tempTbl["checkCanUpStarById"] = checkCanUpStarById
                tempTbl["checkCanAwakenById"] = checkCanAwakenById
                MagicManager.m_tipsSkillTbl[v.type][k] = tempTbl
            else
                local tempTbl = {}
                tempTbl["checkCanActiveById"] = checkCanActiveById
                tempTbl["checkCanUpStarById"] = checkCanUpStarById
                tempTbl["checkCanAwakenById"] = checkCanAwakenById
                local seriesSkillTbl = {}
                seriesSkillTbl[k] = tempTbl
                MagicManager.m_tipsSkillTbl[v.type] = seriesSkillTbl
            end
        end
    end
    -- dump(MagicManager.m_tipsSkillTbl, "MagicManager.m_tipsSkillTbl")
    return MagicManager.m_tipsSkillTbl
end

function MagicManager.getSlotUpdateNextId( pos, color ) -- 获得升级槽位的id
    local magic_skill_assembly = CCCommonUtilsForLua:getGroupByKey("magic_skill_assembly")
    for k,v in pairs(magic_skill_assembly) do
        MyPrint("sdgfdgdgert", v.color, color, v.location, pos)
        if tonumber(v.color) == tonumber(color) + 1 and tonumber(v.location) == tonumber(pos) then
            return k
        end
    end
    return ""
end

-- 魔法觉醒
function MagicManager.setAwakeLv(nodeAwake, bgAwake, lvBgAwake, awakeLv, lvSprScale, bgAwakeShow)
    if CCCommonUtilsForLua:isFunOpenByKey("magic_level_max50") and atoi(awakeLv) > 0 then
        nodeAwake:setVisible(true)
        if bgAwakeShow then
            bgAwake:setVisible(true)
        end

        local bg = "BG_yingxiongpinzhikuang_bai.png"
        if atoi(awakeLv) > 0 then
            bg = "BG_yingxiongpinzhikuang_cheng.png"
        end
        
        local sfBg = CCLoadSprite:call("getSF", bg)
        if sfBg then
            bgAwake:setSpriteFrame(sfBg)
        end

        local picLv= string.format("equipment_strength_%d.png",atoi(awakeLv))
        local sfLv = CCLoadSprite:call("getSF", picLv)
        lvBgAwake:setScale(lvSprScale)
        if sfLv then
            lvBgAwake:setSpriteFrame(sfLv)
        end
    else
        nodeAwake:setVisible(false)
    end
end

function MagicManager.upAwakenSkill(skillId)
    utils.requestServer( 'magic.awaken', 
          {{"skillId",CCString:create(skillId)}}, nil, function ( tbl )
            tbl.hasAwaken = 1
            MagicManager:refreshInfo(tbl)
      end )
end

function MagicManager.getAwakenNeedItem(skillId, awakenTimes)
    local awaken_itemId = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", skillId, "awaken_itemId")
    local awaken_num = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", skillId, "awaken_num")
    local itemIdsStr = string.split(awaken_itemId, "|")[awakenTimes]
    local numsStr = string.split(awaken_num, "|")[awakenTimes]
    local itemId = ""
    local num = 0
    if itemIdsStr and numsStr then
        itemId = string.split(itemIdsStr, ";")[1]
        num = atoi(string.split(numsStr, ";")[1])
    end
    return itemId,num
end

function MagicManager.getLevelUpExtItem(skillId, itemTbl)
    local material = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", skillId, "material")
    local itemIdsTbl = string.split(material, ";")
    for k, v in pairs(itemIdsTbl or {}) do
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if tinfo ~= nil then
            for kk, vv in pairs (MagicManager.m_skillTbl or {}) do
                if vv.item_id == v 
                and atoi(vv.star) == 5 then
                    local tempTbl = {}
                    tempTbl["itemId"] = tonumber(v)
                    tempTbl["itemNum"] = tinfo:call("getCNT")
                    tempTbl["para"] = tonumber(CCCommonUtilsForLua:call("getPropById", v, "para2"))
                    tempTbl["extItem"] = 2
                    table.insert(itemTbl, tempTbl)
                end
            end
        end
    end

    local extMaterial = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", skillId, "material_2")
    local extItemIdsTbl = string.split(extMaterial, ";")
    for k, v in pairs(extItemIdsTbl or {}) do
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if tinfo ~= nil then
            local tempTbl = {}
            tempTbl["itemId"] = tonumber(v)
            tempTbl["itemNum"] = tinfo:call("getCNT")
            tempTbl["para"] = tonumber(CCCommonUtilsForLua:call("getPropById", v, "para"))
            tempTbl["extItem"] = 0
            table.insert(itemTbl, tempTbl)
        end
    end

    return itemTbl
end

function MagicManager.getMaxSumEffectValue(effectId)
    local valueMax = 0
    if CCCommonUtilsForLua:isFunOpenByKey("magic_level_max50") then
        for k, v in pairs (MagicManager.m_skillTbl or {}) do
            if v.effect_awake and v.effect then
                local effectStr = v.effect
                if v.awaken > 0 then
                    effectStr = v.effect_awake
                end
                local tempSumDetailTbl = string.split(effectStr, "|")
                for k=1, #tempSumDetailTbl do
                    local tempSumTbl = string.split(tempSumDetailTbl[k], ";")
                    if effectId == tempSumTbl[1] then
                        if v.awaken == 0 then
                            valueMax = valueMax + tonumber(tempSumTbl[2])
                        else
                            valueMax = valueMax + tonumber(tempSumTbl[v.awaken+1])
                        end
                    end
                end
            end
        end
    else
        valueMax = MagicManager.m_sumDetailTbl[tonumber(effectId)]
    end
    
    return valueMax
end

function MagicManager.closeItemGetMethodViewFunction(closeFun)
    local saveTime = cc.UserDefault:getInstance():getStringForKey("LOCALKEY_MAGIC_PUSH", "")
    if saveTime ~= "" then
        saveTime = tonumber(saveTime)
        local curTime = getTimeStamp()
        if curTime < saveTime then
            closeFun()
            return
        end
    end

    local params = {strTip = getLang("683178"), 
                    strCheckIsNotShowToday = "LOCALKEY_MAGIC_PUSH",
                    onOkChkCallback = closeFun}
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
    PopupViewController:addPopupView(view)
end

function MagicManager.getMagicPushLevel()
    return CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "magic_push", "k1")
end

function MagicManager.canPushMagic(skillId)
    local canPush = false
    local color = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", skillId, "color")
    if atoi(color) >= atoi(MagicManager.getMagicPushLevel()) then
        canPush = true
    end
    return canPush
end

return MagicManager

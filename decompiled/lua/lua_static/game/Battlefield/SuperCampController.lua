
local SuperCampController = class("SuperCampController")
SuperCampController.__index = SuperCampController


local WorldGetDetailCmd = class("WorldGetDetailCmd", LuaCommandBase)
function WorldGetDetailCmd.req(point, serverId)
    -- Dprint('WorldGetDetailCmd.req', point, serverId)
	local ret = WorldGetDetailCmd.new()
	ret:initWithName("world.get.detail")
	ret:putParam("point", CCInteger:create(point))
	ret:putParam("serverId", CCInteger:create(serverId))
    ret:send()
end

function WorldGetDetailCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    SuperCampController.getInstance().teamCount = flag.teamCount
	return true
end

----------------------------------------------------------
function SuperCampController.getInstance()
    if not _SuperCampController_instance then
        _SuperCampController_instance = SuperCampController.new()
    end
    return _SuperCampController_instance
end

function SuperCampController:ctor()

end

function SuperCampController:setData(data)
    self.lastAttackTimes = tonumber(data.remain_time)
    self.totalAttackTimes = tonumber(data.total_time)
    XEvtTimer:post("SuperCampController.lastAttackTimes.changed")
end

function SuperCampController:getLastAttackTimes()
    return self.lastAttackTimes
end

function SuperCampController:getTotalAttackTImes()
    return self.totalAttackTimes
end

function SuperCampController:getCampSkinConfig()
    local SuperCampSkinActId = "57418"
    local ActCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local pack
    local ani
    if ActCtl and ActCtl:isActivityOpenById(SuperCampSkinActId) then
        pack = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", SuperCampSkinActId, "pack")
        ani = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", SuperCampSkinActId, "ani")
    end
    if not (pack and ani and #pack > 0 and #ani > 0) then
        pack = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp", "k1")
        ani = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp", "k2")
    end
    
    if not pack or #pack == 0 then
        pack = "SuperCamp_face"
    end
    if not ani or #ani == 0 then
        ani = "SuperCamp_face_out"
    end
    return pack, ani
end

function SuperCampController:getMarchItemId()
    local itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp", "k3")
    if not itemId or itemId == "" then
        itemId = "213739"
    end
    return itemId
end

function SuperCampController:reqAttackLastTimes()
    Drequire("game.command.GetSuperCampAttackLastCmd"):create(function (data)
        self:setData(data)
    end):send()
end

function SuperCampController:reqCityInfo(point, serverId)
    self.teamCount = 0
    WorldGetDetailCmd.req(point, serverId)
end

function SuperCampController:getNpcSoldierTbl(data)
    local rateTbl = {}
    local npcTbl = string.split(data, "|")
    local soldierTbl = {}
    for k, v in ipairs(npcTbl) do
        local tmpTbl = string.split(v, ";")
        if soldierTbl[tmpTbl[1]] then
            soldierTbl[tmpTbl[1]] = soldierTbl[tmpTbl[1]] + atoi(tmpTbl[2])
        else
            soldierTbl[tmpTbl[1]] = atoi(tmpTbl[2])
        end
    end
    return soldierTbl
end

function SuperCampController:getMaxRateSoldierType(soldierTbl)
    local armyTypes = {0, 0, 0, 0};
     local total = 0
    for key, value in pairs(soldierTbl) do
        if value > 0 then
            total = total + value
            
            local arm = CCCommonUtilsForLua:getPropById(key, "arm");
            local armType = tonumber(arm)
            -- 步兵
            if (armType == ArmEnumType.ARM_BU or armType == ArmEnumType.ARM_QIANG) then
                armyTypes[1] = armyTypes[1] + value
            end
            
            -- 骑兵
            if (armType == ArmEnumType.ARM_RIDE or armType == ArmEnumType.ARM_RIDE_SHE) then
                armyTypes[2] = armyTypes[2] + value
            end
            
            -- 弓兵
            if (armType == ArmEnumType.ARM_GONG or armType == ArmEnumType.ARM_NU) then
               armyTypes[3] = armyTypes[3] + value
            end

            -- 车兵
            if (armType == ArmEnumType.ARM_TOU_SHI_BING or armType == ArmEnumType.ARM_CHE) then
                armyTypes[4] = armyTypes[4] + value
            end
        end
    end

    local maxPer = 0
    local maxPerType = 1
    for i = 1, 4 do   
       local per = 0
       if total > 0 then 
           per = armyTypes[i] / total * 100
           per = math.floor(per)
           if per > maxPer then
                maxPer = per
                maxPerType = i
           end
       end
   end  

   local type = {1,3,5,7}
    for i = 1, 4 do
        if maxPerType == i then 
            maxPerType  = type[i]
            break
        end
    end    

   return maxPerType
end

return SuperCampController

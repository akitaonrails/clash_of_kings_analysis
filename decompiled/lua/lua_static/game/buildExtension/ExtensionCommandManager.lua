--@Description: 实现建筑扩建的各种协议
--@Author: HanXiaoQiang
--@Date: 2019-07-17 19:05:05
local ExtensionCommandManager = class("ExtensionCommandManager")
--获取建筑部件信息
local GetBuildExtensionCmd = class("GetBuildExtensionCmd",LuaCommandBase)
function GetBuildExtensionCmd.req(buildUuid)
    local ret = GetBuildExtensionCmd.new()    
    ret:initWithName("buidlingextension.info")
    ret:putParam("uuid",CCString:create(buildUuid))
    ret:send()
end
function GetBuildExtensionCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ExtensionDataController:responseBuildTotalInfo(tbl)
    return true
end

--建筑部件扩建,build_type 建造类型 1 普通 2 金币立即完成 3 物品立即完成 type扩建部位
local DoBuildExtensionBuildCmd = class("DoBuildExtensionBuildCmd",LuaCommandBase)
function DoBuildExtensionBuildCmd.req(buildUuid,type,build_type)
    local ret = DoBuildExtensionBuildCmd.new()    
    ret:initWithName("buidlingextension.build")
    ret:putParam("uuid",CCString:create(buildUuid))
    ret:putParam("build_type",CCInteger:create(build_type))
    ret:putParam("type",CCInteger:create(type))
    ret.build_type = build_type
    ret:send()
end
function DoBuildExtensionBuildCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    tbl.build_type = self.build_type
    DataController.ExtensionDataController:responseLevelUpData(tbl)
    return true
end

--扩建中加速 2 金币立即完成 3 物品加速 type扩建部位
local SpeedUpExtensionBuildCmd = class("SpeedUpExtensionBuildCmd",LuaCommandBase)
function SpeedUpExtensionBuildCmd.req(buildUuid,type,build_type,goodsStr)
    local ret = SpeedUpExtensionBuildCmd.new()    
    ret:initWithName("buidlingextension.speed")
    ret:putParam("uuid",CCString:create(buildUuid))
    ret:putParam("build_type",CCInteger:create(build_type))
    ret:putParam("type",CCInteger:create(type))
    if build_type == 3 then
        ret:putParam("item",CCString:create(goodsStr))
    end
    ret:send()
end
function SpeedUpExtensionBuildCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ExtensionDataController:responseLevelUpData(tbl)
    DataController.ExtensionDataController:syncExtensionData(tbl)
    return true
end

--建筑部件改造, type扩建部位
local DoRenovationBuildCmd = class("DoRenovationBuildCmd",LuaCommandBase)
function DoRenovationBuildCmd.req(buildUuid,type,res_type)
    local ret = DoRenovationBuildCmd.new()    
    ret:initWithName("buidlingextension.reconstruct")
    ret:putParam("uuid",CCString:create(buildUuid))
    ret:putParam("type",CCInteger:create(type))
    ret:putParam("res_type",CCInteger:create(res_type))
    ret:send()
end
function DoRenovationBuildCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ExtensionDataController:parseExtensionRenovation(tbl)
    return true
end

--请求资源扩建提成信息
local ReqExtensionResourceValuesCmd = class("ReqExtensionResourceValuesCmd",LuaCommandBase)
function ReqExtensionResourceValuesCmd.req()
    local ret = ReqExtensionResourceValuesCmd.new()
    ret:initWithName("buidlingextension.resEffect")
    ret:send()
end

function ReqExtensionResourceValuesCmd:handleReceive(dict)    
    local tbl = self:parseMsg(dict)
    -- dump(tbl,"hxq ReqExtensionResourceValuesCmd:handleReceive....")
    if type(tbl)=='boolean' then
        return tbl
    end
    if tbl.res_effect then
        DataController.ExtensionDataController:onPushResourceValues(tbl.res_effect)
    end
    return true
end

--改造重置
local DoRenovationResetCmd = class("DoRenovationResetCmd",LuaCommandBase)
function DoRenovationResetCmd.req(buildUuid, type)
    local ret = DoRenovationResetCmd.new()    
    ret:initWithName("buidlingextension.returnMaterial")
    ret:putParam("uuid",CCString:create(buildUuid))
    ret:putParam("type",CCInteger:create(type))
    ret:send()
end
function DoRenovationResetCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ExtensionDataController:reqBuildInfoByUuid(tbl.infoDic.uuid)
    return true
end

-----------------------------------------------------------------------------
--获取建筑部件信息
function ExtensionCommandManager:getBuildExtensionInfo(buildUuid)
    GetBuildExtensionCmd.req(buildUuid)
end
--正常扩建建筑
function ExtensionCommandManager:doNormalBuildAction(buildUuid,type)
    DoBuildExtensionBuildCmd.req(buildUuid,type,1)
end
--金币一键扩建(非扩建中)
function ExtensionCommandManager:doFinishBuildActionByGold(buildUuid,type)
    DoBuildExtensionBuildCmd.req(buildUuid,type,2)
end
--金币一键加速(扩建中)
function ExtensionCommandManager:goldSpeedUpExtension(buildUuid,type)
    SpeedUpExtensionBuildCmd.req(buildUuid,type,2)
end
--道具加速
function ExtensionCommandManager:goodsSpeedUpExtension(buildUuid,type,goodsStr)
    if goodsStr and goodsStr ~= "" then
        SpeedUpExtensionBuildCmd.req(buildUuid,type,3,goodsStr)
    end
end
--请求改造
function ExtensionCommandManager:renovationExtensionPart(buildUuid,type,res_type)
    if res_type then
        DoRenovationBuildCmd.req(buildUuid,type,tonumber(res_type))
    end
end

--请求扩建
function ExtensionCommandManager:reqExtensionResourceEffInfo()
    ReqExtensionResourceValuesCmd.req()
end

--改造重置
function ExtensionCommandManager:doRenovationReset(buildUuid, type)
    DoRenovationResetCmd.req(buildUuid, type)
end

return ExtensionCommandManager
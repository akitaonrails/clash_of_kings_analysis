local ArmamentCommands = class("ArmamentCommands")
---------------------------armament COMMANDS------------------------------
--armament.make	制造军械
--[[ 
armamentId	String	想要制造的道具id
num			int		制造数量
gold		bool	是否用金币购买资源
]]
local ReqArmamentMakeCMD = class("ReqArmamentMakeCMD",LuaCommandBase)
function ReqArmamentMakeCMD.req(armamentId,num,gold)
local ret = ReqArmamentMakeCMD.new()    
    ret:initWithName("armament.make")
    ret:putParam("armamentId",CCString:create(armamentId))
    ret:putParam("num",CCInteger:create(num))
    ret:putParam("gold",CCBool:create(gold))
    ret:send()
end
function ReqArmamentMakeCMD:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ArmamentController:responseArmamentMake(tbl,params)
    return true
end

--[[ 
armament.makeImmediately	立即制造军械（金币秒或者一键加速）
参数
armamentId	String	想要制造的道具id
num			int		制造数量
items		String	一键加速道具，不发或者空串表示用金币秒时间，道具格式：道具1;数量1|道具2;数量2|...|道具n;数量n
]]
local ReqArmamentQuickMakeCMD = class("ReqArmamentQuickMakeCMD",LuaCommandBase)
function ReqArmamentQuickMakeCMD.req(armamentId,num,items)
    local ret = ReqArmamentQuickMakeCMD.new()    
    ret:initWithName("armament.makeImmediately")
    ret:putParam("armamentId",CCString:create(armamentId))
    ret:putParam("num",CCInteger:create(num))
    if items and items ~= "" then
        ret:putParam("items",CCString:create(items))
    end
    ret:send()
end
function ReqArmamentQuickMakeCMD:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ArmamentController:responseArmamentMake(tbl,params)
    return true
end


--[[ 
    armament.improve	部队强化
	armyId		String	新兵种id
	num			int		数量
	返回
	oldArmyId	String	作为材料的部队id
	oldArmyFree	int		作为材料的部队空闲数量
	queue		object	队列信息（和造兵一致）
	finish		long	制造结束时间（毫秒）
	gold		long	玩家金币数（不花金币就不传）
]]
local ReqImproveArmyCMD = class("ReqImproveArmyCMD",LuaCommandBase)
function ReqImproveArmyCMD.req(armyId,num)
    local ret = ReqImproveArmyCMD.new()    
    ret:initWithName("armament.improve")
    ret:putParam("armyId",CCString:create(armyId))
    ret:putParam("num",CCInteger:create(num))
    ret:send()
end
function ReqImproveArmyCMD:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ArmyReformController:responseArmyImprove(tbl,params)
    return true
end

--[[ armament.improveImmediately	立即强化部队（金币秒或者一键加速）
	参数
	armyId		String	新兵种id
	num			int		数量
	items		String	一键加速道具，不发或者空串表示用金币秒时间，道具格式：道具1;数量1|道具2;数量2|...|道具n;数量n
	返回
	armyId		String	新部队id
	free		int		玩家新部队空闲数量
	gold		long	玩家金币数（不花金币就不传）
    各种资源信息		和造兵一样，粮木铁银之类的	 
]]
local ReqArmyQuickImproveCMD = class("ReqArmyQuickImproveCMD",LuaCommandBase)
function ReqArmyQuickImproveCMD.req(armyId,num,items)
    local ret = ReqArmyQuickImproveCMD.new()    
    ret:initWithName("armament.improveImmediately")
    ret:putParam("armyId",CCString:create(armyId))
    ret:putParam("num",CCInteger:create(num))
    if items and items ~= "" then
        ret:putParam("items",CCString:create(items))
    end
    ret:send()
end
function ReqArmyQuickImproveCMD:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ArmyReformController:responseArmyImprove(tbl,params)
    return true
end

--[[ armament.apparel	强化部队（新版协议不走队列）
	参数
	armyId		String	新兵种id
	num			int		数量
	返回
	armyArray(array)  改变的兵种信息
        id(String)  兵种id
        num(int)  在城里的数量	 
]]
local ReqArmyApparelCMD = class("ReqArmyApparelCMD",LuaCommandBase)
function ReqArmyApparelCMD.req(armyId, num)
    local ret = ReqArmyApparelCMD.new()    
    ret:initWithName("armament.apparel")
    ret:putParam("armyId",CCString:create(armyId))
    ret:putParam("num",CCInteger:create(num))
    ret:send()
end
function ReqArmyApparelCMD:handleReceive(dict)
    local tbl,params = self:parseMsg(dict, true)
    if type(tbl)=='boolean' then
        return tbl
    end
    DataController.ArmyReformController:responseArmyImprove(tbl,params)
    return true
end

---------------------------armament COMMANDS------------------------------
--锻造器件
function ArmamentCommands:reqMakeArmament(armamentId,num,gold)
    ReqArmamentMakeCMD.req(armamentId,num,gold)
end
--快速锻造
function ArmamentCommands:reqQuickMakeArmament(armamentId,num,items)
    ReqArmamentQuickMakeCMD.req(armamentId,num,items)
end

--士兵改造
function ArmamentCommands:reqArmyImprove(armyId,num)
    ReqImproveArmyCMD.req(armyId,num)
end

--快速改造
function ArmamentCommands:reqArmyQuickImprove(armyId,num,items)
    ReqArmyQuickImproveCMD.req(armyId,num,items)
end

--新版士兵改造 不走队列
function ArmamentCommands:reqArmyApparel(armyId, num)
    ReqArmyApparelCMD.req(armyId,num)
end

return ArmamentCommands
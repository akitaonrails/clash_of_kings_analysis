--@Description: 奇迹保卫战活动数据
--@Author: HanXiaoQiang
--@Date: 2019-12-20 14:14:47
--@LastEditTime: 2019-12-20 14:15:16
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceActObj = class("CiviMiracleDefenceActObj", function ()return ActivityEventObjForLua:call("create") end)

function CiviMiracleDefenceActObj.create( params )
	local ret = CiviMiracleDefenceActObj.new()
    if ret:init(params) == false then
		ret = nil
    end
	return ret
end

-- 可重载
function CiviMiracleDefenceActObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    self.stage = CiviMiracleConstData.StageType.Invalid
    if params:objectForKey("state") then     
        self.stage = params:valueForKey("state"):intValue()
        -- dump(self.stage,"hxqq CiviMiracleDefenceActObj:parse stage is ")
        --向后台请求下最新数据
        DataController.CiviMiracleDefenceController:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[1])             
    end
end

--阶段
function CiviMiracleDefenceActObj:getCurActivityStageAndLeftTime( )
    return self:getNormalCurActivityStageAndLeftTime()
end

--倒计时显示
function CiviMiracleDefenceActObj:getGameTickStr()
    local showDialog = ""
    if self.stage == CiviMiracleConstData.StageType.Invalid then
        dump("~~~~~~~~~~~~~~hxq CiviMiracleDefenceActObj:getGameTickStr 奇迹保卫战阶段无效~~~~~~~~~~~~~~~")
        return self:getNormalGameTickStr()
    end

    if self.stage == CiviMiracleConstData.StageType.Prepare then
        showDialog = "10300007" --准备期
    elseif self.stage == CiviMiracleConstData.StageType.Sign then
        showDialog = "10300008" --报名期
    else
        showDialog = "10300009" --结算期
    end

    local now = GlobalData:call("getWorldTime")
    local remain = 0
    local endTime = atoi(self:getProperty("endTime"))
    remain = endTime - now
    if remain > 0 then
        return getLang(showDialog)..":"..format_time(remain)
    else
        return self:getNormalGameTickStr()
    end
end

function CiviMiracleDefenceActObj:requestActivityDetail( )
    
end

return CiviMiracleDefenceActObj
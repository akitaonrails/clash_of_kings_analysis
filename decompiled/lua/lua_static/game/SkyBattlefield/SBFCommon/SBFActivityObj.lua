local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
local clasNameTbl = {
	[0] = '52248054', --=关闭
	[1] = '52248054', --=备战
	[2] = '52248050', --=宣战
	[3] = '52248051', --=公示
	[4] = '52248052', --=纷争
	[5] = '52248053', --=结算
	[6] = '52248055', --=冲刺
	[7] = '52248056', --=兑换
}
local SBFActivityObj = class("SBFActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function SBFActivityObj.create( params )
    -- if not FactionCtrlIns:isFactionOpen() then
    --     return nil
    -- end
	local ret = SBFActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

function SBFActivityObj:init(params)
	self:parse(params)

	return true
end

function SBFActivityObj:parse( params )
	ActivityEventObjForLua.parse(self, params)
end

function SBFActivityObj:getCurActivityStageAndLeftTime( )
	if SBFCampCtrl.getInstance():checkCanShowView() then
		return ActivityStage.ActivityStage_Running, -1
	else
		return ActivityStage.ActivityStage_Preparing, -1
	end
end

function SBFActivityObj:getGameTickStr( )
	local strTurn = getLang("52248024")
	local state = SBFCampCtrl.getInstance().m_subFSM
	if SBFCampCtrl.getInstance().m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT then
		state = SkyStageType.SKY_SEASON -- 赛季阶段 小阶段服务器取不到 客户端通过判断大阶段写死
	end
	local curStage = SBFCampCtrl.getInstance():getDetailById(state)
    if curStage == nil then
        return
    end
	local stepName = getLang(curStage.name) 
	local tickStr = string.join("",getLang("52248025"), stepName)
	if SBFCampCtrl.getInstance().m_subFSM > SkyStageType.SKY_ELECT and SBFCampCtrl.getInstance().m_subFSM <= SkyStageType.SKY_RESULT then
		tickStr = string.join("", strTurn, tostring(SBFCampCtrl.getInstance().m_loop), "/", tostring(SBFCampCtrl.getInstance().m_maxLoop), "  ", getLang("52248025"), stepName)
	end
	
	return tickStr
end

function SBFActivityObj:requestActivityDetail(  )
	local dataInfo = FactionCtrlIns:getFactionKingdomInfoData()
	if table_is_empty(dataInfo) then
		FactionCtrlIns:reqSerClashKingdomInfo()
	end
end

function SBFActivityObj:getIconFrame()
	local sprName =  SBFCampCtrl.getInstance():getStateViewEnterSprName()..".png"
	return utils.getSafeSpriteFrame(sprName,sprName)
end

return SBFActivityObj
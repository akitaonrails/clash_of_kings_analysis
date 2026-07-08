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
local FactionKindomActivityObj = class("FactionKindomActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function FactionKindomActivityObj.create( params )
    if not FactionCtrlIns:isFactionOpen() then
        return nil
    end
	local ret = FactionKindomActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

function FactionKindomActivityObj:init(params)
	self:parse(params)

	return true
end

function FactionKindomActivityObj:parse( params )
	ActivityEventObjForLua.parse(self, params)
end

function FactionKindomActivityObj:getCurActivityStageAndLeftTime( )
	if FactionCtrlIns:checkCanShowView() then
		return ActivityStage.ActivityStage_Running, -1
	else
		return ActivityStage.ActivityStage_Preparing, -1
	end
end

function FactionKindomActivityObj:getGameTickStr( )
	local strTurn = getLang("52248024")
	local curFactionState = FactionCtrlIns:getFactionState()
	local stepName = getLang(clasNameTbl[curFactionState]) 
	local tickStr = string.join("", strTurn, tostring(FactionCtrlIns.factionCurTurn), "/", tostring(FactionCtrlIns.factionMaxTurn), "  ", getLang("52248025"), stepName)
	return tickStr
end

function FactionKindomActivityObj:requestActivityDetail(  )
	local dataInfo = FactionCtrlIns:getFactionKingdomInfoData()
	if table_is_empty(dataInfo) then
		FactionCtrlIns:reqSerClashKingdomInfo()
	end
end

function FactionKindomActivityObj:getIconFrame()
	local sprName = FactionCtrlIns:getStateViewEnterSprName()
	return utils.getSafeSpriteFrame(sprName, "dragonBattleBtn.png")
end

return FactionKindomActivityObj
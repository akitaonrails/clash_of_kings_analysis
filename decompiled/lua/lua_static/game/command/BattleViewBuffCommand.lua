-- 获取出征界面增益信息
local BattleViewBuffCommand = class("BattleViewBuffCommand", LuaCommandBase)

function BattleViewBuffCommand.create(params)
    local cmd = BattleViewBuffCommand.new()
    cmd:initWithName("show.premarch.status")
    if params.point then
        cmd:putParam("point", CCInteger:create(atoi(params.point)))
    end

    if params.type then
        cmd:putParam("type", CCInteger:create(atoi(params.type)))
    end

    if params.generalId then
        cmd:putParam("generalId", CCString:create(params.generalId))
    end

    if params.petDragonUid then
        cmd:putParam("petDragonUid", CCString:create(params.petDragonUid))
    end

    if params.aormationId then
        cmd:putParam("aormationId", CCString:create(params.aormationId))
        if isFunOpenByKey('formation_train') then
            local formationTrain = tonumber(params.aormationId)
            if formationTrain then
                cmd:putParam("formationTrain", CCInteger:create(formationTrain))
            end
        end
    end
    if not string.isNilOrEmpty(params.battleBookUuid)  then
        cmd:putParam("battleBookUuid", CCString:create(params.battleBookUuid))
    end
    -- 集结
    cmd:putParam("isRally", CCBool:create(params.isRally or false))
    -- 超级集结
    cmd:putParam("isSuperRally", CCBool:create(params.isSuperRally or false))

    -- 兵力
    if params.soldierDict then
        cmd:putParam("soldiers", params.soldierDict)
    end

    -- 是否为全兵部署
    if params.isOpenAllDeployed then
        cmd:putParam("isOpenAllDeployed", CCBool:create(params.isOpenAllDeployed))
    end

	return cmd
end

function BattleViewBuffCommand:handleReceive( dict )
    -- dump(dictToLuaTable(dict), "BattleViewBuffCommand dict")
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end
    
    require("game.controller.BattleViewActiveBuffController").getInstance():updateBuffInfo(params)
	CCSafeNotificationCenter:postNotification(MessageType.MSG_BATTLE_VIEW_BUFF)

	return true
end

return BattleViewBuffCommand

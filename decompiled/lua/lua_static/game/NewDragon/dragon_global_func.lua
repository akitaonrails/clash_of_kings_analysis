function getDragonEffectById(effectId)
	local ret = DragonManager.getDragonBuffByEffNum(effectId)
	return ret
end

function getDragonInfoByBaseId(baseId)
	local dragonInfo = DragonManager.getDragonInfoByBaseId(baseId)

	local dict = luaToDict(dragonInfo)
    return dict
end

function speedUpDragonEgg(dragonBaseId, itemUuid, itemCount)
	local dragonInfo = DragonManager.getDragonInfoByBaseId(dragonBaseId)
	if dragonInfo == nil then
		return
	end

	DragonManager.speedUpDragonEgg(dragonInfo.uuid, itemUuid, itemCount)
end
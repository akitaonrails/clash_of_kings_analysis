function createDragonSkillNode(params)
	local path = "game.dragon.DragonSkillNode"
    package.loaded[path] = nil

    return require(path):create(params)
end

function createDragonSkillNodeWithUp(params)
	local path = "game.dragon.DragonSkillNodeWithUp"
    package.loaded[path] = nil

    return require(path):create(params)
end
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Icon")
local Christ_2019Icon = class("Christ_2019Icon", superClass)

function Christ_2019Icon.create(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", require("game.activity.Christ_2019.Christ_2019Mgr").getInstance():getDynRes())
	local view = Christ_2019Icon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function Christ_2019Icon:getMgrIns(  )
	return require("game.activity.Christ_2019.Christ_2019Mgr").getInstance()
end

return Christ_2019Icon
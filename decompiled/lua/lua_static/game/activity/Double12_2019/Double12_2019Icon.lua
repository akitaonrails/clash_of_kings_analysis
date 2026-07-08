local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Icon")
local Double12_2019Icon = class("Double12_2019Icon", superClass)

function Double12_2019Icon.create(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", require("game.activity.Double12_2019.Double12_2019Mgr").getInstance():getDynRes())
	local view = Double12_2019Icon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function Double12_2019Icon:getMgrIns(  )
	return require("game.activity.Double12_2019.Double12_2019Mgr").getInstance()
end

return Double12_2019Icon
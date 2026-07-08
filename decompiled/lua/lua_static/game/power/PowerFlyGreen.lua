local PowerFly = Drequire("game.power.PowerFly")
local PowerFlyGreen = class("PowerFlyGreen", PowerFly)

function PowerFlyGreen:create(power)
	local view = PowerFlyGreen.new()
    Drequire("game.power.PowerFlyGreen_ui"):create(view, 0)
	if view:initView(power) then
		return view
	end
	return nil
end

return PowerFlyGreen
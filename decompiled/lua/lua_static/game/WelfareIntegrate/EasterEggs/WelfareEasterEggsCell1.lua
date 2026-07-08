local BaseCell = Drequire('game.FestivalActivities.FestivalActEasterEggsCell1')
local WelfareEasterEggsCell1 = class('WelfareEasterEggsCell1', BaseCell)

function WelfareEasterEggsCell1:create(  )
	local cell = WelfareEasterEggsCell1.new()
	CCBLoadFile('WelfareEasterEggsCell1', cell)
	cell:initView()
	return cell
end

return WelfareEasterEggsCell1
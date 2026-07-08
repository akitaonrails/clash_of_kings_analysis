local SamuraiMainCell = class("SamuraiMainCell", Drequire("game.FestivalActivities.FestivalActivitiesMainCell"))

local ccb_ui = "game.activity.SamuraiShodown.SamuraiMainCell_ui"
local max_title_witdh = 200

function SamuraiMainCell:create()
	local view = SamuraiMainCell.new(ccb_ui, max_title_witdh)
	if view:initView() then
		return view
	end
end

return SamuraiMainCell
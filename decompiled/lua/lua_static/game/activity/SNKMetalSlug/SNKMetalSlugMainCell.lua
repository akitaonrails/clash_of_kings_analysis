local SNKMetalSlugMainCell = class("SNKMetalSlugMainCell", Drequire("game.FestivalActivities.FestivalActivitiesMainCell"))

local ccb_ui = "game.activity.SNKMetalSlug.SNKMetalSlugMainCell_ui"
local max_title_witdh = 154

function SNKMetalSlugMainCell:create()
	local view = SNKMetalSlugMainCell.new(ccb_ui, max_title_witdh)
	if view:initView() then
		return view
	end
end

return SNKMetalSlugMainCell
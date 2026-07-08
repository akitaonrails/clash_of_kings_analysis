
local ActivityThreeYearPopupCell = class("ActivityThreeYearPopupCell", 
	function() 
		return cc.TableViewCell:create()
	end
)

function ActivityThreeYearPopupCell:create(data,index)
	MyPrint("-------call ActivityThreeYearPopupCell:create -----")
	local view = ActivityThreeYearPopupCell.new()
	Drequire("game.ThreeYearsActivity.HappyBag.ActivityThreeYearPopupCell_ui"):create(view)
	return view
end

return ActivityThreeYearPopupCell


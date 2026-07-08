-- @Author: tangwen
-- @Date:   2019-06-14 13:06:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 16:37:43

local RaceRewardIcon = class("RaceRewardIcon", function()
	return CCTableViewCell:create()
end)

function RaceRewardIcon:create()
	local view = RaceRewardIcon.new()
	Drequire("game.tournament.RaceRewardIcon_ui"):create(view, 0)
	return view
end

function RaceRewardIcon:refreshCell(info, idx)
	-- info = utils.jsonDecode( 
	-- 		[[
	-- 		{ 
	-- 		    "type"  	: "7",
	-- 		    "value" 	: {
	-- 		        "id"  	: "211095",
	-- 		        "num" 	: "13",
	-- 		    }
	-- 		}
	-- 		]])
	self.ui.m_iconSpNode:removeAllChildren()
    self.ui.m_iconNumLabel:setString("")
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
end

return RaceRewardIcon
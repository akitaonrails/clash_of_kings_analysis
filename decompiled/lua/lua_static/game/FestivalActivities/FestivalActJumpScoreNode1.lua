----------------
--寻宝热潮 界面
----------------
local FestivalActJumpScoreNode1 = class("FestivalActJumpScoreNode1", Drequire("game.FestivalActivities.FestivalActJumpScoreNode"))

local default_ccb_ui = "game.FestivalActivities.FestivalActJumpScoreNode1_ui"

function FestivalActJumpScoreNode1:create(actId, ccb_ui)
	local node = FestivalActJumpScoreNode1.new(actId, default_ccb_ui)
	if node:initNode() then return node end
end
function FestivalActJumpScoreNode1:initNode( )
     return true
end

function FestivalActJumpScoreNode1:onClickGo(pSender, event)
	local node = tolua.cast(pSender, "cc.Node")
	local tag = node and node:getTag() or 0
	--点击按钮打点
	local logKey = {"click_runningRing","click_treasureMap"}


    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para2")
	--local para2 = "57365|7;61"
	local jumpStr = string.split(para2,"|")
	if jumpStr[tag] then
		local jump = string.split(jumpStr[tag],";")
		if #jump > 1 then
			CCCommonUtilsForLua.jumpToTarget(jump[1],jump[2])
		else
			ActivityController.getInstance():openActUI(jump[1])
		end 
	

		
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
	end

end
return FestivalActJumpScoreNode1

local FestivalActivitiesAllianceBossNode = class("FestivalActivitiesAllianceBossNode", Drequire("game.FestivalActivities.FestivalActivitiesMonsterNode"))

local ccb_ui = "game.FestivalActivities.FestivalActivitiesAllianceBossNode_ui"

function FestivalActivitiesAllianceBossNode:create(actId)
	local node = FestivalActivitiesAllianceBossNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesAllianceBossNode:initNode()
	return true
end

function FestivalActivitiesAllianceBossNode:initNode( )
	dump("FestivalActivitiesAllianceBossNode override me+++")
	return true
end

function FestivalActivitiesAllianceBossNode:onEnter2( )
	dump(self.monsterCtl,"FestivalActivitiesAllianceBossNode onEnter2+++")
	if not self.monsterCtl.allianceBossRwdId and (self.actId == "57351" or self.actId == "57352") then
		local activityId = "57351" 
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    if playerInfo then
			dump(playerInfo:call("getRegCountry"), "FestivalActivitiesAllianceBossNode reg+++")
	    	if (playerInfo:call("getRegCountry") == "CN" or playerInfo:call("getRegCountry") == "TW") then
	    		activityId = "57352" 
	    	end	
	    end
	    self.monsterCtl.allianceBossRwdId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "para1")
	    dump(self.monsterCtl.allianceBossRwdId,"allianceBossRwdId+++")
	end
	if self.monsterCtl.allianceBossRwdId then
		local rwd = GlobalData:call("getCachedRewardData", self.monsterCtl.allianceBossRwdId)
	    dump(self.monsterCtl.allianceBossRwdId,"allianceBossRwdId+++2")
		if not rwd then
	    	dump(self.monsterCtl.allianceBossRwdId,"allianceBossRwdId+++3")
			local function onGetRewardDetailBack(ref)
				self:onGetRewardDetailBack2(ref)
			end
			local handler = self:registerHandler(onGetRewardDetailBack)
			CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
			CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK") 
	        GlobalData:call("checkAndRequestRewardData", self.monsterCtl.allianceBossRwdId)
	    else
	        rwd = arrayToLuaTable(rwd)
			self.ui:setTableViewDataSource("m_listTableView",rwd)
	    	dump(rwd,"allianceBossRwdId+++4",10)
		end
	end
end

function FestivalActivitiesAllianceBossNode:onExit2( )
	dump(self.monsterCtl,"FestivalActivitiesAllianceBossNode onExit2+++")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesAllianceBossNode:onGetRewardDetailBack2( ref )
	if ref then 
		local rewardId = ref:getCString() 
		if self.monsterCtl and self.monsterCtl.allianceBossRwdId == rewardId then
			local rwd = GlobalData:call("getCachedRewardData", rewardId)
	        rwd = arrayToLuaTable(rwd)
			self.ui:setTableViewDataSource("m_listTableView",rwd)
			CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
		end
	end
end

function FestivalActivitiesAllianceBossNode:updateUI()
	dump("FestivalActivitiesAllianceBossNode:updateUI+++")
	if self.monsterCtl and self.monsterCtl.allianceBossRwdId and (not self.monsterCtl.tblAllianceBossRwds) then 
		self.ui:setTableViewDataSource("m_listTableView", rwd)
	end
end

function FestivalActivitiesAllianceBossNode:onClickGoto()
	dump("FestivalActivitiesAllianceBossNode:onClickGoto+++")
	PopupViewController:call("forceClearAll", true)
	CCCommonUtilsForLua.jumpToTarget(106,nil)
end

return FestivalActivitiesAllianceBossNode
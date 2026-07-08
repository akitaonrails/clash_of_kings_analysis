local FesActInviteNewPlayerNode = class("FesActInviteNewPlayerNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerNode_ui"
-- if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
-- 	default_ccb_ui = "game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerNode_ui"
-- end
function FesActInviteNewPlayerNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function FesActInviteNewPlayerNode:create(actId, ccb_ui)
	local node = FesActInviteNewPlayerNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FesActInviteNewPlayerNode:initNode()

	dump("override me")
	return true
end

function FesActInviteNewPlayerNode:initBase()
	self.m_inviteNewPlayerCtl = require("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerController").getInstance()

	self.ui.m_redDotNode:setVisible(false)
end

function FesActInviteNewPlayerNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self.ui.m_listTableView:setTouchEnabled(false)
	self.ui.m_listTableView:setTouchEnabled(true)

	registerScriptObserver(self, self.updateRedDot, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
	self:updateRedDot()
end

function FesActInviteNewPlayerNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
end

function FesActInviteNewPlayerNode:updateUI()
	local data = self.m_inviteNewPlayerCtl:getData(self.actId)
	dump(data, "FesActInviteNewPlayerNode:updateUI~~~~")
	if not data then
		return
	end
	local listSize = cc.size(560, 470)
	local positionY = 0
	self.ui.m_listTableView:setContentSize(listSize)
	self.ui.m_listTableView:setPositionY(positionY)
	Drequire("Editor.TableViewSmoker"):createView(self.ui, "m_listTableView", "game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerCell", 1, 10, "FesActInviteNewPlayerCell")
	self.m_data = {}
	if data.isNewUser then --新玩家
		-- 激活码
		if data.code ~= "" then -- 有邀请码资格
			table.insert(self.m_data, {
				mType = "Pic",
				activityId = self.actId,
				isNewUser = data.isNewUser,
				useCode = data.useCode,
				code = data.code,
				inviteNum = data.inviteNum,
				inviteNumMax = data.inviteNumMax,
				parent = self.ui.m_listTableView,
			})
		else -- 无邀请码资格
			table.insert(self.m_data, {
				mType = "BuyCode",
				activityId = self.actId,
				isNewUser = data.isNewUser,
				useCode = data.useCode,
				code = data.code,
				inviteNum = data.inviteNum,
				inviteNumMax = data.inviteNumMax,
				parent = self.ui.m_listTableView,
			})
		end
		--绑定奖励展示
		if data.bindRewardId ~= "" then 
			table.insert(self.m_data, {
				mType = "BindReward",
				bindRewardId = data.bindRewardId,
				parent = self.ui.m_listTableView,
			})
		end
		if #data.taskBindArray > 0 then 
			table.insert(self.m_data, {
				mType = "BindTaskTips",
				parent = self.ui.m_listTableView,
			})
			local tempTbl1 = {}
		    local tempTbl2 = {}
		    local tempTbl3 = {}
		    for k, v in pairs(data.taskBindArray or {}) do
		        if v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) <= tonumber(v.taskProcessNum) then 
		            table.insert(tempTbl1, v) --已完成未领取
		        elseif v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) > tonumber(v.taskProcessNum) then 
		            table.insert(tempTbl2, v) --未完成
		        else
		            table.insert(tempTbl3, v) --已领取
		        end
		    end
		    function sortByTaskIndex(a,b)
		    	local indexA = CCCommonUtilsForLua:getPropByIdGroup("bind_tasks", a.taskId, "task_index")
		     	local indexB = CCCommonUtilsForLua:getPropByIdGroup("bind_tasks", b.taskId, "task_index")
		        return tonumber(indexA) < tonumber(indexB)
		    end
		    table.sort(tempTbl1, sortByTaskIndex)
		    table.sort(tempTbl2, sortByTaskIndex)
		    table.sort(tempTbl3, sortByTaskIndex)
		    for k,v in pairs(tempTbl1) do 
		        table.insert(self.m_data, {
					mType = "BindTask",
					data = v,
					activityId = self.actId,
				})
		    end
		    for k,v in pairs(tempTbl2) do 
		        table.insert(self.m_data, {
					mType = "BindTask",
					data = v,
					activityId = self.actId,
				})
		    end
		    for k,v in pairs(tempTbl3) do 
		        table.insert(self.m_data, {
					mType = "BindTask",
					data = v,
					activityId = self.actId,
				})
		    end
		end
	else--老玩家
		table.insert(self.m_data, {
			mType = "Pic",
			activityId = self.actId,
			isNewUser = data.isNewUser,
			useCode = data.useCode,
			code = data.code,
			inviteNum = data.inviteNum,
			inviteNumMax = data.inviteNumMax,
			parent = self.ui.m_listTableView,
		})
	end
	self.ui.m_listTableView:setBounceable(false)
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)

end

function FesActInviteNewPlayerNode:cellSizeForTable(tab, idx)
	if self.m_data[idx + 1].mType == "Pic" then
		if self.m_data[idx + 1].isNewUser then
			return 560, 560
		else
			return 560, 470
		end
	elseif self.m_data[idx + 1].mType == "BuyCode" then 
		return 560, 400
	elseif self.m_data[idx + 1].mType == "BindReward" then
		return 560, 140
	elseif self.m_data[idx + 1].mType == "BindTaskTips" then 
		return 560, 38
	elseif self.m_data[idx + 1].mType == "BindTask" then 
		return 560, 127
	elseif self.m_data[idx + 1].mType == "JumpCell" then 
		return 560, 140
	end
end

function FesActInviteNewPlayerNode:reqData()
	self.m_inviteNewPlayerCtl:reqData(self.actId)
end

function FesActInviteNewPlayerNode:onClickGoBtn(  )
	local view = Drequire("game.activity.CallFriends.CallFriendsPopupView"):create(self.actId)
	PopupViewController:addPopupInView(view)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
end

function FesActInviteNewPlayerNode:updateRedDot(ref)
	if ref then
		local tbl = dictToLuaTable(ref)
		if tbl.activityId ~= self.actId then
			return
		end
	end
	local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()
	local countNum = callFriendsCtrl.dotCount1
    			+ callFriendsCtrl.dotCount2
    			+ callFriendsCtrl.dotCount3
    if countNum > 0 then
    	self.ui.m_redDotNode:setVisible(true)
    	self.ui.m_redDotLabel:setString(tostring(countNum))
    else
    	self.ui.m_redDotNode:setVisible(false)
    end
end

return FesActInviteNewPlayerNode
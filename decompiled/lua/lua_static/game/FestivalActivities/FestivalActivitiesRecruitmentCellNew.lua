local FestivalActivitiesRecruitmentCellNew = class("FestivalActivitiesRecruitmentCellNew", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentCellNew_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentCellNew_v2_ui"
end

function FestivalActivitiesRecruitmentCellNew:create(activityId, info)
	local node = FestivalActivitiesRecruitmentCellNew.new()
	Drequire(default_ccb_ui):create(node, 0)
	if node:initNode(activityId, info)then
		return node
	end
end

function FestivalActivitiesRecruitmentCellNew:initNode(activityId, info)
	self:setData(activityId, info)

	return true
end

function FestivalActivitiesRecruitmentCellNew:setData(activityId, info)
	self.m_activityId = activityId
	self.m_info = info
	self.m_uid = self.m_info.uid
	self.m_name = self.m_info.name
	self:updateUI()
end

function FestivalActivitiesRecruitmentCellNew:onEnter()
	self:refreshRewardTip()
end

function FestivalActivitiesRecruitmentCellNew:onExit()
end

function FestivalActivitiesRecruitmentCellNew:refreshRewardTip()
	if atoi(self.m_info.friendAwardNum) > 0 then 
    	self.ui.m_tipsNode:setVisible(true)
    	self.ui.m_tipsNum:setString(self.m_info.friendAwardNum)
    else
    	self.ui.m_tipsNode:setVisible(false)
	end	
end

function FestivalActivitiesRecruitmentCellNew:updateUI()
	-- 标题

	local pic = self.m_info.friendPic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end


    local picfraId = ""
    if self.m_info.friendPicfraId and self.m_info.friendPicfraId ~= "" then 
        picfraId = self.m_info.friendPicfraId
    end

    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",self.m_info.friendUid, pic, picfraId, self.m_info.friendPicVer, 80)
    self.ui.m_headNode:addChild(head)
    if self.m_info.friendName then
	    self.ui.m_nameLabel:setString(self.m_info.friendName)
	end    

	if tonumber(self.m_info.friendIsOnline) == 0 then
		local dt = getWorldTime() - tonumber(self.m_info.friendOffLineTime)/1000
		local timeStr = ""
		local timedt = 0
		if dt >= 24 * 60 * 60 then
			timedt = dt / (24 * 60 * 60)
			timeStr = tostring(math.floor(timedt)) .. getLang("105592")
		elseif dt >= 60 * 60 then
			timedt = dt / (60 * 60)
			timeStr = tostring(math.floor(timedt)) .. getLang("105591")
		elseif dt >= 60 then
			timedt = dt/60
			timeStr = tostring(math.floor(timedt)) .. getLang("105590")
		else
			timeStr = "1" .. getLang("105590")
		end
		timeStr = timeStr .. " " .. getLang("105593")
		self.ui.m_statusLabel:setString(timeStr)
		self.ui.m_statusLabel:setColor(cc.c3b(222, 222, 222))
	else
		self.ui.m_statusLabel:setString(getLang("115242"))
		self.ui.m_statusLabel:setColor(cc.c3b(110, 222, 0))
	end
end

function FestivalActivitiesRecruitmentCellNew:onClickDetailBtn()
	-- PopupViewController:call("removeAllPopupView")	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentRewardView"):create(self.m_info, self.m_activityId)
	PopupViewController:addPopupInView(view)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
end



return FestivalActivitiesRecruitmentCellNew
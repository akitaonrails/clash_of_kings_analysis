--烟花排行榜cell
local  AllPeopleActCell = class(" AllPeopleActCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)
function  AllPeopleActCell:create()
	local cell =  AllPeopleActCell.new()
	return cell	
end
	
function  AllPeopleActCell:ctor()
	 Drequire("game.activity.AllPeopleActivity.AllPeopleActCell_ui"):create(self)
end


function  AllPeopleActCell:refreshCell(info , idx)
	
	self.info = info
	--奖励
	self:getRewardBack()
	--领奖按钮
	local now = getTimeStamp()
	self.ui.m_nodeBtn:setVisible(info.rewardId ~= nil and info.startTime and info.endTime and info.startTime <= now and now < info.endTime)
	self.ui.m_btnReward:setEnabled(info.state  and info.state == 0)
	self.ui.m_btnDesc:setString(info.state  and info.state == 1 and getLang("101312") or getLang("101313"))
	--内容
	self.ui.m_lbDesc:setString(getLang(info.desc))
	--时间
	if info.startTime and info.endTime then
	    local desc = ""
		if info.startTime <= now and now < info.endTime then
            if self.entry1 == nil then
				self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
					self:onUpdateTime(dt)
						end, 1, false))
			end
			self:onUpdateTime(0)
		elseif info.startTime > now then
			local startTime = os.date("%m.%d",info.startTime)
			local endTime = os.date("%m.%d",info.endTime)
			desc = table.concat({getLang("9461431"),startTime,"-",endTime})
		else
			desc = getLang("41576280")
			if self.entry1 then
				self:getScheduler():unscheduleScriptEntry(self.entry1)
				self.entry1 = nil
			end
		end
		self.ui.m_lbTime:setString(desc)
	end
    --名字
	self.ui.m_lbTitle:setString(getLang(info.title))
	--icon
	self.ui.m_nodePic:removeAllChildren()
	local iconSpr = nil
	if info.icon and info.icon ~= "" then

		iconSpr = CCLoadSprite:createSprite(info.icon..".png")
	else
		local obj = ActivityController:call("getInstance"):call("getActObj", info.actId)
		
		local sf = obj and obj:getIconFrame() or nil
		if (sf) then
			iconSpr = cc.Sprite:createWithSpriteFrame(sf)
			
		else
			iconSpr = CCLoadSprite:createSprite("Ativity_iconLogo_1.png")
			self.ui.m_nodePic:addChild(iconSpr)
		end
	end
	self.ui.m_nodePic:addChild(iconSpr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 94, true)
	
end
function AllPeopleActCell:getRewardBack(ref)
	if not self.info.rewardId or self.info.rewardId == "" then return end
    if ref and ref:getCString() ~= self.info.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.info.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.info.rewardId)
	else
		self.ui.m_nodeItem:removeAllChildren()
		local rewardData = arrayToLuaTable(reward)
		if next(rewardData) ~= nil then
			local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
			item:refreshCell(rewardData[1])
			item:setAnchorPoint(ccp(0.5, 0.5))
			--item:setScale(1.2)
			self.ui.m_nodeItem:addChild(item)
		end
    end
end
function AllPeopleActCell:onUpdateTime(dt)
	if  self.info.endTime - getTimeStamp() > 0 then
		self.ui.m_lbTime:setString(getLang("105805", CC_SECTOA(self.info.endTime - getTimeStamp())) )
	else
		-- body
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end
function AllPeopleActCell:onEnter()
	registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end
function AllPeopleActCell:onExit()
	unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end 
end
function AllPeopleActCell:onClickBtn()
	-- body
	self.ui.m_btnReward:setEnabled(false)
	if self.info.getRewardFunc then
		self.info:getRewardFunc()
	end
end
function AllPeopleActCell:getActId()
	return self.info.actId
end
return  AllPeopleActCell

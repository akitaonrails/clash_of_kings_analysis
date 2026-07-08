local FestivalActivitiesBattlePassController = class("FestivalActivitiesBattlePassController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

-- 捐献
local FestivalActivitiesBattlePassDonate = class("FestivalActivitiesBattlePassDonate", LuaCommandBase)
function FestivalActivitiesBattlePassDonate.create(activityId, itemId)
	local ret = FestivalActivitiesBattlePassDonate.new()
	ret:initWithName("festivalview.donate")
	ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("itemId", CCString:create(itemId))
	return ret
end
function FestivalActivitiesBattlePassDonate:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then		
		return tbl
	end	
	FestivalActivitiesBattlePassController.getInstance():parseDonate(tbl, params)
end

-- 解锁
local FestivalActivitiesBattlePassUnlock = class("FestivalActivitiesBattlePassUnlock", LuaCommandBase)
function FestivalActivitiesBattlePassUnlock.create(activityId)
	local ret = FestivalActivitiesBattlePassUnlock.new()
	ret:initWithName("festivalview.unlockReward")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end
function FestivalActivitiesBattlePassUnlock:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then		
		return tbl
	end	
	FestivalActivitiesBattlePassController.getInstance():parseUnlock(tbl, params)
	FestivalActivitiesBattlePassController.getInstance():parseReward(tbl, params)
end

-- 领奖
local FestivalActivitiesBattlePassReward= class("FestivalActivitiesBattlePassReward", LuaCommandBase)
function FestivalActivitiesBattlePassReward.create(activityId, level,cmdName)
	cmdName = cmdName or "festivalview.reward"
	local ret = FestivalActivitiesBattlePassReward.new()
	ret:initWithName(cmdName)
	ret:putParam("activityId", CCString:create(activityId))
	if level > 0 then
        ret:putParam("level", CCInteger:create(level))
	end
	
	return ret
end
function FestivalActivitiesBattlePassReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end	
	FestivalActivitiesBattlePassController.getInstance():parseReward(tbl, params)
end


-------------------------------- cmd end --------------------------------

local FestivalActivitiesBattlePassInstance = FestivalActivitiesBattlePassInstance or nil
function FestivalActivitiesBattlePassController.getInstance()
	if FestivalActivitiesBattlePassInstance == nil then
		FestivalActivitiesBattlePassInstance = FestivalActivitiesBattlePassController.new()
	end
	return FestivalActivitiesBattlePassInstance
end

function FestivalActivitiesBattlePassController:ctor()
	self.levelData = {}
	self.levelRank = {}
	self.isUnlock = false
	self.makeTargetStage= 1
	self.level = 0
	self.gold = 0
	self.rewardNum = 0
	self.activityId ="57493"
end

function FestivalActivitiesBattlePassController:reqData(activityId)
	utils.requestServer( 'festivalview.data', 
    {{"activityId",CCString:create(activityId)}},nil, function (tbl, params) 
        self:parseData(tbl, params)
    end ,nil)
end

function FestivalActivitiesBattlePassController:reqDonate(activityId, itemId)
	local cmd = FestivalActivitiesBattlePassDonate.create(tostring(activityId), tostring(itemId))
	cmd:send()
end

function FestivalActivitiesBattlePassController:reqUnlockReward(activityId)
	local cmd = FestivalActivitiesBattlePassUnlock.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesBattlePassController:reqReward(activityId, level,cmdName)
	local cmd = FestivalActivitiesBattlePassReward.create(tostring(activityId), atoi(level),cmdName)
	cmd:send()
end

function FestivalActivitiesBattlePassController:parseData(tbl, params)
	--dump(tbl,"FestivalActivitiesBattlePassController---parseData-")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	if tbl.contain_advance then
		self.isUnlock = tbl.contain_advance  == "1"
	end	
	if tbl.level then
		self.level = tonumber(tbl.level)
	end

	if tbl.gold then
		self.gold = tonumber(tbl.gold)
	end
	

	--local para4 = "0,1|1,4|5,9|10,14|15,19|20,24|25,29|30"
	local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para4")
	local levelStr = string.split(para4,"|")
	
	if #levelStr > 0 and self.level > 0 then
		
		for i = 1, #levelStr do
			local level = string.split(levelStr[i],",")
			if #level > 1 then
				if self.level >= tonumber(level[1]) and self.level <= tonumber(level[2]) then
					if levelStr[i] == '0,1' then
						self.makeTargetStage = i + 1
						break
					end
					self.makeTargetStage = i
					break
				end
			else
				self.makeTargetStage = #levelStr
				break				
			end
		end
	end

	self.levelData = {}
	self.levelRank = {}
	if tbl.reward_array and #tbl.reward_array > 0 then
		self.rewardNum = 0
		for i = 1, #tbl.reward_array do
			local rewardData = tbl.reward_array[i]
			local data = {}			
			local rewardid = rewardData.reward
			if rewardData.advance_reward then
				rewardid = rewardid..";"..rewardData.advance_reward
			end		
			data.rewardId = string.split(rewardid,";")			
			data.needItem = {}
			local needItem = string.split(rewardData.require_items,"|")
			for i = 1, #needItem do
				local str = string.split(needItem[i],";")
				data.needItem[str[1]] = tonumber(str[2])				
			end
			data.isGetReward = rewardData.is_reward  == "1"
			data.isGetUpReward = rewardData.is_reward_advance == "1"
			data.level = tonumber(rewardData.level)
            table.insert(self.levelData,data)	
			if data.level ~= #tbl.reward_array then
				table.insert(self.levelRank ,data.level)
			end	
			if self:isCanGetReward(data.level) then
            	--可领奖
            	data.order = 0
            	self.rewardNum = self.rewardNum + 1
            else
            	if data.level > self.level then
            		--不可领奖
            		data.order = 1
            	else
            		--已领奖
            		data.order = 2
            	end
            end 
			
		end   
	end	
	self.maxLevel = #self.levelData
	self:sortLevel()
 
	CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassNode_refreshui")
end

function FestivalActivitiesBattlePassController:parseDonate(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	
	self:reqData(activityId)	

end

function FestivalActivitiesBattlePassController:parseUnlock(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
    self.isUnlock = true

	if tbl.gold then
		UIComponent:call("updateGold", atoi(tbl.gold))
	end
	self:reqData(activityId)   
end 

function FestivalActivitiesBattlePassController:parseReward(tbl, params)
	dump(tbl,"parseReward--------")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	local allRewards = {}
	if tbl.rewards then
        for k, v in pairs(tbl.rewards) do
            allRewards[#allRewards + 1] = v
		end
	end
	if tbl.advance_rewards then
		for k, v in pairs(tbl.advance_rewards) do
			allRewards[#allRewards + 1] = v
		end
	end
	createTableFlyReward(allRewards)
	local level = tbl.infoDic.level
	if self.levelData[level] then
		 self.levelData[level].isGetReward  = true
		 if self.isUnlock then
			self.levelData[level].isGetUpReward = true
		 end
	end
	self:reqData(activityId)
end
function FestivalActivitiesBattlePassController:isCanGetReward(level)
	if self.levelData[level] then
		return self.level >= level and (not self.levelData[level].isGetReward  or (self.isUnlock and not self.levelData[level].isGetUpReward) )
	end
	return false
	
end

function FestivalActivitiesBattlePassController:sortLevel()
	table.sort( self.levelRank,function (a,b)
		a = tonumber(a)
		b = tonumber(b)
		if self.levelData[a] and self.levelData[a] then

			 if  self.levelData[a].order == self.levelData[b].order then
				 return a < b
			
			 else
			 	 return self.levelData[a].order < self.levelData[b].order 
			 end
		end
	    return false
	end)
      
end

function FestivalActivitiesBattlePassController:getRedDotNum(activityId)
	local redDotNum = 0	
	return redDotNum
end

function FestivalActivitiesBattlePassController:checkOpen()
	if isCrossServerNow() then
		return false
	end

	if CCCommonUtilsForLua:isFunOpenByKey("new_festival_battlepass") and ActivityController.getInstance():isActivityOpenWithTime("57493") and CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57493", "entrance") == "1" then
        return true
    end
    return false
end


--ItemSpec id="57493" type="6" opentype="3" festival_info="15|new_festival_battlepass|670707|101465" Advertise_pic="57493_ad1" show="0" hide_in_tower="1" kingdom_event="0" dynamicRes ="battlepassMoon_face" para1="Bg_moon.png|0,-852" para2="sk_bp_moon.atlas|bp_moon.json|Level1;Level2;Level3;Level4|0,-45" para4="1,9|10,19|20,29|30" para5="36003889;36003890;36003891;36003892" entrance="1"/>

function FestivalActivitiesBattlePassController:getTipsCount()
	return self:getRedDotNum()
end

function FestivalActivitiesBattlePassController:createView(viewSize)
    
	local  isNewCCB   =  CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.activityId, "isNewCCB") or "0"
	local  viewNodePath = (isNewCCB == "0")  and "game.FestivalActivities.FestivalActivitiesBattlePassNewNode" or "game.FestivalActivities.FestivalActivitiesBattlePassNewNodeV2"
	local view = Drequire(viewNodePath):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function FestivalActivitiesBattlePassController:getObjName()
	local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
    if #festival_info>=3 then
        return getLang(festival_info[3])
    end
	return getLang('670707')
end

-- 必须实现的函数:图片
function FestivalActivitiesBattlePassController:getObjIcon() 
	local dynamicResStr = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.activityId, "dynamicRes")
	local   dynamicRes =  string.split(dynamicResStr, "|")
    
	 for  k,v in pairs(dynamicRes)  do 
		CCLoadSprite:call("loadDynamicResourceByName", v)
	 end 
	 local actityStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "actityIcon")
     local icon = "icon_57493.png"
     local  scale = 1
	 if actityStr and  actityStr ~= "" then 
		local iconArr = string.split(actityStr,"|")
		icon = iconArr[1]..".png"
		scale = tonumber(iconArr[2])
	 end 

	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
	tpic:setScale(scale)
    return tpic
end

--获取活动剩余时间
function FestivalActivitiesBattlePassController:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", "57493")
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end
return FestivalActivitiesBattlePassController

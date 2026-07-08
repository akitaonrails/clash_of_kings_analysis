


local DHBossController = class("DHBossController")

MSG_DHBOSS_ACTIVITIES_DATA = "MSG_DHBOSS_ACTIVITIES_DATA"

DHBossController.CampType = {  --犹豫AB的敌方是BA 为排除混淆 不使用Atk和def等奇异字样 
      
	    NONE =  -1,  --没有选择任何阵营
		CampA = 1, --阵营A
		CampB = 2,  --阵营B 
}


DHBossController.CampViewType = {  --犹豫AB的敌方是BA 为排除混淆 不使用Atk和def等奇异字样 
        SelectionNode=  -1,  --没有选择任何阵营
		EnemyNode = 1, --阵营A
		FriendlyNode = 2,  --阵营B 
		RankNode = 3,
}

DHBossController.DHBossCamp1 = "dunhuang_world_boss1" 
DHBossController.DHBossCamp2 = "dunhuang_world_boss2"  
-------------------------------- cmd begin --------------------------------
function DHBossController:sendDHBossData(isOpen,callback) --是否根据阵营打开ui
    
	utils.requestServer('dunhuangBoss.data', 
	{}, nil, function ( tbl )
	  
	   self:reqDHBossData(tbl)
	   if callback then
		callback()
	   end

	   if isOpen then
		 self:OpenLayerForCamp()
	   end
	end ,nil)
end 


function DHBossController:reqDHBossData(tbl)
	-- body

	dump(tbl,"reqDHBossData")
	self.bossdata = {}
	self.bossdata = tbl
	self.campId = tonumber(self.bossdata.curType) 

	-- local dict = tolua.cast(tbl.donationReward,"CCDictionary")
	-- local infoTable = dictToLuaTable(dict)
	-- dump(infoTable,"tbl.donationReward")
    --  local infoTable = dictToLuaTable(tbl)
	--  dump(infoTable,"tbl.donationReward")
	-- if dict then
	-- 	local infoTable = dictToLuaTable(dict)
	-- 	dump(infoTable,"tbl.donationReward")
	-- end
	
	self:initTestDonate()  --判断活动开启时就发送协议
	
end




function DHBossController:createWroldIcon()
	-- body
	if self:checkOpen() then
		-- body
		self:tryCreateIcon()	
	end
end


function DHBossController:setIsAction(flag)
    self.isAction = flag
end

function DHBossController:getIsAction()
	-- body
	return self.isAction
end

function DHBossController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getDHBossIconConfig(), eventType = "create"})
end


function DHBossController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getDHBossIconConfig(), eventType = "destroy"})
   
end

function DHBossController:getDHBossIconConfig()
	return  {iconName = "game.activity.DunHuangBoss.DHBossIconNode", iconType = 5, order = 2.13}  
	--{iconName = "game.seaWar.SeaWarEliteIcon", iconType = 7, order = 3, scene = 'rightDown'}
end

function DHBossController:sendDHBossChose(choseId,callback)
     
	dump(tbl,"sendDHBossChose")
	local _type  = choseId
	utils.requestServer( 'dunhuangBoss.choose', 
	{
		{"type",CCInteger:create(_type)}
	}, nil, function ( tbl )
	  
	   self:reqDHBossChoose(tbl)
	   
	   if callback then
		-- body
			callback()
	   end
	end ,nil)
end 

function DHBossController:reqDHBossChoose(tbl)
	-- body
	dump(tbl,"reqDHBossChoose")
	if tbl.succ == "1" then
		-- body
		self.database = self.database or {}
		self.campId = tonumber(tbl.curType) 
		self.database.curType = tbl.curType
		self.database.curChooseNum = curChooseNum
		self.database.maxChooseNum = maxChooseNum
		CCSafeNotificationCenter:postNotification("MSG_DHBOSS_CHOOSE", nil) --刷新UI专用
	end
	
end


function DHBossController:sendDHBossDonation(donation)
    
	local _type  = donation
	utils.requestServer('dunhuangBoss.donation', 
	{
	   {"donation",CCString:create(_type)}
	}, nil, function ( tbl )
	  
	   self:reqDHBossDonation(tbl)
	   
	end ,nil)
end 

function DHBossController:reqDHBossDonation(tbl)
	-- body
	dump(tbl,"reqDHBossDonation")
	self.bossdata.donationNum = tbl.donationNum
	self.bossdata.addingTime = tbl.addingTime 
	self.bossdata.donateScore = tbl.hp
	createTableFlyReward(tbl.rewardArr)

	CCSafeNotificationCenter:postNotification("MSG_DHBOSS_ACTIVITIES_DATA") --刷新UI专用
	CCSafeNotificationCenter:postNotification("MSG_DHBOSS_ACTIVITIES_Reward")
end

-------------------------------- cmd end --------------------------------

local DHBossControllerInstance = DHBossControllerInstance or nil
function DHBossController.getInstance()
	if DHBossControllerInstance == nil then
		DHBossControllerInstance = DHBossController.new()

		
	end
	return DHBossControllerInstance
end

function DHBossController:ctor()
	self.activityId = "57688"
	self.campId = DHBossController.CampType.NONE;	
	self.isAction = false
	CCLoadSprite:call("loadDynamicResourceByName","DunHangBooss_face")
end



function DHBossController:initTestDonate()
	-- body
	Dprint("self.bossdata.donateItem = ",self.bossdata.donationItem)
	local  donateItemStr = tostring(self.bossdata.donationItem) 
	local donateItems = string.split(donateItemStr,"|")
	--donationItem
	self.donateItem = {}
	for k,v in pairs(donateItems) do 
		local itemdata  = {}
		local itemArray = string.split(v,";")
		itemdata.itemId = itemArray[1]
		itemdata.num =  tonumber(itemArray[2]) 
        self.donateItem[#self.donateItem+1] =  itemdata
	end 
    
	dump(self.donateItem,"self.donateItem")
end

function DHBossController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId),self)	
end

function DHBossController:setCampId(id)
	-- body
	self.campId = id
end

function DHBossController:getCampId(id)
	-- body
	 return self.campId
end

function DHBossController:isCrossServerNow( )
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then
        return true
    end
    return false
end

function DHBossController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function DHBossController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		for _, v in pairs(data) do
			if type(v) == "table" and v.state == "2" then
				redDotNum = redDotNum + 1
			end
		end
	end
	return redDotNum
end

function DHBossController:actionOpenView(doAction,callback,time)
	-- body
	if not self.actionOpenSchedule then
		-- body
		local function func(dt)
			-- body
			if self.actionOpenSchedule then
				-- body
				cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.actionOpenSchedule)
				self.actionOpenSchedule = nil 
			end
			
             if callback then
				-- body
				callback()
			 end
		
		end
		if doAction then
			doAction()
		end
		
		self.actionOpenSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,time and time or 0.3, false)
	end
end
function DHBossController:jumpWorldBossTypeFormCamp(callback,camp) --根据阵营跳转相关boss
	-- body


	if not self.delaySchedule then
		-- body
		local function func(dt)
			-- body
			if self.delaySchedule then
				-- body
				cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.delaySchedule)
				self.delaySchedule = nil 
			end
			
             if callback then
				-- body
				callback()
			 end
		
		end
		self.delaySchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,0.3, false)

        local pos = self.bossdata.bPoint
		if  camp then
			-- body
			if camp == DHBossController.CampType.CampA then
				-- body
				pos = self.bossdata.aPoint
			elseif self:compareCamp(DHBossController.CampType.CampB) then
				pos = self.bossdata.bPoint
			end
		else 
            
			if self:compareCamp(DHBossController.CampType.CampA) then
				-- body
				pos = self.bossdata.bPoint
			elseif self:compareCamp(DHBossController.CampType.CampB) then
				pos = self.bossdata.bPoint
			end
		end
		local point = WorldController:call("getPointByIndex", tonumber(pos))
		WorldMapView:call("gotoTilePoint",point)
	end

end


--日常奖励入口需要实现方法
function DHBossController:getViewKey()
    -- 活动的key
    return "DHBossController"
end





function DHBossController:isCrossServerNow( )
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then
        return true
    end
    return false
end

function  DHBossController:isTimeOver()
	-- body
	local  festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    
	local startTime, endTime = festivalCtl:getActivityStartAndEndTime(self.activityId)

     if endTime < getWorldTime()  then
		-- body
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("152623"))
		return true 
	 end  
		-- body
	
	return false 
end

function DHBossController:checkOpen()
    
   

   if self:isCrossServerNow() then
	-- body
	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
       return false	   
   end

   local open = ActivityController.getInstance():isOpenWelfareByKey(self.activityId,'dunhuang_boss')
	Dprint("checkOpen open  = ",open)
	if open then
		self:sendDHBossData(false)
	end
    return open
end


function DHBossController:createAnimation( fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end


function DHBossController:viewLayerForCamp(camp)
	-- body
	if self:isCrossServerNow() then
		-- body
		   CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
		   return false	   
	end
    
    if not CCLoadSprite:call("loadDynamicResourceByName", "DunHuangBoss_face")  then
		-- body
		   CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"))
		   return false	   
	end

	if self.campId == -1 then --没有阵营时，走事件
		-- body
		CCSafeNotificationCenter:postNotification("MSG_DHBOSS_NOACTION_OPENVIEW", nil)   
	else
		   
		   self:sendDHBossData(false,function ()
			-- body
			if self.campId == camp  then
				-- body
				local view = self:getCampView(DHBossController.CampViewType.FriendlyNode)
				 PopupViewController:addPopupInView(view)
			 else
				-- body
				local view = self:getCampView(DHBossController.CampViewType.EnemyNode)
				PopupViewController:addPopupInView(view)
			 end
		end)
		 
	    
	end
    
	  
	return false  
end



function DHBossController:compareCamp(campId)
	return campId == tonumber(self.campId) 
end 

function DHBossController:OpenLayerForCamp()
 
	if self:compareCamp(DHBossController.CampType.NONE) then 
		local doAction = function ()
			self.isAction = true

			UIComponent:call("getInstance"):call("setMainUiState",true)
		end
        
		local callback = function ()
			-- body
			local view = self:getCampView(DHBossController.CampViewType.SelectionNode)
			PopupViewController:addPopupInView(view)
		end

		self:actionOpenView(doAction,callback)
 		
	elseif self:compareCamp(DHBossController.CampType.CampA)   then 
		self:jumpWorldBossTypeFormCamp(function ()
			-- body
			if self.isAction then
				local doAction = function ()
					UIComponent:call("getInstance"):call("setMainUiState",false)
				end
				 
				local callback = function ()
					local view =  self:getCampView(DHBossController.CampViewType.EnemyNode)
					PopupViewController:addPopupInView(view) 
					self.isAction = false
				end
				self:actionOpenView(doAction,callback) 
			else 
				local view =  self:getCampView(DHBossController.CampViewType.EnemyNode)
				PopupViewController:addPopupInView(view) 
			end	
		end)
	elseif self:compareCamp(DHBossController.CampType.CampB) then 
		self:jumpWorldBossTypeFormCamp(function ()
			-- body
			if self.isAction then
				local doAction = function ()
					UIComponent:call("getInstance"):call("setMainUiState",false)
				end
				 
				local callback = function ()
					local view =  self:getCampView(DHBossController.CampViewType.FriendlyNode)
					PopupViewController:addPopupInView(view) 
					self.isAction = false
				end
				self:actionOpenView(doAction,callback) 
			else 
				local view =  self:getCampView(DHBossController.CampViewType.FriendlyNode)
				PopupViewController:addPopupInView(view) 
			end	
		end)
	end 
end 


function DHBossController:getCampView(campViewId)
	-- body
    local view = nil 
	if campViewId ==  DHBossController.CampViewType.SelectionNode  then --阵营相同 弹出捐助
		-- body
		view = Drequire("game.activity.DunHuangBoss.DHBossCampSelectionNode"):create()
	elseif  campViewId ==  DHBossController.CampViewType.EnemyNode then --阵营不相同 弹出攻击
		view = Drequire("game.activity.DunHuangBoss.DHBossEnemyNode"):create()
	elseif  campViewId ==  DHBossController.CampViewType.FriendlyNode then
		view = Drequire("game.activity.DunHuangBoss.DHBossFriendlyNode"):create()
	elseif  campViewId ==  DHBossController.CampViewType.RankNode then
		view = Drequire("game.activity.DunHuangBoss.DHBossRankNode"):create()
	end

	return view 
end

function DHBossController:openView()
	-- body

end
-- 必须实现的函数

DHBossController.database = {}
DHBossController.database["k1"] = "sk_sk_dhboss_clamp_yellow_face.atlas|sk_dhboss_clamp_yellow_face.json"
DHBossController.database["k2"] =  "52571001"
DHBossController.database["k3"] =  "52571003"
DHBossController.database["k4"] =  "52571019"
DHBossController.database["k5"] =  "103539_4"
DHBossController.database["k6"] =  "52571007"  --点击详情
DHBossController.database["k7"] =  "DunHangBooss_face"  --ui资源
DHBossController.database["k8"] =  "52571019"  --ui资源
DHBossController.database["k9"] =  "52247472|45047653"  --ui资源





function DHBossController:getDataBase(id,key)
	-- body
	 local database1 = CCCommonUtilsForLua:getPropByIdGroup("data_config", id, key)

	 local returnStr =  (database1  and database1~="") and database1 or DHBossController.database[key]
	 Dprint("returnStr = ",returnStr)
	 return returnStr
end


function DHBossController:getDataSpineFromCamp(dataStr)
	
	local data =  string.split(dataStr,"|")
	if self:compareCamp(DHBossController.CampType.CampA) then
	elseif self:compareCamp(DHBossController.CampType.CampB) then
	end
end 


function DHBossController:getRealNum(num)
	-- body
     
	if not num then
		return 0
	end

	local _num = tonumber(num)
	if _num and _num > 0  then
		-- body
        return _num
	end
	
	return 0
end

return DHBossController

----------------
--宝藏BOSS 阵营选择
----------------
local DHBossCampSelectionNode = class("DHBossCampSelectionNode", PopupBaseView)


local DHBossController =  require("game.activity.DunHuangBoss.DHBossController")
local default_ccb_ui = "game.activity.DunHuangBoss.DHBossCampSelectionNode_ui"

function DHBossCampSelectionNode:create(viewSize)

	local node = DHBossCampSelectionNode.new(viewSize)
	if node:initNode() then return node end
end

function DHBossCampSelectionNode:ctor(actId,viewSize)
   
--	ccb_ui = ccb_ui or default_ccb_ui
	

    Drequire(default_ccb_ui):create(self,2,viewSize)
	self.controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()
	
end



function DHBossCampSelectionNode:create(actId, ccb_ui)
	local node = DHBossCampSelectionNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function DHBossCampSelectionNode:initNode( )

	self:initBase()
	return true
end

function DHBossCampSelectionNode:initBase()

    self:initBossSpine()
	self:initCampALable()
	self:initCampBLable()
	self:initRichText()

	local function touchHandle(eventType, x, y )
		if isTouchInside(self.ui.m_pLayer3, x, y) or isTouchInside(self.ui.m_pLayer2, x, y) then
			return 
		end 
		if isTouchInside(self.ui.m_TouchLayer, x, y)  then
			Dprint("touchHandle")
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				PopupViewController:call("removePopupView", self)
			end
		end 
	end
	self.ui.m_TouchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_TouchLayer:setTouchEnabled(true)
	self.ui.m_TouchLayer:setSwallowsTouches(false)


	self:viewChoiceDes()
    
end



function DHBossCampSelectionNode:initRichText()

	
	    local text = "<s 16>"..getLang("52571005","<c ffab50ff>"..getLang("52571021").."<c ffffffff>")
	    local  contentLabel = IFHyperlinkText:call("create",text,cc.size(220,0), false, false)
		self.ui.m_pNodeAtkDes:addChild(contentLabel)

		local text1 = "<s 16>"..getLang("52571005","<c fb8fffff>"..getLang("52571025").."<c ffffffff>")

		Dprint("text1 = ",text1)
	    local  contentLabel1 = IFHyperlinkText:call("create",text1,cc.size(220,0), false, false)
		self.ui.m_pNodeDefDes:addChild(contentLabel1)

end 


function DHBossCampSelectionNode:initBossSpine()

	local  dataString1= self.controller:getDataBase(DHBossController.DHBossCamp1,"k1")
	local  spineNameArray1 = string.split(dataString1,"|")
     
	local  bossASpineA =  self:createAnimation(spineNameArray1[1],spineNameArray1[2])
	if bossASpineA then
		-- body
		bossASpineA:setScaleX(-1)
		bossASpineA:setAnimation(0, "dj", true)
		self.ui.m_pNode_skAtk:addChild(bossASpineA)
	end
    

	local  dataString2= self.controller:getDataBase(DHBossController.DHBossCamp2,"k1")
	local  spineNameArray2 = string.split(dataString2,"|")

	local  bossASpineB = self:createAnimation(spineNameArray2[1],spineNameArray2[2])
	if bossASpineB then
		-- body
		--bossASpineB:setAnimation(0, "dj", true)
		 bossASpineB:setScaleX(-1)
		 bossASpineB:setAnimation(0, "dj", true)
		self.ui.m_pNode_skDef:addChild(bossASpineB)
	end
	

end 

function DHBossCampSelectionNode:initCampALable()

	local  name  = self.controller:getDataBase(DHBossController.DHBossCamp1,"k2")
	self.ui.m_pLabelTTFATKName:setString(getLang(name))
   
	local  des  = self.controller:getDataBase(DHBossController.DHBossCamp1,"k3")
	self.ui.m_pLabelTTFATKDes:setString(getLang(des))
end 


function DHBossCampSelectionNode:initCampBLable()

	local  name  = self.controller:getDataBase(DHBossController.DHBossCamp2,"k2")
	self.ui.m_pLabelTTFDEFName:setString(getLang(name))
   
	local  des  = self.controller:getDataBase(DHBossController.DHBossCamp2,"k3")
	self.ui.m_pLabelTTFDEFDes:setString(getLang(des))
end 



function DHBossCampSelectionNode:createAnimation(fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)	
		 Dprint("createAnimation this ")	
		if animationObj then			
			return animationObj
		end
	end
	Dprint("createAnimation this null")
	return nil
end

function DHBossCampSelectionNode:refreshUI(ref)   

end


function DHBossCampSelectionNode:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end



function DHBossCampSelectionNode:onEnter()
	registerScriptObserver(self, self.ChoseDone, "MSG_DHBOSS_CHOOSE")
end

function DHBossCampSelectionNode:onExit()
--	
	unregisterScriptObserver(self, "MSG_DHBOSS_CHOOSE")
	self:closeSchedule()
end


function  DHBossCampSelectionNode:ChoseDone()

	self.controller:sendDHBossData(true)
		-- body 
	PopupViewController:call("removePopupView", self)
end 

--

function DHBossCampSelectionNode:onCleanup() --这里可能会导致空指针
	-- body
	local actionBefor = function ()
		-- body
	end
	 
	local actionAfter = function ()
		-- body
		UIComponent:call("getInstance"):call("setMainUiState",false)
		require("game.activity.DunHuangBoss.DHBossController").getInstance():setIsAction(false)
	end
	self.controller:actionOpenView(actionBefor,actionAfter,0.01)
end
function DHBossCampSelectionNode:onClickChoiceAtk() 


	self.controller:sendDHBossChose(DHBossController.CampType.CampA)
    
end

function DHBossCampSelectionNode:onClickChoiceDEF()
     
	self.controller:sendDHBossChose(DHBossController.CampType.CampB)

end



--
function DHBossCampSelectionNode:onClickAtkRaward() 


	local  des  = self.controller:getDataBase(DHBossController.DHBossCamp1,"k9")

	if des and des ~= "" then
		-- body
        local   reawardData =  string.split(des, "|")
		local rewardId =  reawardData[2]
		local  rewardName = getLang(reawardData[1])
		local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData",rewardId ))
		if  table.isNilOrEmpty(reward) then
			GlobalData:call("shared"):call("requestRewardData", rewardId)
		end
		local view = Drequire("commonView.RewardListShowView"):create({
			rewardId = rewardId, 
			reward= reward,
			titleName = rewardName,
		})
		PopupViewController:call("addPopupView", view)

	end
    
end

function DHBossCampSelectionNode:onClickDefRaward()
     
    local  des  = self.controller:getDataBase(DHBossController.DHBossCamp2,"k9")

	if des and des ~= "" then
		-- body
        local   reawardData =  string.split(des, "|")
		local rewardId = reawardData[2]
	   
		local  rewardName = getLang(reawardData[1])
		local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
		if  table.isNilOrEmpty(reward) then
			GlobalData:call("shared"):call("requestRewardData", rewardId)
		end

		local data = {
			rewardId = rewardId, 
			reward= reward,
			titleName =rewardName
		}
		local view = Drequire("commonView.RewardListShowView"):create(data)

		
		PopupViewController:call("addPopupView", view)

	end

   

end


function DHBossCampSelectionNode:viewChoiceDes() --进入的第一次展示
	-- body
	local isView = cc.UserDefault:getInstance():getBoolForKey("DHBossCampSelectionHelp", false)
	if isView then
		-- body
		return 
	end

	if not self.actionOpenSchedule then
		-- body
		local function func(dt)
			-- body
			if self.actionOpenSchedule then
				-- body
				cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.actionOpenSchedule)
				self.actionOpenSchedule = nil 
			end
		    local  des  = self.controller:getDataBase(DHBossController.DHBossCamp1,"k8")
			local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
			PopupViewController:addPopupView(view)
			cc.UserDefault:getInstance():setBoolForKey("DHBossCampSelectionHelp", true)
			cc.UserDefault:getInstance():flush()
		end
		
		
		self.actionOpenSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,0.2, false)
	end

end

function DHBossCampSelectionNode:onClickChoiceDes()
	local  des  = self.controller:getDataBase(DHBossController.DHBossCamp1,"k8")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
	PopupViewController:addPopupView(view)
	
end

return DHBossCampSelectionNode

local FestivalActivitiesBattlePassNewNodeV2 = class("FestivalActivitiesBattlePassNewNodeV2", cc.Node)


function FestivalActivitiesBattlePassNewNodeV2:ctor(actId, ccb_ui)
	local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  actId, "dynamicRes")
    local res = dynamicRes ~= "" and dynamicRes or "battlepass_face"
	local   dynamicRes =  string.split(res, "|")

	for  k,v in pairs(dynamicRes)  do 
		CCLoadSprite:call("loadDynamicResourceByName", v)
	 end 


    CCLoadSprite:call("loadDynamicResourceByName", "_alpha_sk_battlepassMoon2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01_ext2")

	Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNewNodeV2_ui"):create(self, 0)
	self.actId = actId
	self.showMap = {}
	self.controller= require("game.FestivalActivities.FestivalActivitiesBattlePassController").getInstance()
	self:initBase()
	self:initUpLevelAction()
	self.index  = 1 
end

function FestivalActivitiesBattlePassNewNodeV2:create(actId, ccb_ui)
	local node = FestivalActivitiesBattlePassNewNodeV2.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesBattlePassNewNodeV2:initNode( )
	--dump("override me")	
	-- local spine =  utils.createSpineAnimation("sk_yuezhizhufu_lianzi.atlas","yuezhizhufu_lianzi.json")
    -- --m_pNodeEffect
    -- if spine then 
    --     spine:setPositionY(-455)
    --     spine:setAnimation(0, "animation", true)
    --     self.ui.m_pNodeEffect:addChild(spine)
    -- end 

	-- local spinebg =  utils.createSpineAnimation("sk_bp_bgSpine.atlas","bp_bgSpine.json")
    -- --m_pNodeEffect
    -- if spinebg then 
    --     spinebg:setPositionY(600)
	--     spinebg:setAnimation(0, "animation", true)
    --     self.ui.m_pNodeBottom:addChild(spinebg)
    -- end 

	return true
end


function FestivalActivitiesBattlePassNewNodeV2:initAcion()
	self.oldActionId = 0

	-- body
	if self.isImg then
		-- body
		return 
	end

	local aniStr  = {}
	aniStr[1] = "sk_xingzuoshouhu.atlas"
	aniStr[2] = "xingzuoshouhu.json"

	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	self.aniName = string.split(para2,"|")
	
	local para7 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para7")
	self.aniFerryName = string.split(para7,"|")

	-- 月亮动画
	self.animation = self:createAnimation(aniStr[1],aniStr[2])
	if self.animation then
		self.oldActionId = self.controller.makeTargetStage
		-- local aniStr = self.controller.level == 0 and "ani_0" or self.aniName[self.controller.makeTargetStage]
		self.animation:setAnimation(0, self.aniName[self.controller.makeTargetStage], true)
		self.animation:setVisible(true)
		-- self.animation:setScale(0.7)
		self.ui.m_aniNode:addChild(self.animation)			
	end
end

function FestivalActivitiesBattlePassNewNodeV2:initUpLevelAction()
	-- body 

	  if  not  self.isImg then 
		return
	  end 
	    local para6 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6")
	    --local	para6="sk_battlepassMoon2_face.atlas|battlepassMoon2_face.json|0,-255"
		if not para6 then
			-- body
			return 
		end
		local aniStr = string.split(para6,"|")
	   
		
	    self.upLevelAction = self:createAnimation(aniStr[1],aniStr[2])
	
		if self.upLevelAction then
			local realSize = getWinSize()
			local scale = realSize.height/1370
			self.upLevelAction:setScale(scale)
			local offest = -255 * scale
		
		if aniStr[3] then
            local posArray  = string.split(aniStr[3],",")
			 offest = posArray[2] * scale
			local py  = self.upLevelAction:getPositionY() + offest
			self.upLevelAction:setPositionY(py)
		 end	
			--self.upLevelAction:setAnimation(0, "animation", true)	
			self.upLevelAction:setVisible(false)
			self.ui.m_pNodeAction:addChild(self.upLevelAction)			
		end

end

function FestivalActivitiesBattlePassNewNodeV2:initImg()
	-- body
	if not self.isImg then
		-- body
		return 
	end
	
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	self.imgArray = string.split(para2,"|")
	self.ui.m_sprDi:setPosition(self.ui.m_pNodeImgLv:getPosition())
	self.ui.m_lbLevel:setPosition(self.ui.m_pNodeImgTTF:getPosition())
	
     local makeHeight = self.ui.m_unlockNode:getPositionY() 
	 local dy =  makeHeight/2
	 if  dy > 10 then
		-- body
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() - dy)
		self.ui.m_unlockNode:setPositionY(self.ui.m_unlockNode:getPositionY() - dy)
		self.ui.m_pNodeSp:setPositionY(self.ui.m_pNodeSp:getPositionY() - dy/2)
        self.ui.m_nodeLevelMax:setPositionY(self.ui.m_nodeLevelMax:getPositionY() - dy)
		
       -- self.ui.m_unlockBtn:setPositionY(self.ui.m_unlockBtn:getPositionY() - 10)
	 end
end

function FestivalActivitiesBattlePassNewNodeV2:checkType()
	-- body

	-- local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")

	-- if para2 and para2 ~= "" then
	-- 	-- body
	-- 	local  array  =  string.split(para2,"|")
    --     local  array1 =  string.split(array[1],".")
    
	-- 	if array1[2] == "atlas" then
	-- 		-- body
	-- 		self.isImg = false 
	-- 	elseif array1[2] == "png" then
	-- 		-- body 
	-- 		self.isImg = true 
	-- 	end
		
	-- end
	self.isImg = false
end

function FestivalActivitiesBattlePassNewNodeV2:initBase()	
	--添加界面效果以及动画

    self:checkType() --要写在最上
	
    
	self:initAcion()
	self:initImg()

	-- Dprint("self.controller.makeTargetStage = ",self.controller.makeTargetStage)

	---背景图
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	local bgStr = string.split(para1,"|")
	local bg = CCLoadSprite:createSprite( bgStr[1] or "")
	--bg:setScale(0.8)
	--bg:setAnchorPoint(cc.p(0.5,1))
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)

	if bgStr[2] then
		local pos = string.split(bgStr[2],",")
		if #pos > 1 then
		  bg:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
		--bg:setPosition(cc.p(tonumber(pos[1]),-825))
		end
	end
   
	if bgStr[3] and bgStr[3] ~= "" then
		local bg = CCLoadSprite:createSprite(bgStr[3])
		local bgHeight =  self.ui.m_pNodeSp:getPositionY() -  self.ui.m_unlockNode:getPositionY()
		local  bgScaleY = (bgHeight+60)/ bg:getContentSize().height --像素边框
		bg:setScaleY(bgScaleY)
		bg:setAnchorPoint(cc.p(0.5,1))
	    self.ui.m_pNodeBg:removeAllChildren()
	    self.ui.m_pNodeBg:addChild(bg)
		bg:setPositionY(bg:getPositionY()+7)
	   self.ui.m_pNodeBg:setPositionY(self.ui.m_pNodeSp:getPositionY());
	end
	----消耗道具 
	--local para5 = "36003889;36003890;36003891;36003892"
	local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
	self.itemData = string.split(para5,";")	
	for i = 1, 4 do
		if self.itemData[i] then
		   self.ui["m_nodeItem"..i]:removeAllChildren()
		   local data = {}
		   data.itemId = self.itemData[i]
		   data.type = 0		  
		--   36003889
		   LibaoCommonFunc.createItemInfoShow(data, self.ui["m_nodeItem"..i], 40, nil, nil, nil, true) 
		   self.ui["m_nodeItem"..i]:getChildByTag(GOODS_BG_TAG):setVisible(false)
		   
		end		
	end

    self.controller:reqData(self.actId)
end


function FestivalActivitiesBattlePassNewNodeV2:refreshUI()
	if not self.v_scheduleId and self.controller:getActivityEndAt() > getTimeStamp() then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
        self:updateTime()
    end
	local nextLevel = self.controller.level + 1
	local enoughCount = 0
	for i = 1, 4 do		
		if  self.itemData[i] then
			local needItem = self.controller.levelData[nextLevel] and self.controller.levelData[nextLevel].needItem or nil
			local needNum = needItem and needItem[self.itemData[i]] or 0
			local num = getToolCount(self.itemData[i])
			self.ui["m_lbNeedNum"..i]:setString(num.."/"..needNum)    
			self.ui["m_lbNeedNum"..i]:setColor(num >= needNum and ccc3(255,255,255) or ccc3(255,0,0))	
			if num >= needNum then
				enoughCount = enoughCount + 1
			end				
		end		
	end	
	self.ui.m_donateBtn:setEnabled(self.controller.level < self.controller.maxLevel and enoughCount >= #self.itemData)
	local levelStr = self.controller.level < self.controller.maxLevel and 	self.controller.level or (self.controller.level.."(max)")
	self.ui.m_lbLevel:setString("Lv."..levelStr)       
	self.ui:setTableViewDataSource("m_listView", self.controller.levelRank)	

	
     

	
	
	if not self.maxRewardNode then
		self.maxRewardNode = Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNewCellV2"):create()
		self.ui.m_nodeLevelMax:addChild(self.maxRewardNode)
		self.maxRewardNode:addEffect()
	end
	self.maxRewardNode:refreshCell(self.controller.maxLevel)
	self.ui.m_goldTxt:setString(self.controller.gold)
	self.ui.m_unlockBtn:setEnabled(not self.controller.isUnlock or self.controller.rewardNum > 0)
	self.ui.m_nodeLock:setVisible(not self.controller.isUnlock)
    self.ui.m_lbUnlovk:setVisible(self.controller.isUnlock)


	if self.isImg  then

		if  self.oldActionId == 0 then  --重开后第一次不能博动画，初始化
			-- body
		    self.oldActionId = self.controller.makeTargetStage
			if self.imgArray and  self.imgArray[self.controller.makeTargetStage] then
				self.ui.m_pNodeImg:removeAllChildren()
				local spriteNode = CCLoadSprite:createSprite(self.imgArray[self.controller.makeTargetStage])
				--local spriteNode = CCLoadSprite:createSprite(self.imgArray[2])
				spriteNode:setAnchorPoint(cc.p(0.5,1))
				spriteNode:setPosition(cc.p(0,-spriteNode:getContentSize().height/2))
				self.ui.m_pNodeImg:addChild(spriteNode)	
			end

			return 
		end

		if self.oldActionId == self.controller.makeTargetStage then
			-- body
			return 
		end
		
		self.oldActionId = self.controller.makeTargetStage 

		function func()
			-- body
			
			if self.imgArray and  self.imgArray[self.controller.makeTargetStage] then
				self.ui.m_pNodeImg:removeAllChildren()
				local spriteNode = CCLoadSprite:createSprite(self.imgArray[self.controller.makeTargetStage])
				spriteNode:setAnchorPoint(cc.p(0.5,1))
				spriteNode:setPosition(cc.p(0,-spriteNode:getContentSize().height/2))
				self.ui.m_pNodeImg:addChild(spriteNode)	
			end

		end

		
		DataController.TimeEventController:addTimeListener({
            key = "update_makeTargetStage",
            _callBack = func,
            offTime = 0.2,
        })
		
         
		
		if self.upLevelAction then 
			self.upLevelAction:setVisible(true)
			self.upLevelAction:setAnimation(0, "animation", false)	
		end 

	else 

		if self.oldActionId == self.controller.makeTargetStage then
			-- body
			return 
		end
		
		self.oldActionId = self.controller.makeTargetStage 


		if self.animation and self.aniName and self.aniName[self.controller.makeTargetStage] then
			self.animation:setVisible(true)
            
			if self.controller.makeTargetStage  == 1 then 
				self.animation:setAnimation(0, self.aniName[self.controller.makeTargetStage]  , true)	
				return 
			end 

            function func()
				-- body
				if self.animation then 
					self.animation:setAnimation(0, self.aniName[self.controller.makeTargetStage]  , true)
				end 	
	
			end
			DataController.TimeEventController:addTimeListener({
				key = "update_makeTargetStage",
				_callBack = func,
				offTime = 0.1,
			})


			self.animation:setAnimation(0, self.aniFerryName[self.controller.makeTargetStage - 1]  , false)
			
			
		end
	end
end

function FestivalActivitiesBattlePassNewNodeV2:updateTime()
	local _stamp = getTimeStamp()
    local _time =  self.controller:getActivityEndAt() - _stamp
    if _time >= 0 then
        self.ui.m_lbTime:setString(getLang("9461820")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
        end
    end
end

function FestivalActivitiesBattlePassNewNodeV2:createAnimation(fileName,jsonName)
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

function FestivalActivitiesBattlePassNewNodeV2:EndHintAnim1()
    if self.m_HintSpr then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:setOpacity(255)
        local function laFunc() self:EndHintAnim() end
        local funcall1= cc.CallFunc:create(laFunc)
        local delatTime1 = cc.DelayTime:create(0.05) --CCActionInterval
        local iconRotate1 = cc.ScaleTo:create(0.1, 1)
        self.m_HintSpr:runAction(cc.Sequence:create(iconRotate1,delatTime1,funcall1))
    end
end

function FestivalActivitiesBattlePassNewNodeV2:EndHintAnim()
    if self.m_HintSpr then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:runAction(cc.FadeOut:create(0.1))
    end
end



function FestivalActivitiesBattlePassNewNodeV2:showUpPar()
	--dump("override me")
	local params = {}
	params.tblParticles = {"yingLvup_0.plist","yingLvup_7.plist","yingLvup_4.plist","yingLvup_3.plist","yingLvup_2.plist"}
	params.tblPositions = {cc.p(0,25),cc.p(0,80),cc.p(0,80),cc.p(0,80),cc.p(0,80)}
	params.isCreateNewParNode=true
	self.ui.m_nodeAni:addChild(createParticlesNode(params))
end

function FestivalActivitiesBattlePassNewNodeV2:onEnter()
	registerScriptObserver(self,self.refreshUI,"FestivalActivitiesBattlePassNode_refreshui")
end

function FestivalActivitiesBattlePassNewNodeV2:onExit()	
	unregisterScriptObserver(self,"FestivalActivitiesBattlePassNode_refreshui")	
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function FestivalActivitiesBattlePassNewNodeV2:tableCellTouched(tab, cell)
	if cell then
		local level = cell:getCellLevel()
		local canReward = self.controller:isCanGetReward(level)			
		if canReward and level > 0 then
			self.controller:reqReward(self.actId, level)
		end
    end
end
function FestivalActivitiesBattlePassNewNodeV2:showDonateAni()	
	local aniNode = cc.Node:create()
    self.ui.m_nodeAni:addChild(aniNode)
    local fromPos = self.ui.m_nodeAni:convertToNodeSpace(self.ui.m_donateNode:convertToWorldSpace(cc.p(0,0)))
    local toPos = self.ui.m_nodeAni:convertToNodeSpace(self.ui.m_parNode:convertToWorldSpace(cc.p(0,0)))
    local moveto = cc.MoveTo:create(0.3, toPos)
    aniNode:setPosition(fromPos)
    local params = {}
    params.isCreateNewParNode = true
    params.tblParticles = {"ying_expF_3_gold.plist"}
    aniNode:addChild(createParticlesNode(params))
    local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.Hide:create())
    aniNode:runAction(action)
end
function  FestivalActivitiesBattlePassNewNodeV2:onClickMaxLevel( ... )
	-- body
	
	if not self.maxRewardNode then return end
	self:tableCellTouched(nil,self.maxRewardNode)
end
function FestivalActivitiesBattlePassNewNodeV2:onClickHelp()
	local helpId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	helpId = helpId ~= "" and helpId or "670713"
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(helpId))
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesBattlePassNewNodeV2:onAddClick(pSender, event )
	local tag = tolua.cast(pSender,"cc.Node"):getTag()
	if tag < 1 and tag > 4  then return end	
    if self.itemData and self.itemData[tag] then 
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemData[tag])
		PopupViewController:call("addPopupView", view)
	end
end
function FestivalActivitiesBattlePassNewNodeV2:onClickDonate()
	-- self:showDonateAni()
	self.controller:reqDonate(self.actId)
end

function FestivalActivitiesBattlePassNewNodeV2:onClickUnlock()

	if self.controller.isUnlock then
		--一键领奖
        self.controller:reqReward(self.actId,0,"festivalview.reward1")
		return
	end
	if GlobalDataCtr.getPlayerGold() < atoi(self.controller.gold) then
		YesNoDialog:call("gotoPayTips")
		return
	end	
	local function confirm()
		self.controller:reqUnlockReward(self.actId)	
		self.ui.m_unlockBtn:setEnabled(false)
	end
	YesNoDialog:show(getLang("350079", CC_CMDITOA(self.controller.gold)), confirm) 
end

return FestivalActivitiesBattlePassNewNodeV2
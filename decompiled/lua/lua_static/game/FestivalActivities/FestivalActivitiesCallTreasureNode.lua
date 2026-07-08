
--召宝活动界面
local FestivalActivitiesCallTreasureNode = class("FestivalActivitiesCallTreasureNode", cc.Node)

function FestivalActivitiesCallTreasureNode:ctor(actId, ccb_ui,viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "callTreasure_face")
    CCLoadSprite:call("loadDynamicResourceByName", "scoreProgress_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActivitiesCallTreasureNode_ui"
	Drequire(ccb_ui):create(self, 0,viewSize)
	self.actId = actId
	self:initBase()

end

function FestivalActivitiesCallTreasureNode:create(actId, ccb_ui,viewSize)
	local node = FestivalActivitiesCallTreasureNode.new(actId, ccb_ui,viewSize)
	if node:initNode() then return node end
end

function FestivalActivitiesCallTreasureNode:initNode( )

	return true
end

function FestivalActivitiesCallTreasureNode:initBase()
	self.controller = require("game.FestivalActivities.FestivalActivitiesCallTreasureCtr").getInstance()
	self.controller:reqData(self.actId)
	self.ui.m_listTableView:setTouchEnabled(false)

	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self:changeBg()
    self.helpDesc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	
	self.rewardPool = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2"),";")
	

     local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
     self.ui.m_picLabel:setString(getLang(para4))
	 local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "entrance")
	 --para5是活动移植到日常后读的spine字段（策划要求增加）
	 --para1是移植前节日活动读的spine字段
	 local temp = entrance == "1" and "para5" or "para1"
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, temp)
    --local para1 = "sk_call.atlas;call.json;loop,blue,purple"
    self.spineData = string.split(para1,";")
   
   --创建动画
    if  #self.spineData < 3 then return end
    if not self.animationObj then
    	self.aniName = string.split(self.spineData[3],",")
      	self.animationObj = self:createAnimation(self.spineData[1],self.spineData[2],self.aniName[1])
      	if self.animationObj then
      		self.ui.m_aniNode:addChild(self.animationObj)

	        local function animationCallBack( event )
	             	
	             	 if  event ~= nil and  event.animation == "blue" or  event.animation == "purple"then
	             	 	 if event.type == "complete" then
	                         self.animationObj:setAnimation(0, "loop", true)
	                     elseif event.type == "event" then
						 end
	             	end   
	             end 
	      	 self.animationObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
      	end
      	
    end

    --创建粒子
      self.effectData = {}
      local para3 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
      --para3 = "zhaobaolizi.plist;0,0|zhaobaoblue.plist,0,0|zhaobaopurple.plist;0,0"
      local effectData = string.split(para3,"|") 
      if #effectData > 2 then
      	  local effect = string.split(effectData,";")
      	  if #effect > 1 then
      	  	local  pos = string.split(effect[2],",")
      	  	 local  one = {effect[1],cc.p(tonumber(pos[1]),tonumber(pos[2]))}
      	  	 table.insert(self.effectData,one)
      	  end
      end
      if   self.effectData[1] then
      	 self.ui.m_aniNode:addChild(self:createPartical(self.effectData[1]))
      end
    

end

function FestivalActivitiesCallTreasureNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local sf = CCLoadSprite:call("getSF", self.bgPic .. ".png")
		if sf then
			local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
			self.ui.m_bgNode:addChild(bg)
		else
			CCLoadSprite:call("doResourceByCommonIndex", 506, true)
			local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")		
			bg:setScaleX(310/357)
			bg:setScaleY(454/640)
			self.ui.m_bgNode:addChild(bg)
		end
	end
end

function FestivalActivitiesCallTreasureNode:updateTime(dt)
	if not self.endTime then 
		self.endTime = ActivityController.getInstance():getActRangeTime(self.actId) 
	end
	local leftTime = self.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end

function FestivalActivitiesCallTreasureNode:onEnter( )
	registerScriptObserver(self,self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
    registerScriptObserver(self,self.getRewardBack,"MSG_GET_REWARD_DETAIL_BACK")  
	registerScriptObserver(self, self.playAniBegan, "FestivalActivitiesCallTreasure_playAnimation")
	if self.ui.m_lbTime then
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:updateTime(dt)
				end, 1, false))
		  self:updateTime(0)
	end
end


function FestivalActivitiesCallTreasureNode:onExit( )
    unregisterScriptObserver(self,"MSG_GET_REWARD_DETAIL_BACK")
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	unregisterScriptObserver(self, "FestivalActivitiesCallTreasure_playAnimation")
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function FestivalActivitiesCallTreasureNode:refreshUI(ref)

    if ref then
        local tbl = dictToLuaTable(ref)
		
		if tbl.activityId ~= self.actId then return end
    end

	local data = self.controller:getData(self.actId)
	if not data then return end


	self.ui:setTableViewDataSource("m_listTableView", data.items)
	self.itemId = data.itemId

	self.ui.m_itemNumLabel:setString(getToolCount(self.itemId))

	local  btnName = data.freeNum > 0 and getLang("681769") or getLang("681761")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, btnName)

    self.ui.m_lbGold:setString(data.resetGold)
    self.ui.m_lbGet:setString(data.callTimes.."/"..data.callLimit)

    self.ui.m_getBtn:setEnabled(data.callTimes < data.callLimit and (data.freeNum > 0 or  getToolCount(self.itemId) > 0))
    self.ui.m_totalNum:setString(getLang("681764",data.totalLottery))

    local itemData = {type = 0, itemId = self.itemId}
     LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_picNode, 58, nil, nil, nil, true)

     self.ui.m_picNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
     self.ui.m_resetBtn:setEnabled(true)
end

function FestivalActivitiesCallTreasureNode:createPartical( data )
	-- body
    local params = {}
    params.isClearBeforeAdd = true
    params.tblParticles = {data[1]}
    params.tblPositions= {data[2]}
    createParticlesNode(params)
end


function FestivalActivitiesCallTreasureNode:playAniBegan( ... )
      local data = self.controller:getData(self.actId)
      --data.critNum = 1
      if self.animationObj and #self.aniName > 2 then
      	
      	 local name =  data.critNum <= 1 and self.aniName[2] or self.aniName[3]
      	 self.animationObj:setAnimation(0, name, false)
      end

       self.ui.m_nodePartical:removeAllChildren()
      if   data.critNum > 1 then
      	   local font = self:createCritAction(data.critNum)
           self.ui.m_nodePartical:addChild(font)
           font:setPositionX(100)
      end
    
      self.ui.m_nodePartical:addChild(self:createItemAction(data.getRewardItem)) 


      if   self.effectData[2] and self.effectData[3] then
      	  local effect = data.critNum <= 1  and self.effectData[2] or self.effectData[3]
      	  self.ui.m_nodePartical:addChild(self:createPartical(effect))
      end
end

function FestivalActivitiesCallTreasureNode:createCritAction(num)
      local hintSp = cc.LabelBMFont:create("X" .. tostring(num), "pve_fnt_boss.fnt")
      local action1 = cc.ScaleTo:create(0.5,1.2,1.2)
      local action2 = cc.FadeOut:create(0.1)
      hintSp:runAction(cc.Sequence:create(action1,action2))
      return hintSp
end
function FestivalActivitiesCallTreasureNode:createItemAction( itemData )
	-- body
	local node = cc.Node:create()
	local function createItem(  )
		-- body
		local iconSize = 70
		local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemData.itemId))
		local pic =  CCCommonUtilsForLua:call("getPropById", itemData.itemId, "icon") .. ".png"
        
        local color = CCCommonUtilsForLua:call("getPropById", itemData.itemId, "color")
		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color)))
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
		iconBg:setTag(1)
		node:addChild(iconBg)
		local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
		 node:addChild(icon)
		 icon:setTag(2)

		local itemNumLabel = cc.Label:createWithSystemFont(itemData.num, "Helvetica", 18, cc.size(0.0,0))
		node:addChild(itemNumLabel)
        itemNumLabel:setAnchorPoint(1, 0.5)
        itemNumLabel:setPosition(cc.p(iconSize/2,- iconSize/2 +15))
        itemNumLabel:setTag(3)
	
	end

	createItem()
	
	node:setScale(0,1)
     local action1 = cc.ScaleTo:create(0.1, 1, 1)
	 local action2 = cc.DelayTime:create(2.2)
     local num = node:getChildrenCount()
     for i=1,num do
    	local  item = node:getChildByTag(i)
        if item then
        	item:runAction(cc.Sequence:create(cc.DelayTime:create(1),cc.FadeOut:create(1)))
        end

    end

	 local callFunc = cc.CallFunc:create(function ( ... )
	 	-- body
	 	node:removeFromParent()
	 end)
	 node:runAction(cc.Sequence:create(action1,action2,callFunc))
	 return node
end

function FestivalActivitiesCallTreasureNode:createAnimation( fileName,jsonName,name)
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName
	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then
		    animationObj:setAnimation(0, name, true)			
			return animationObj
		end
	end
	return nil
end


--奖池预览
function FestivalActivitiesCallTreasureNode:onClickRewardPool()
	
	 if not self.ui.m_btnRewardPool:isVisible(true) then
         return
	 end
	 self:getRewardBack()
	
end
function FestivalActivitiesCallTreasureNode:getRewardBack(ref  )
	local rewardId = self.rewardPool[3]
	if not rewardId or rewardId == "" then return end
    if ref and ref:getCString() ~= rewardId then
        return
    end
	local rwd = GlobalData:call("getCachedRewardData", rewardId)

	local rwdData = arrayToLuaTable(rwd)
	
	if rwdData and #rwdData > 0 then
		local tblData = {}
		local tmpRow = {}
		for index, item in ipairs(rwdData) do
			table.insert(tmpRow, { goods_id = item.value.id, num = item.value.num })

			if #tmpRow == 4 then 
				table.insert(tblData, tmpRow)
				tmpRow = {}          
			end
		end
		if #tmpRow > 0 then 
			table.insert(tblData, tmpRow)
		end
		local view = Drequire("game.activity.DiamonDiscount.DiamondDiscountRewardView"):create(tblData,self.rewardPool[1], self.rewardPool[2])
		PopupViewController:addPopupView(view)
	else
			GlobalData:call("requestRewardData", rewardId)
	end
end
function  FestivalActivitiesCallTreasureNode:onClickGet()
	self.ui.m_getBtn:setEnabled(false)
	self.controller:reqCall(self.actId)
	
end

function FestivalActivitiesCallTreasureNode:onClickGetMore()
	if self.itemId then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
		PopupViewController:call("addPopupView", view)
	end
end

--重置
function FestivalActivitiesCallTreasureNode:onClickReset()
	self.ui.m_resetBtn:setEnabled(false)
	local data = self.controller:getData(self.actId)
	if GlobalDataCtr.getPlayerGold() < atoi(data.resetGold or 0) then
		YesNoDialog:call("gotoPayTips")
		return
	end	
	self.controller:reqReset(self.actId)
end

function FestivalActivitiesCallTreasureNode:onClickDetailBtn()

	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.helpDesc))
	PopupViewController:addPopupView(view)
end

return FestivalActivitiesCallTreasureNode
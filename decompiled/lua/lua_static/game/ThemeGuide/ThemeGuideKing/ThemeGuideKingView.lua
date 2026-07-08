 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance()

local ThemeGuideKingView = class("ThemeGuideKingView", function( )
   return PopupBaseView:create()
end)
local ThemeGuideKingScoreNode = class("ThemeGuideKingScoreNode", cc.Node) --积分,头像,名称等

--新手引导线写死

function ThemeGuideKingView:create()
	local view = ThemeGuideKingView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing4_face")
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideKingView.ccbi",0,nil,true,{"onClickDonateView","onClickBtnDesc"})
	if view:initNode(guideId) then return view end
end

function  ThemeGuideKingView:ctor()

end

function ThemeGuideKingView : initHandle()
	local function touchHandle(eventType, x, y )
			
		if self.ui.touchLayer:isVisible() and  isTouchInside(self.ui.touchLayer, x, y)  then
		
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				--return true
			end
		end 
	end
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(true)
end 

function ThemeGuideKingView:initNode() 

	

	self.heroIds = ThemeGuideKingCtl:getHeroId()
	self:setTitleName(getLang(ThemeGuideKingCtl:getActityName()))
	
	ButtonSmoker:setText(self.ui.m_btn2, "684609")

	self:initHandle()
	return true
	
end


function ThemeGuideKingView:updateActityTime()

	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	self.startTime,self.endTime = self.festivalCtl:getActivityStartAndEndTime(ThemeGuideKingCtl.m_ThemeId)

    self.endTime =  ThemeGuideKingCtl:getFinishTime()
	if not self.v_scheduleId and self.endTime > getTimeStamp() then
		 self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	 end
end 


function ThemeGuideKingView:updateHeroProgress(tbl)  --这里需要排序和上限设置
    
    self.npcId = tbl.npcId


    self.heroData = ThemeGuideKingCtl:getHeroScoreData()
	self.scoreMax = ThemeGuideKingCtl:getScoreMax()
     
     
	local npcRankList = {}
	if next(tbl.npcRank)  == nil  then
		-- body
		
			for index = 1, #self.heroIds do
				-- body
				local key = self.heroIds[index]
				local keyData = self.heroData[key]
				keyData.rank = 1
				keyData.score = 0
				keyData.scoreMax = self.scoreMax
				npcRankList[key] = keyData
			end
	else
		-- body
			local  npcRankList1 = tbl.npcRank
		

			table.sort(npcRankList1,function(a,b) return tonumber(a.score) > tonumber(b.score)  end)
		
			local maxScore = tonumber(npcRankList1[1].score) 
			local  _score = maxScore
			maxScore = math.max(self.scoreMax,maxScore)
			local  rankIndex = 1 
			for index = 1, #npcRankList1 do
				-- body
				local keyData =  npcRankList1[index]
				local key = keyData.key
				keyData.score = tonumber(keyData.score)
				keyData.scoreMax = maxScore
				keyData.pic = self.heroData[key].pic
				keyData.name = self.heroData[key].name
				if _score ~=  keyData.score  then
					-- body
					rankIndex = rankIndex + 1
					_score = keyData.score
				end
				keyData.rank  = rankIndex
				npcRankList[key] = keyData
			end
	end




	for index = 1, #self.heroIds do
		-- body
		local key = self.heroIds[index]
		local keyData = npcRankList[key] 
		
		local node =   ThemeGuideKingScoreNode:create(keyData)
		
		if self.ui["m_pNodeHero"..index] then 
			self.ui["m_pNodeHero"..index]:removeAllChildren()
			self.ui["m_pNodeHero"..index]:addChild(node)
		end 
	end
	
	
	if self.npcId == "" then
		-- body
		self:intoFirstCultivate()
	end
end

function ThemeGuideKingView:intoFirstCultivate()
       
      
    if ThemeGuideKingCtl:getCommonStorage("FisrtThemeGuideKingView","",false) then 

        return 
    end 
   self.ui.touchLayer:setVisible(true)
   local param = {}
 -- {startGuideID = gotype_para[1],lastCallBack=function ()
   param.startGuideID =  ThemeGuideKingCtl:getBeforeGuide()
   param.buttonName = "190015"
   param.buttonCallBack = function()

     self.ui.m_nodeAni:removeAllChildren()
     self.ui.m_nodeAni:setVisible(false)
     self.ui.touchLayer:setVisible(false)
	 ThemeGuideKingCtl:openViewByName(2,ThemeGuideKingCtl.LayerName.ThemeGuideKingChoiceView,true)
     
   end 
   self:setGuide(param)
   
   ThemeGuideKingCtl:setCommonStorage("FisrtThemeGuideKingView","",true)
end 

function ThemeGuideKingView:setGuide(param)
	--m_nodeAni
    self.ui.m_nodeAni:setVisible(true)
    self.ui.m_nodeAni:removeAllChildren()
	self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
   
    self.juqingNode:setPlayAni(param)

end 

function ThemeGuideKingView:onClickDonateView()

   --没有选择近选择 
    
    if self.npcId == "" then -- 为选择

		ThemeGuideKingCtl:openViewByName(2,ThemeGuideKingCtl.LayerName.ThemeGuideKingChoiceView)
		-- body
	else
		-- body
        local index = ThemeGuideKingCtl:getIndexByHeroId(self.npcId)
		ThemeGuideKingCtl:openViewByName(1,ThemeGuideKingCtl.LayerName.ThemeGuideKingDonateView,index)
	end
	
end


function ThemeGuideKingView:playGuide( paras )
    
	if not paras then 
		
		return 
	end 
	if ThemeGuideKingCtl:getCommonStorage("FisrtThemeGuideKingView1","",false) then 

        return 
    end 
	local key =  ThemeGuideKingCtl:getHeroId(paras.choseId)
	if not paras.guideId  then
		-- body
	 	ThemeGuideKingCtl:requestTGKNpcChose(key)
	   return 
	end

	if  paras.guideId and  paras.guideId == "" then
		-- body
		ThemeGuideKingCtl:requestTGKNpcChose(key)
		return 
	end
   self.ui.touchLayer:setVisible(true)
   local param = {}
   param.startGuideID = paras.guideId 
   param.buttonName = "190015"
   param.buttonCallBack = function()
     self.ui.m_nodeAni:removeAllChildren()
     self.ui.m_nodeAni:setVisible(false)
     self.ui.touchLayer:setVisible(false)
	 ThemeGuideKingCtl:requestTGKNpcChose(key)
   end 
   self:setGuide(param)
   
   ThemeGuideKingCtl:setCommonStorage("FisrtThemeGuideKingView1","",true)

end 

function ThemeGuideKingView:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_lbTime:setString(getLang('41576279', CC_SECTOA(self.m_leftTime)))
	end
	if self.m_leftTime <= 0 then
			local now = getTimeStamp()
			
			if self.startTime <= now and now < self.endTime then -- 进行中
				self.m_leftTime = self.endTime - now
				--self.ui.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
			elseif self.startTime < self.endTime and self.endTime <= now then -- 已结束
				self.ui.m_lbTime:setString(getLang("4249604"))
				self.ui.m_pNodeBuyParent:setVisible(false)
				self:closeSchedule()
			else -- 未开始或者没有数据
				local langId =  "4249603"
				self.ui.m_pNodeBuyParent:setVisible(false)
				self.ui.m_lbTime:setString(getLang(langId))
				self:closeSchedule()
			end
	end
end


function ThemeGuideKingView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


function ThemeGuideKingView:onClickBtnDesc() --排行榜

	ThemeGuideKingCtl:openViewByName(1,ThemeGuideKingCtl.LayerName.ThemeGuideRankView)

end

function ThemeGuideKingView:onEnter()

	gNotifierCenter:listen("msg_TGKScoreData", self.updateHeroProgress, self) -- 矿点解锁动画 
	gNotifierCenter:listen("msg_playGuide", self.playGuide, self)

	ThemeGuideKingCtl:requestTGKData()
    
	local finshTime = ThemeGuideKingCtl:getFinishTime()
	local nowTime = getTimeStamp()
	self.ui.m_btn2:setEnabled(not (nowTime >=  finshTime))
    self.ui.m_pNodeBuyParent:setVisible(not (nowTime >=  finshTime))
	self:updateActityTime()
end


function ThemeGuideKingView:onExit( )
 --刷新总入口icon小红点

	gNotifierCenter:ignore("msg_TGKScoreData", self.updateHeroProgress, self)
	gNotifierCenter:ignore("msg_playGuide", self.playGuide, self)
	
	self:closeSchedule()
end


--ThemeGuideKingScoreNode------------------------------
function ThemeGuideKingScoreNode:create(subConfig)
	local view = ThemeGuideKingScoreNode.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideKingScoreNode.ccbi",0,nil,true,{})
	if view:initNode(subConfig) then return view end
end

function ThemeGuideKingScoreNode:initNode(subConfig)
	
   	self.subConfig = subConfig
	self.ui.m_pLabelRank:setVisible(false)
	local picFrame = CCLoadSprite:call("getSF", subConfig.pic..".png")

	if picFrame then
		-- body
		self.ui.m_pNodeHeroIcon:setSpriteFrame(picFrame)
	end
    -- self.icon = self:getSpriteForName(self.subConfig.pic)
  
	-- if  self.icon then 
	-- 	self.icon:setAnchorPoint(cc.p(0.5,0))
	-- 	self.ui.m_pNodeHeroIcon:addChild(self.icon)
	-- end 
   
--	tolua.cast(self.ui.m_clipBlood1, "cc.ClippingRectangleNode")

    self:refreshBloodBar(tonumber(subConfig.score),tonumber(subConfig.scoreMax))
	self.ui.m_pLabelName:setString(getLang(subConfig.name))
	--self.ui.m_pLabelRank:setString(subConfig.rank)
     
    local picFrame = CCLoadSprite:call("getSF","TGKNumber"..subConfig.rank..".png")

	if picFrame then 
		self.ui.m_pLabelRank:setSpriteFrame(picFrame)

		self.ui.m_pSpriteWang:setVisible(tonumber(subConfig.rank) == 1)
	end 
     
	
	return true
end

function ThemeGuideKingScoreNode:updateRankPos()
    
	local posy = self.ui.m_pNodeBlood:getPositionY()
	local height = self.ui.m_pSpriteBar:getContentSize().height
    local scaley = self.ui.m_pSpriteBar:getScaleY()
	self.ui.m_pLabelRank:setPositionY(posy + height * scaley + 20)
end 
function ThemeGuideKingScoreNode:refreshBloodBar(curBlood,maxBlood)
    
    curBlood = curBlood and curBlood or 0
    maxBlood = maxBlood and maxBlood or 0
   
	local scale = curBlood/maxBlood

	if scale < 0.1 then 
		scale = 0.1 + 0.02 * (3 - self.subConfig.rank)
		
	end 
   
--	self.ui.m_pSpriteBar:setScaleY(scale)

    self:palyeAction(self.ui.m_pSpriteBar,scale)
	self.ui.m_lbBlood:setString(CC_ITOA_K(curBlood))

	
    -- local rect = self.ui.m_clipBlood1:getClippingRegion()
    -- rect.height = 460 * (curBlood/maxBlood)
    -- self.ui.m_clipBlood1:setClippingRegion(rect)  
    -- local perStr = string.format("%.2f", curBlood*100/maxBlood)
    -- self.ui.m_lbBlood:setString(curBlood)
    -- self.ui.m_clipBlood1:setVisible(true)
end

function ThemeGuideKingScoreNode:getSpriteForName(name)

	local picFrame = CCLoadSprite:call("getSF", name..".png")
    return   cc.Sprite:createWithSpriteFrame(picFrame) or nil
end 

function ThemeGuideKingScoreNode:refreshIcon(subConfig) --刷新状态没钱无用
    
	local state ,time =  ThemeGuideKingCtl:getConfigState(self.subConfig)
	if state == 2 then
		-- body
		CCCommonUtilsForLua:call("setSpriteGray", self.icon, true)
	end

 --状态
end


function ThemeGuideKingScoreNode:palyeAction(node,scale_y)
    

	node:stopAllActions()
	node:setScaleY(0)
	cc.Show:create()

    local scaleTo = cc.Spawn:create( cc.Show:create(),cc.EaseExponentialOut:create(cc.ScaleTo:create(1,node:getScaleX(),scale_y)))
	local action = cc.Sequence:create(scaleTo,cc.CallFunc:create(function ()
		self:updateRankPos()
		self.ui.m_pLabelRank:setVisible(true)
	end))

	
	node:runAction(action)
end 



function ThemeGuideKingScoreNode:touchIcon() --更具node点跳转不同的活动
    

	local state ,time =  ThemeGuideKingCtl:getConfigState(self.subConfig)

	if state == 1 then
		-- body
		ThemeGuideKingCtl:setJumpActity(self.subConfig.nodeId)
	elseif state == 0 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512583"))
	end


end


function ThemeGuideKingScoreNode:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 elseif eventType == "moved" then  
		 return self:onTouchMoved(x, y)  
	 else 
		 return self:onTouchEnded(x, y)  
	 end
  end
  self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self:registerScriptTouchHandler(touchHandle)
  self:setTouchEnabled(true)
  self:setSwallowsTouches(false)
end



function ThemeGuideKingScoreNode:onEnter()
 	 
   

end

function ThemeGuideKingScoreNode:requestEvent()

end

function ThemeGuideKingScoreNode:onCleanup()

end

function ThemeGuideKingScoreNode:onExit()

end

return ThemeGuideKingView

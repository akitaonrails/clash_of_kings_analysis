 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local  SpringFestivalThemeCtl = require("game.SpringFestivalTheme.SpringFestivalThemeCtl").getInstance()

local SpringFestivalThemeMainView = class("SpringFestivalThemeMainView", function( )
   return PopupBaseView:create()
end)
local SpringFestivalThemeMainIcon = class("SpringFestivalThemeMainIcon", cc.Layer)

function SpringFestivalThemeMainView:create()
	local view = SpringFestivalThemeMainView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "NewYearMain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
	utils.getExtendClass( "Template_ui" ):create(view,"SpringFestivalThemeMainView.ccbi",0,nil,true,{"onRedEnvelopes"})
	if view:initNode() then return view end
end

function  SpringFestivalThemeMainView:ctor()

end

function SpringFestivalThemeMainView:getSpine(spineName)

	local atlas = "sk_"..spineName..".atlas"
	local josn = spineName..".json"
   --'animation' 
  return   self:createAnimation(atlas,josn)
end 

function SpringFestivalThemeMainView:createAnimation( fileName,jsonName)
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

function SpringFestivalThemeMainView:initNode( ) 


	CCLoadSprite:call("loadDynamicResourceByName", "SpringFestivalTheme_face")
	

	

	self:refreshUI()

	-- local function touchHandle(eventType, x, y )
		 
    local light = self:getSpine("nyf_dengchuan")

	if light then 

		light:setAnimation(0, "animation", true)
		self.ui.m_pNodeDeng:addChild(light)
	end 
    

	local fire = self:getSpine("nyf_yanhua")

	if fire then 
		fire:setAnimation(0, "animation", true)
		self.ui.m_pNodeFire:addChild(fire)
	end 

	-- 	if self.ui.touchLayer:isVisible() and  isTouchInside(self.ui.touchLayer, x, y)  then
	-- 		Dprint("touchHandle")
	-- 		if eventType == "began" then
	-- 			return true
	-- 		elseif eventType == "moved" then
			
	-- 		else
				
	-- 			--return true
	-- 		end
	-- 	end 
	-- end
	-- self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	-- self.ui.touchLayer:setTouchEnabled(true)
	-- self.ui.touchLayer:setSwallowsTouches(true)
	--策划祝福

	self : addButtonPartivle(self.ui.m_pNodeTx)

	return true
	
end



function SpringFestivalThemeMainView:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 end
  end
  self.ui.m_layerPageIcon:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_layerPageIcon:registerScriptTouchHandler(touchHandle)
  self.ui.m_layerPageIcon:setTouchEnabled(true)
  self.ui.m_layerPageIcon:setSwallowsTouches(true)
end
function SpringFestivalThemeMainView:onTouchBegan( x,y )


end




function SpringFestivalThemeMainView:refreshUI()
   self.configs = SpringFestivalThemeCtl:getMainConfig()

   for k,v in pairs(self.configs) do  
     
	 local node =   SpringFestivalThemeMainIcon:create(v)

	  if self.ui["m_pNode"..v.nodeId] then 
        self.ui["m_pNode"..v.nodeId]:removeAllChildren()
		self.ui["m_pNode"..v.nodeId]:addChild(node)
	  end 
   end 

end

function SpringFestivalThemeMainView:updateRedEnvelopes(tbl)

    
	local  isEnabled = (tbl.hasSign ~= nil) and  (tbl.hasSign == "0") --未打卡

	self.ui.m_pRedEnvelopes:setEnabled(isEnabled) --需要一个不可点击的图片
    self.ui.m_pNodeTx:setVisible(isEnabled)
	self.ui.m_pRedEnvelopes:setVisible(isEnabled)
end

function SpringFestivalThemeMainView:onRedEnvelopes()
   
	self.ui.m_pRedEnvelopes:setEnabled(false)
	SpringFestivalThemeCtl:requestThemenReward()
 
end

function SpringFestivalThemeMainView:onEnter( )

	require("game.activity.NewYearGiftbag.NewYearGiftbagMgr").getInstance():firstPopupView()
	gNotifierCenter:listen("msg_updateRedEnvelopes", self.updateRedEnvelopes, self) -- 矿点解锁动画 
    self:setTitleName(getLang("52512590"))
end


function SpringFestivalThemeMainView:onExit( )
 --刷新总入口icon小红点

	gNotifierCenter:ignore("msg_updateRedEnvelopes", self.updateRedEnvelopes, self)
	
end

function SpringFestivalThemeMainView:onCleanup()

 
end


function SpringFestivalThemeMainView:addButtonPartivle(node)
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			--particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			node:addChild(particle)
		end
	end
end 

--SpringFestivalThemeMainIcon------------------------------
function SpringFestivalThemeMainIcon:create(subConfig,pNode)
	local view = SpringFestivalThemeMainIcon.new()
	utils.getExtendClass( "Template_ui" ):create(view,"SpringFestivalThemeMainIcon.ccbi",0,nil,true,{})
	if view:initNode(subConfig,pNode) then return view end
end

function SpringFestivalThemeMainIcon:initNode(subConfig,pNode)
	

   
   	self.subConfig = subConfig
   
   
    self.icon = self:getSpriteForName(self.subConfig.icon)
   
	if  self.icon then 
		--self.icon:setAnchorPoint(cc.p(0.5,0))
		self.ui.m_pNodeImg:addChild(self.icon)
	end 
    
    self.spine = nil 
 	if self.subConfig.spineName then 
		self.spine = self:getSpine(self.subConfig.spineName)
        
		if self.spine then

		    local offset = string.split(self.subConfig.offset,"|")
            
			local x = tonumber(offset[1])
			local y = tonumber(offset[2])

			-- 女孩  0｜9
			--对联 -5｜0
			--食物 0｜10

			self.spine:setPosition(ccp(x,y))
			self.spine:setAnimation(0, "animation", true)

			self.ui.m_pNodeSpine:addChild(self.spine)
		end 
  

	end 

    local  height = self.icon:getContentSize().height/2
    local pos  = string.split(self.subConfig.tittleOffset,"|")	
   

	local offsetx = tonumber(pos[1])
	local offsety = tonumber(pos[2])
	self.ui.m_pNodekuang:setPosition(ccp(offsetx,height+offsety))
    
	--self.ui.m_pNodekuang:setPosition(ccp(0,height+20))

	self.ui.m_pMarqueeName:setString(getLang(subConfig.name))
	--self.ui.m_pMarqueeDes:setString(getLang(subConfig.des))
	self:registerTouch()
    self:refreshIcon()
	return true
end

function SpringFestivalThemeMainIcon:getSpriteForName(name)

	local picFrame = CCLoadSprite:call("getSF", name..".png")
    return   cc.Sprite:createWithSpriteFrame(picFrame) or nil
end 

function SpringFestivalThemeMainIcon:refreshIcon(subConfig) --刷新状态没钱无用
    
	-- local state ,time =  SpringFestivalThemeCtl:getConfigState(self.subConfig)
	-- if state == 2 then
	-- 	-- body
	-- 	--CCCommonUtilsForLua:call("setSpriteGray", self.icon, true) 
	-- end

 --状态
end

function SpringFestivalThemeMainIcon:touchIcon() --更具node点跳转不同的活动
    

	local state ,time =  SpringFestivalThemeCtl:getConfigState(self.subConfig)
	
	if state == 1 then
		-- body
		SpringFestivalThemeCtl:setJumpActity(self.subConfig.nodeId)
	elseif state == 0 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512583"))
	end


end

function SpringFestivalThemeMainIcon:updateSpineState()
	local state ,time =  SpringFestivalThemeCtl:getConfigState(self.subConfig)
    self.ui.m_pNodeSpine:setVisible(state == 1)
end 

function SpringFestivalThemeMainIcon:registerTouch(  )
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
function SpringFestivalThemeMainIcon:onTouchBegan( x,y )
 --可解锁
	if self.icon and isTouchInsideVis(self.icon, x, y) then --检测晕
		-- body

		return true
		
	end
	
	if self.ui.m_pScale9SpriteTouch and isTouchInsideVis(self.ui.m_pScale9SpriteTouch, x, y) then 
		-- body
		return true
	end
  return false

end
function SpringFestivalThemeMainIcon:onTouchMoved(x, y)
 
end

function SpringFestivalThemeMainIcon:onTouchEnded(x, y)
   

 	 self:touchIcon()

end

function SpringFestivalThemeMainIcon:getSpine(spineName)

	 local atlas = "sk_"..spineName..".atlas"
	 local josn = spineName..".json"
	--'animation' 
   return   self:createAnimation(atlas,josn)
end 

function SpringFestivalThemeMainIcon:createAnimation( fileName,jsonName)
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

function SpringFestivalThemeMainIcon:onEnter()
 	self:updateSpineState()
	 self.m_leftTime = 0 
	self:updateActityTime()
end

function SpringFestivalThemeMainIcon:requestEvent()

end
function SpringFestivalThemeMainIcon:onCleanup()

end
function SpringFestivalThemeMainIcon:onExit()
	self:closeSchedule()
end

function SpringFestivalThemeMainIcon:updateActityTime()

	
	local state ,time =  SpringFestivalThemeCtl:getConfigState(self.subConfig)
     
	self.state  = state
	self.endTime = time

	if state ~= 2  then
		-- body
		if not self.v_scheduleId and self.endTime > getTimeStamp() then

			
			self:updateTime(1)
			self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	   end
	else 
		self.ui.m_pMarqueeDes:setString(getLang("4249604"))
	end

	self:updateSpineState()
end 


function SpringFestivalThemeMainIcon:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
		self.m_leftTime = 0 
	end
end

function SpringFestivalThemeMainIcon:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt

		local  stateString = (self.state == 0) and "105804" or "105805"
		self.ui.m_pMarqueeDes:setString(getLang(stateString, CC_SECTOA(self.m_leftTime)))
        
		if not self.ui.m_pMarqueeDes:isVisible() then 
			self.ui.m_pMarqueeDes:setVisible(true)
		end 
 		
	end
	if self.m_leftTime <= 0 then
			local now = getTimeStamp()
			if  now < self.endTime then -- 进行中
				self.m_leftTime = self.endTime - now
			elseif  self.endTime <= now then -- 这里要发消息
				 
				self.ui.m_pMarqueeDes:setVisible(false)
				self:closeSchedule()
				self:updateView()
			end
	end
end

function SpringFestivalThemeMainIcon:updateView()

	self:updateActityTime()
end 

return SpringFestivalThemeMainView

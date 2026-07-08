local CiviMiracleSacrificeNode = class("CiviMiracleSacrificeNode",
	function()
		return cc.Layer:create()
	end
)

local SacrificeParticleFormat = "xj_fx_%d"

local SoulSacrificeType = 2
local NormalSacrificeType = 1

local beliefItemId = 213577
local impressItemId = 213578

local flytime = 1.8

function CiviMiracleSacrificeNode:create(viewSize)
	local node = CiviMiracleSacrificeNode.new()
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleSacrificeNode_ui"):create(node, 0, viewSize)
	if node:initNode() then
		return node
	end
end


function CiviMiracleSacrificeNode:initNode()
	self.canSacrifice = false
	self.ui.m_soulLabel:setString(getLang("250025"))
	self.ui.m_normalLabel:setString(getLang("250024"))

	self:addParticles()

	--注册监听
	if CCCommonUtilsForLua:isFunOpenByKey("wonders_tap") then
	 	registerTouchHandler(self)
	    self:setTouchEnabled(true)
	   
	    --self.ui.m_normalBtn:setSwallowsTouches(true)
	    self.ui.m_normalBtn:setEnabled(false)
	    self.ui.m_soulBtn:setEnabled(false)   
        self.ui.m_lbTip:setVisible(true)
        self.ui.m_lbTip:setString(getLang("5502599"))
	 end
	
	

	local isPad = CCCommonUtilsForLua:isIosAndroidPad()
	LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = beliefItemId,
                            desScale = isPad and 1.8 or 1,
                        },
            iconNode = self.ui.m_showItemNode1,
            iconSize = 56,
            beTouch = true,
        }
    )

	LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = impressItemId,
                            desScale = isPad and 1.8 or 1,
                        },
            iconNode = self.ui.m_showItemNode2,
            iconSize = 56,
            beTouch = true,
        }
    )


    --连按数据 初始化
    self.m_continuePressData = {
         normal = {
                    continueTime = 0,
                    isPlayAni = false,              
                    endTime  =0,
                  },
          soul = {
                    continueTime = 0,
                    isPlayAni = false,                
                    endTime  =0
                  }

    }
    self.m_continuePressTimeInterval = {1,1/5,1/10}


	-- CCCommonUtilsForLua:call("createGoodsIcon", beliefItemId, self.ui.m_showItemNode1, CCSizeMake(56, 56))
	self.ui.m_showItemNode1:getChildByTag(GOODS_BG_TAG):removeFromParent()
	-- CCCommonUtilsForLua:call("createGoodsIcon", impressItemId, self.ui.m_showItemNode2, CCSizeMake(56, 56))
	self.ui.m_showItemNode2:getChildByTag(GOODS_BG_TAG):removeFromParent()

	return true
end


function CiviMiracleSacrificeNode:addParticles( ... )
	self.path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/CiviMiracleParticle/"

	self.format = self.path .. SacrificeParticleFormat

	for index = 1, 1 do
		local path = string.format(self.format , index)
		local par = ParticleController:call("createParticleForLua", path)
		self.ui.m_particleNode5:addChild(par)
	end

	for index = 2, 4 do
		local path = string.format(self.format , index)
		local par = ParticleController:call("createParticleForLua", path)
		self.ui.m_particleNode6:addChild(par)
	end

	local isPad = CCCommonUtilsForLua:isIosAndroidPad()
	if isPad then
		self.ui.m_particleNode5:setPositionY(self.ui.m_particleNode5:getPositionY() + 168)
		self.ui.m_particleNode6:setPositionY(self.ui.m_particleNode6:getPositionY() + 168)
	end

	for index = 5, 7 do
		local path = string.format(self.format , index)
		local par = ParticleController:call("createParticleForLua", path)

		if index == 5 then
			self.ui.m_upNode1:addChild(par)
		else
			self.ui.m_particleNode1:addChild(par)
		end
	end

	for index = 8, 10 do
		local path = string.format(self.format , index)
		local par = ParticleController:call("createParticleForLua", path)
		if index == 8 then
			self.ui.m_upNode2:addChild(par)
		else
			self.ui.m_particleNode2:addChild(par)
		end
	end
end

function CiviMiracleSacrificeNode:flyParticle(isNormal)
	local src = isNormal and self.ui.m_particleNode1 or self.ui.m_particleNode2
	local dst = self.ui.m_particleNode6

	local srcPx, srcPy = src:getPosition()
	local dstPx, dstPy = dst:getPosition()


	local parentNode = src:getParent()
	local flyNode = cc.Node:create()
	flyNode:setPosition(srcPx, srcPy)
	parentNode:addChild(flyNode)

	if isNormal then
		for index = 11, 13 do
			local path = string.format(self.format , index)
			local par = ParticleController:call("createParticleForLua", path)
			flyNode:addChild(par)
		end
	else
		for index = 14, 16 do
			local path = string.format(self.format , index)
			local par = ParticleController:call("createParticleForLua", path)
			flyNode:addChild(par)
		end
	end


	local function removeSelf() flyNode:removeFromParent() end
	local moveBy = cc.MoveTo:create(flytime, ccp(dstPx, dstPy))
	local ease = cc.EaseExponentialOut:create(moveBy) 
	local callfunc = cc.CallFunc:create(removeSelf)
	local seq = cc.Sequence:create(ease, callfunc)
	flyNode:runAction(seq)
end

function CiviMiracleSacrificeNode:refreshSacrifice(param)
	local data = dictToLuaTable(param)
	
	if atoi(data.infoDic.type) == NormalSacrificeType then
		if self.m_waitInterface1 ~= nil then
	        self.m_waitInterface1:call("remove")
	        self.m_waitInterface1 = nil
		end
	end

	if atoi(data.infoDic.type) == SoulSacrificeType then
	    if self.m_waitInterface2 ~= nil then
	        self.m_waitInterface2:call("remove")
	        self.m_waitInterface2 = nil
		end
	end

	if data.convert then
		local str = string.format("%s%%", data.convert)
		self.ui.m_convertLabel:setString(getLang("682736", str))
		self.ui.m_convertNode:setVisible(true)
	end

	if data.normal and data.high and data.itemId then
		self.ui.m_itemNum1:setString(CC_CMDITOA(data.normal))
		self.ui.m_itemNum2:setString(CC_CMDITOA(data.high))

		self.highEnough = true
		self.normalEnough = true

		local tinfo = ToolController:call("getToolInfoForLua", atoi(data.itemId))
		if tinfo then
			local itemCnt = tinfo:call("getCNT")
			self.ui.m_itemNum3:setString(CC_CMDITOA(itemCnt))

			if itemCnt < atoi(data.high) then
				self.highEnough = false
			end

			if itemCnt < atoi(data.normal) then
				self.normalEnough = false
			end
		end

		for i = 1, 3, 1 do
			local iconNode = self.ui["m_itemNode" .. i]
			LibaoCommonFunc.createDataItemTouchNode(
		        {
		            itemData = {
		                            type = 0,
		                            itemId = atoi(data.itemId),
		                            desScale = isPad and 1.8 or 1,
		                        },
		            iconNode = iconNode,
		            iconSize = 56,
		            beTouch = true,
		        }
		    )
		    iconNode:getChildByTag(GOODS_BG_TAG):removeFromParent()
		end

		self:refreshBase()

		--免费普通献祭次数
		self.freeTimes = atoi(data.freeTimes)  

		self.ui.m_itemBg1:setVisible(true)
		self.ui.m_itemNode1:setVisible(true)

		if self.freeTimes > 0 then
			self.ui.m_itemBg1:setVisible(false)
			self.ui.m_itemNode1:setVisible(false)
			self.ui.m_itemNum1:setString(getLang("250074", tostring(self.freeTimes)))
		end

		if not self.highEnough then
			self.m_continuePressData.soul.isPlayAni = false	

		end

		if self.freeTimes <=0 and not self.normalEnough then
			self.m_continuePressData.normal.isPlayAni = false	

		end

		self.canSacrifice = true
	end
end

function CiviMiracleSacrificeNode:refreshBase()
	local tinfo1 = ToolController:call("getToolInfoForLua", beliefItemId)
	if tinfo1 then
		local itemCnt = tinfo1:call("getCNT")
		self.ui.m_showItemNum1:setString(CC_CMDITOA(itemCnt))
	end

	local tinfo2 = ToolController:call("getToolInfoForLua", impressItemId)
	if tinfo2 then
		local itemCnt = tinfo2:call("getCNT")
		self.ui.m_showItemNum2:setString(CC_CMDITOA(itemCnt))
	end
end

function CiviMiracleSacrificeNode:onEnter( ... )
	local function callback1(param) self:refreshSacrifice(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "civiMiracle.data")

	local function callback2(param) self:refreshSacrifice(param) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "civiMiracle.sacrifice")

	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").getSacrificeData()

	  if CCCommonUtilsForLua:isFunOpenByKey("wonders_tap") then
	 	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
	  end
	
end

function CiviMiracleSacrificeNode:onExit( ... )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.data") 
    CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.sacrifice")
     if CCCommonUtilsForLua:isFunOpenByKey("wonders_tap") then
     	 self:getScheduler():unscheduleScriptEntry(self.m_entryId)
     end
   
end

function CiviMiracleSacrificeNode:onTouchBegan( x,y )
   local isTrue =false
	if self.ui.m_normalBtn:isVisible(true)  and touchInside(self.ui.m_normalBtn, x, y) then 	 
	  self:touchNormalBtn(self.ui.m_normalBtn,cc.CONTROL_EVENTTYPE_TOUCH_DOWN)     
       isTrue =  true
    end

    if self.ui.m_normalBtn:isVisible(true)  and touchInside(self.ui.m_soulBtn, x, y) then 	 
	  self:touchSoulBtn(self.ui.m_soulBtn,cc.CONTROL_EVENTTYPE_TOUCH_DOWN)     
       isTrue =  true
    end

    return isTrue
	
end

function CiviMiracleSacrificeNode:onTouchEnded( x,y )
	if  self.m_continuePressData.normal.isPlayAni then 		
	    self:touchNormalBtn(self.ui.m_normalBtn,cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)       
    end
    if self.m_continuePressData.soul.isPlayAni then  		
	    self:touchSoulBtn(self.ui.m_soulBtn,cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE) 
      
    end
	
end

function CiviMiracleSacrificeNode:update(dt)
   for k,v in pairs(self.m_continuePressData) do   	  

   	   if v.isPlayAni then
   	   	  v.continueTime =  v.continueTime + dt 

	       if v.continueTime >= v.endTime then

		        local requestType = NormalSacrificeType
               
		        local isNormal = false
		       
		        if k == "soul" then
	                requestType = SoulSacrificeType
	               -- self.m_waitInterface2 = GameController:call("showWaitInterface1", self.ui.m_soulBtn)
	                
	            elseif k == "normal" then
                    --self.m_waitInterface1 = GameController:call("showWaitInterface1",self.ui.m_normalBtn)
                    isNormal = true
                   
		        end	               
		         
				 Drequire("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").sacrifice(requestType)
		         self:flyParticle(isNormal)    	

		       	  --计算 播放动画的下一时间点
		       	if  v.continueTime < 3 then
		       	  	v.endTime = v.endTime + 1
		       	elseif v.continueTime >=3 and v.continueTime < 5 then
			        v.endTime = v.endTime + 1/5
		       	elseif v.continueTime >= 5 then
		            v.endTime = v.endTime + 1/10
		       	end      	 
	       	    	  
	        end     

   	   end

   end

end

function CiviMiracleSacrificeNode:onNormalClick()

	if  CCCommonUtilsForLua:isFunOpenByKey("wonders_tap") then
		return
	end

	if self.canSacrifice then 
		if self.normalEnough or self.freeTimes > 0 then
			self.m_waitInterface1 = GameController:call("showWaitInterface1", self.m_normalBtn)
			 Drequire("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").sacrifice(NormalSacrificeType)
			 self:flyParticle(true)
		else			
		   CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))		
		end
	end

end

function CiviMiracleSacrificeNode:onSoulClick()
	if  CCCommonUtilsForLua:isFunOpenByKey("wonders_tap") then
		return
	end
	if self.canSacrifice then
		if self.highEnough then	
		   	self.m_waitInterface2 = GameController:call("showWaitInterface1", self.m_soulBtn)
		   	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").sacrifice(SoulSacrificeType)
		   	self:flyParticle(false)			
		else			
		   CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
						
		end
	end
end



function CiviMiracleSacrificeNode:touchNormalBtn(pSender, event)
    Dprint("CiviMiracleSacrificeNode:onNormalClick--",cc.CONTROL_EVENTTYPE_TOUCH_DOWN,event)
    
	if self.canSacrifice then 
		if (self.normalEnough or self.freeTimes > 0) and event == cc.CONTROL_EVENTTYPE_TOUCH_DOWN then	
			
			self.m_continuePressData.normal.isPlayAni = true			
		else
			 Dprint("CiviMiracleSacrificeNode:touchNormalBtn--remove")
		    self.m_continuePressData.normal.isPlayAni = false
			self.m_continuePressData.normal.continueTime = 0
			self.m_continuePressData.normal.endTime = 0

			if(not self.normalEnough and self.freeTimes <= 0) then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
			end	
			
		end
	end
end

function CiviMiracleSacrificeNode:touchSoulBtn( pSender, event )
	if self.canSacrifice then
		if self.highEnough and event == cc.CONTROL_EVENTTYPE_TOUCH_DOWN then		    			
			self.m_continuePressData.soul.isPlayAni = true	
			
		else
		    self.m_continuePressData.soul.isPlayAni = false
			self.m_continuePressData.soul.continueTime = 0
			self.m_continuePressData.soul.endTime = 0
			if(not self.highEnough) then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
			end

		end
	end
end

function CiviMiracleSacrificeNode:onGetBtnClick( ... )
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("213576")
	PopupViewController:call("addPopupView", view)
end

function CiviMiracleSacrificeNode:onQMarkBtnClick()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("682737"))
	PopupViewController:addPopupView(view)
end

return CiviMiracleSacrificeNode

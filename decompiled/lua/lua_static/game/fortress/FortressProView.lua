local FortressProView = class("FortressProView", function (  )
	return cc.Node:create()
end)
local FortressProNode = class("FortressProNode", function (  )
	return cc.Node:create()
end)

function FortressProView:ctor( data )
	self.data = data
end

function FortressProView.create( data )
	local ret = FortressProView.new(data)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function FortressProView:initSelf(  )
	if nil == self.data then
		return false
	end

	if #self.data == 0 then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressProView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("node == nil !!!!!")
        return false
    end
    self:addChild(node)

	CCLoadSprite:call("doResourceByCommonIndex", 101, true)
	-- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end
    scrollView:setDelegate()
    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)

    self.m_mountNode:removeFromParent()
    self.scrollView:addChild(self.m_mountNode)
    self.m_mountNode:setPositionX(5)

    self:refreshPro()
	return true
end

function FortressProView:scrollViewDidScroll( view )
    local dx = self.scrollView:getContentOffset().x
    if (dx > 0) then
        self.scrollView:setContentOffset(cc.p(0, 0))
    end
end

function FortressProView:refreshPro(  )
	self.m_mountNode:removeAllChildren()

	local mark = 0
	for i=1,#self.data do
		local tdata = self.data[i]
		local node = FortressProNode.new(tdata)
		if i == 3 or i == 6 or i == 9 then
			node:setIsSpecial(true)
		else
			node:setIsSpecial(false)
		end
		node:setPositionX((i - 1) * 166)
		self.m_mountNode:addChild(node)
		if mark == 0 and node:shouldBeShow() then
			if i >= #self.data - 2 and #self.data > 2 then
				mark = #self.data - 2
			else
				mark = i
			end
		end
	end

	if mark == 0 then
		mark = 1
	end

	local totalW = #self.data * 166
	totalW = totalW + self.m_mountNode:getPositionX() + 100

	self.scrollView:setContentSize(cc.size(totalW, self.m_listNode:getContentSize().height))
	self.scrollView:setContentOffset(cc.p(-166 * (mark - 1), 0))
end








function FortressProNode:ctor( data )
	self.data = data

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressProNode"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("node == nil !!!!!")
        return false
    end
    self:addChild(node)

    self:refreshView()

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:addChild(self.touchLayer)
end

function FortressProNode:getType(  )
	return tonumber(self.data.type)
end

function FortressProNode:onEnter(  )
	local function onPointDataBack( ref )
		self:refreshView()
	end
	local handler1 = self:registerHandler(onPointDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_point_data_back")


    local function onMyRwdBack( ref )
    	if self:getType() == 1 or self:getType() == 4 then
    		self:refreshView()
    	end		
	end
	local handler1 = self:registerHandler(onMyRwdBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_my_rwd_back")

	local function onAllRwdBack( ref )
		if 2 ~= self:getType() then
			return
		end
		self:refreshView()
	end
	local handler1 = self:registerHandler(onAllRwdBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_all_rwd_back")

	local function onExpedRwdBack( ref )
		if 3 ~= self:getType() then
			return
		end
		self:refreshView()
	end
	local handler1 = self:registerHandler(onExpedRwdBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_exp_rwd_back")

	local function onGetRwdDataBack( ref )
		if self.isRequesting ~= true then
			return
		end
		if nil == ref then
			return
		end
		local reward = ref:getCString()
		if reward ~= self.data.reward then
			return
		end
		self.isRequesting = false
		self:showRwdGetView()
	end
	
	local handler1 = self:registerHandler(onGetRwdDataBack)
	 registerScriptObserver(self, self.onEventGetRewardError,"msg_get_my_reward")
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function FortressProNode:onExit(  )
	unregisterScriptObserver(self, msg_get_my_reward)	
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_point_data_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_my_rwd_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_all_rwd_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_exp_rwd_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_GET_REWARD_DETAIL_BACK")

end
function FortressProNode:onEventGetRewardError(dict)

    if nil == dict then
		return 
	end

	local dataTbl = dictToLuaTable(dict)
	if  nil == dataTbl then
		return 
	end	 
   if dataTbl.id ~= self.data.id then
   	  return 
   end

   local scienceId = tonumber(self.data.science_quest)  

   local errorCode = dataTbl.errorCode
  
   --Dprint("howYesNoFun--scienceCondition------scienceId111-",self.data.science_quest,errorCode)
   if(tonumber(errorCode) == 170959) then

   	    YesNoDialog:call("showYesNoFun",  getLang("170959"), cc.CallFunc:create(function (  )   	    	  
   	    	    
   	    	    local scienceCondition = self.data.science_quest
   	    	    if scienceCondition ~= nil and scienceCondition ~= "" then
			       scienceCondition = string.split(scienceCondition, ";")
                   if #scienceCondition == 2 then
                   	   scienceId = tonumber(scienceCondition[1])
                   end			      
			    end
			     Dprint("showYesNoFun--scienceId--",scienceId)
			    if scienceId > 0 then
			    	local dict = CCDictionary:create()
                    dict:setObject(CCString:create("SciencePopupView"), "name")
	                dict:setObject(CCString:create(scienceId), "scienceId")
	                LuaController:call("openPopViewInLua", dict)
			    end   	    	   
				
			end), getLang("4249717"), nil, getLang("cancel_btn_label"))
       
   else
        CCCommonUtilsForLua:call("flyText", getLang(errorCode))
   end
end

function FortressProNode:refreshView(  )
	local data = self.data
	local now = 0
	if self:getType() == 1 or self:getType() == 4 then
		now = FortressController.getInstance():getMyPoint()
	elseif self:getType() == 2 then
		now = FortressController.getInstance():getMyAlliancePoint()
	elseif self:getType() == 3 then
		now = FortressController.getInstance():getExpedPoint()
	end
	
	local bottom = tonumber(data.bottom)
	MyPrint(bottom)
	local top = tonumber(data.target)
	MyPrint(top)

	-- if now >= bottom then
	-- 	self.m_topLabel:setString(CC_ITOA_K(top))
	-- else
	-- 	self.m_topLabel:setString("")
	-- end
	self.m_topLabel:setString(CC_ITOA_K(top))
	if bottom == 0 then
		self.m_bottomLabel:setString("0")
	end

	local overBottom = now - bottom
	overBottom = math.max(0, overBottom)
	local pro = overBottom / (top - bottom)
	pro = math.min(1, pro)
	pro = math.max(0, pro)
	MyPrint("pro ", pro)
	self.m_bar:setScaleX(pro)
	self.m_parNode:setPositionY(self.m_bar:getPositionY())
	self.m_parNode:setPositionX(self.m_bar:getPositionX() + self.m_bar:getContentSize().width * pro)
	self.m_parNode:removeAllChildren()
	if pro >= 1 or now < bottom then
		self.m_parNode:setVisible(false)
	else
		self.m_parNode:setVisible(true)
		local beginColor = cc.c4b(0, 0, 0, 0)
		local endColor = cc.c4b(0, 0, 0, 0)
		for i = 1, 3 do
			local path = string.format("Loading_%d", i)
			local particle = ParticleController:call("createParticle", path)
			if (i == 1) then
				beginColor = cc.c4b(255 / 255, 200 / 255, 100 / 255, 100 / 255)
			elseif (i == 2) then
				beginColor = cc.c4b(255 / 255, 200 / 255, 0 / 255, 100 / 255)
			else
				beginColor = cc.c4b(255 / 255, 255 / 255, 255 / 255, 100 / 255)
			end

			particle:setStartColor(beginColor)
			particle:setEndColor(endColor)
			particle:setContentSize(cc.size(1000, 1000))
			self.m_parNode:addChild(particle)
		end
	end
	
	self.m_boxParNode:removeAllChildren()
	self.m_boxParNode2:removeAllChildren()
	self.m_boxParNode2:setScale(0.8)
	if FortressController.getInstance():isHasGetReward(data.id) == false then
		-- CCCommonUtilsForLua:call("setSpriteGray", self.m_box, false)
		self.m_box:setDisplayFrame(CCLoadSprite:call("loadResource", "item302.png"))

		if pro >= 1 then
			-- 显示可领取特效
			local prefix = "Feedback_"
			local count = 4
			for i = 2, count do
				local particle = ParticleController:call("createParticle", prefix .. i)
				particle:setPositionType(1)
				particle:setContentSize(cc.size(1000, 1000))

				self.m_boxParNode:addChild(particle)
			end

			local particle2 = ParticleController:call("createParticle", "Feedback_1")
			particle2:setContentSize(cc.size(1000, 1000))
			particle2:setPositionType(1)
			self.m_boxParNode2:addChild(particle2)
		end
	else
		-- CCCommonUtilsForLua:call("setSpriteGray", self.m_box, true)
		self.m_box:setDisplayFrame(CCLoadSprite:call("loadResource", "quest_box.png"))

	end

	if pro < 1 then
		CCCommonUtilsForLua:call("setSpriteGray", self.m_box, true)
	else
		CCCommonUtilsForLua:call("setSpriteGray", self.m_box, false)
	end

	if CCCommonUtilsForLua:isFunOpenByKey("star_achievement") and data.rewardStar then
		self.m_box:removeAllChildren()
		local spr = CCLoadSprite:createSprite("tubiao70.png")
		spr:setPosition(20,20)
		self.m_box:addChild(spr)
	end
end

function FortressProNode:setIsSpecial( isSpecial )
	if isSpecial then
		self.m_box:setScale(1.1)
	else
		self.m_box:setScale(0.9)
	end
end

function FortressProNode:shouldBeShow(  )
	local data = self.data
	local now = 0
	if self:getType() == 1 or self:getType() == 4 then
		now = FortressController.getInstance():getMyPoint()
	elseif self:getType() == 2 then
		now = FortressController.getInstance():getMyAlliancePoint()
	elseif self:getType() == 3 then
		now = FortressController.getInstance():getExpedPoint()
	end

	local bottom = tonumber(data.bottom)
	local top = tonumber(data.target)

	if now < bottom then
		return false
	end

	if now >= bottom and now < top then
		return true
	end

	if FortressController.getInstance():isHasGetReward(data.id) == false then
		return true
	end
end

function FortressProNode:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.m_touchNode, x, y)
		and self:getParent():isVisible()
		then
		return true
	end

	return false
end

function FortressProNode:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

	if isTouchInside(self.m_touchNode, x, y) == false then
		return
	end

	local data = self.data
	GlobalData:call("checkAndRequestRewardData", data.reward)
	local rwdData = GlobalData:call("getCachedRewardData", data.reward)
	if nil == rwdData then
		self.isRequesting = true
		return
	end
	self:showRwdGetView()
end

function FortressProNode:showRwdGetView(  )
	MyPrint("FortressProNode:showRwdGetView")
	local myPoint = FortressController.getInstance():getMyPoint()
	if self:getType() == 2 then
		myPoint = FortressController.getInstance():getMyAlliancePoint()
	elseif self:getType() == 3 then
		myPoint = FortressController.getInstance():getExpedPoint()
	end
	local data = self.data
	local rwdData = GlobalData:call("getCachedRewardData", data.reward)
	rwdData = arrayToLuaTable(rwdData)

	local view = nil 
    
	if CCCommonUtilsForLua:isFunOpenByKey("star_achievement") and data.rewardStar then
		view = Drequire("game.fortress.ExpeditionScoreRewardView"):create(data.rewardStar ,rwdData, getLang(data.name))
	else
		require("game.CommonPopup.RewardShowAndGetView")
		view = RewardShowAndGetView.create(rwdData, getLang(data.name))
	end
	
	if nil ~= view then
		-- 170920=需要积分：{0}
		local msg1Str = getLang("170920", CC_CMDITOA(data.target))

		local needScienceId = 0
		local scienceCondition = data.science_quest
		if scienceCondition ~= nil and scienceCondition ~= "" then
			scienceCondition = string.split(scienceCondition, ";")
			if #scienceCondition == 2  then
				if GlobalData:call("shared"):getProperty("scienceInfo"):call("isScienceMapCanFind", tonumber(scienceCondition[1]), tonumber(scienceCondition[2])) == false then
					-- 170958=需要科技：{0}
					msg1Str = getLang("170958", getLang(CCCommonUtilsForLua:call("getPropById", tostring(scienceCondition[1]), "name")))
					view:setButton1Visible(true)
					-- 103658=跳转
					view:setButton1Title(getLang("103658"))
					local function onSure(  )
						view:call("closeSelf")
						local dict = CCDictionary:create()
   						dict:setObject(CCString:create("SciencePopupView"), "name")
   						dict:setObject(CCString:create(scienceCondition[1]), "scienceId")
					    LuaController:call("openPopViewInLua", dict)
					end
					view:setButton1CallBack(onSure)
					needScienceId = tonumber(scienceCondition[1])
				end
			end
		end

		local msg2Str = getLang("150304", CC_CMDITOA(data.value))
		-- 150304=物品总价：{0}
		local btnLabel = ""
		local callBack = nil

		MyPrint("check show btn label")
		MyPrint("data.id", data.id)
		-- dump(FortressController.getInstance().rewardedList, "FortressController.getInstance().rewardedList")
		if FortressController.getInstance():isHasGetReward(data.id) then
			-- 164236=已领取
			btnLabel = getLang("164236")
		else
			if myPoint >= data.target and needScienceId == 0 then
				-- 可以领取
				-- 164234=领取
				btnLabel = getLang("164234")
				callBack = function (  )
					if data.type == "1" or data.type == "4" then
						FortressController.getInstance():startGetMyReward(data.id)
					elseif data.type == "2" then
						FortressController.getInstance():startGetAllReward(data.id)
					elseif data.type == "3" then
						FortressController.getInstance():startGetExpReward(data.id)
					end
				end
			else
				-- 不可领取
				-- 164235=不可领取
				btnLabel = getLang("164235")
				callBack = function (  )
					local msg = ""
					if needScienceId ~= 0 then
						-- 科技不足
						-- 170959=研究相关科技后即可领取该奖励！
						msg = getLang("170959")
					else
						if data.type == "1" or data.type == "4" then
							-- 170921=积分不足，个人积分达到{0}即可领取该奖励！
							msg = getLang("170921", CC_CMDITOA(data.target))
						elseif data.type == "2" then
							-- 170922=积分不足，联盟总积分达到{0}即可领取该奖励！
							msg = getLang("170922", CC_CMDITOA(data.target))
						elseif data.type == "3" then
							--积分不足，远征总积分达到{0}即可领取该奖励！
							msg = getLang("600060",CC_CMDITOA(data.target))
						end
					end
					
					CCCommonUtilsForLua:call("flyHint", "", "", msg)
				end
			end
		end

		view:setCalllBack(callBack)
		view:setButtonTitle(btnLabel)
		view:setMsgLabel1(msg1Str)
		view:setMsgLabel2(msg2Str)
		PopupViewController:call("addPopupView", view)
	end
end

return FortressProView
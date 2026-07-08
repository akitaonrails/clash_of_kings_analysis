FacebookFriendCell = class("FacebookFriendCell",
	function()
		return cc.Layer:create()
	end
)
FacebookFriendCell.__index = FacebookFriendCell

function FacebookFriendCell:create()
	local node = FacebookFriendCell.new()
	if (node:initView()) then
		return node
	end
end

function FacebookFriendCell:initView( )
	local proxy = cc.CCBProxy:create()
	local ccbUri = "FBFriendCell_v2.ccbi"
	self.m_ccbNode = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.m_ccbNode:registerScriptHandler(onNodeEvent)
  	self:addChild(self.m_ccbNode)

	self:setContentSize(self.m_ccbNode:getContentSize())
	self.m_eventNode:setVisible(false)
	self.m_helpTxt:setString("!")
	self.m_helpNode:setVisible(false)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		MyPrint("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	return true
end

function FacebookFriendCell:setData(info, clickArea)
	MyPrint("info clickArea", info, clickArea, info:getProperty("add"), info:getProperty("help"))
	self.m_info = info
	-- self.help = info:getProperty("help")
	-- self.add = info:getProperty("add")
	self.m_clickArea = clickArea
	self.m_icon:removeAllChildren()
	self.m_nameTxt:setString("")
	self.m_txt1:setString("")
	self.m_txt2:setString("")
	self.m_defIcon:setVisible(false)
	self.m_helpNode:setVisible(info:getProperty("help") == 1)

	local add = self.m_info:getProperty("add")

	if (self.m_info and (not add)) then
		self.m_defIcon:setVisible(true)
		--todo LoadWebImg
		MyPrint("LoadWebImg url", self.m_info:getProperty("url"))
		local img = LoadWebImg:call("create")
		img:call("setLoadURL", self.m_info:getProperty("url"))
		tolua.cast(img, "cc.Sprite"):setScale(1.5)
		self.m_icon:addChild(tolua.cast(img, "cc.Sprite"))
		--self.m_icon:setScale(1.5)

		local name = self.m_info:getProperty("name")
		if (string.len(name) > 9) then
			name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 8)
			name = name .. "..."
		end
		self.m_nameTxt:setString(name)
	elseif (self.m_info and add) then
		local spr = CCLoadSprite:call("createSprite", "icon_facebook_invite.png")
		self.m_icon:addChild(spr)
		self.m_nameTxt:setString("")
		self.m_txt1:setString(getLang("107034"))
		self.m_txt2:setString(getLang("107035"))
	end
end

function FacebookFriendCell:onEnter()
	local function refresh()
		self:refreshHelpData()
	end

	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "FB_refresh_friend_data")
end

function FacebookFriendCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FB_refresh_friend_data")
end

function FacebookFriendCell:onGoBtnClick(pSender, pCCControlEvent)
	
end

function FacebookFriendCell:onTouchBegan(x, y)
	self.m_touchPos = ccp(x, y)
	if (isTouchInside(self.m_clickNode, x, y)) then
		self.m_clickNode:setColor(cc.c3b(128, 128, 128))
		return true
	end
	return false
end

function FacebookFriendCell:onTouchEnded(x, y)
	MyPrint("onTouchEnded self.m_info", self.m_info)
	if (TreasureView:getTipFlag()) then return end
	self.m_clickNode:setColor(cc.c3b(255, 255, 255))
	local _fbUid = CCUserDefault:sharedUserDefault():getStringForKey("facebookUserID", "")
	if (isTouchInside(self.m_clickNode, x, y)) then
		if( _fbUid == "" or (not FBUtiliesInLua:call("fbIsLogin"))) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("107072"))
			return
		end
	end

	local cond1 = isTouchInside(self.m_clickNode, x, y)
	local cond2 = isTouchInside(self.m_clickArea, x, y)
	local cond3 = self.m_info and self.m_info:getProperty("add")
	local cond4 = math.abs(x - self.m_touchPos.x) < 30
	MyPrint("cond1, cond2, cond3, cond4", cond1, cond2, cond3, cond4)
	if (cond1 and cond2 and cond3 and cond4) then
		CCSafeNotificationCenter:call("postNotification", "FB_open_invite_view")
	elseif (cond1 and cond2 and cond4) then
		local help = self.m_info:getProperty("help")
		MyPrint("help", help)
		if (help == 1) then
			local facebookName = CCUserDefault:sharedUserDefault():getStringForKey("FaceBook_Name", "")
			local server = self.m_info:getProperty("server")
			local gUid = self.m_info:getProperty("gUid")
			require "game.command.FBMineHelpCmd"
			local function calback() self:helpSuccess() end	
			local cmd = FBMineHelpCmd.create(server, gUid, facebookName, calback)
			cmd:send()

			self.m_info:setProperty("help", 0)
			self:refreshHelpData()

			local baozangHelpArr = ActivityController:call("getInstance"):getProperty("baozangHelpArr")
			if (baozangHelpArr and baozangHelpArr:count() > 0) then
				local num = baozangHelpArr:count()
				for i = 0, num - 1, 1 do
					local oneInfo = baozangHelpArr:objectAtIndex(i)
					if (oneInfo) then
						local fId = oneInfo:valueForKey("fId"):getCString()
						if (fId == self.m_info:getProperty("id")) then
							oneInfo:setObject(CCString:create("0"), "help")
						end
					end
				end
			end
		else
			local name = self.m_info:getProperty("name")
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("107079", name))
		end
	end
end

function FacebookFriendCell:helpSuccess(param)
	local name = self.m_info:getProperty("name")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("107074", name))
end

function FacebookFriendCell:onTouchMoved(x, y)
	
end

function FacebookFriendCell:refreshHelpData(param)
	local help = self.m_info:getProperty("help")
	self.m_helpNode:setVisible(help == 1)
end
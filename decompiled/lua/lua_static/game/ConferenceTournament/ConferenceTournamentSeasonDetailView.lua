-- 联盟锦标赛赛季详情
local ConferenceTournamentSeasonDetailView = class("ConferenceTournamentSeasonDetailView",
	function()
		return PopupBaseView:create()
	end
)

function ConferenceTournamentSeasonDetailView:create(params)
	local view = ConferenceTournamentSeasonDetailView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentSeasonDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function ConferenceTournamentSeasonDetailView:initView(params)
	self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	-- self:showOpenAni(params)
	self:setView(params)
	

	return true
end

function ConferenceTournamentSeasonDetailView:showOpenAni(params)
	self.keyStr = string.format("ConferenceTournament_enterAni_%s", utils.getSelfUid())
    local hasOpen = cc.UserDefault:getInstance():getIntegerForKey(self.keyStr , 0)
	self.hasOpen = hasOpen
    if self.hasOpen == 0 then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local skin_file = table.concat({rootPath, "sk_ct_tx4_juanzhou.atlas"})  
		local skin_json = table.concat({rootPath, "ct_tx4_juanzhou.json"}) 
		if cc.FileUtils:getInstance():isFileExist(skin_file) and cc.FileUtils:getInstance():isFileExist(skin_json) then     
			local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
			if animationObj then
				animationObj:setAnimation(0, "animation", false)
				self.ui.m_nodeSeasonAni:addChild(animationObj)
				animationObj:registerSpineEventHandler(function(event) 
					if event ~= nil and event.type == "complete" then
						self.ui.m_nodeSeasonAni:setVisible(false)
						self:setView(params)
					end
				 end, spEventType.SP_ANIMATION_COMPLETE)
				animationObj:setPosition(ccp(0, -40))
				animationObj:setScale(0.8)
			end
		end
	else
		self:setView(params)
    end
end

function ConferenceTournamentSeasonDetailView:setView(params)
	self.ui.m_nodeInfo:setVisible(true)
	local str1 = ""
	if not table.isNilOrEmpty(params) then
		local paramsTbl = string.split(self.ctCtrl.seasonParams, ",") 
		local dialogParams = {}
		for k, v in ipairs(paramsTbl) do
			table.insert(dialogParams, params[paramsTbl[k]])
		end
		str1 = getLang("52451282", unpack(dialogParams))
	else
		str1 = getLang("52511234")
	end
	
	local str2 = getLang("52451283")
	self:addSeasonDetail(str1, str2)
end

function ConferenceTournamentSeasonDetailView:addSeasonDetail(str1, str2)
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerSeasonContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerSeasonContent:addChild(scrollView)

	local ruleContent = cc.Label:createWithSystemFont(str2, "Helvetica", 20, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(50, 23, 23))
    scrollView:addChild(ruleContent)
	local height = ruleContent:getContentSize().height + 30

	local text = IFHyperlinkText:call("create", str1, cc.size(viewSize.width, 0), false, false)
	scrollView:addChild(text)
	text:setPositionY(height)

	scrollView:setContentSize(cc.size(viewSize.width, text:getContentSize().height + height))
    scrollView:setContentOffset(cc.p(0, viewSize.height - text:getContentSize().height - height))
end

function ConferenceTournamentSeasonDetailView:onEnter( )
	
end

function ConferenceTournamentSeasonDetailView:onExit( )
	
end

function ConferenceTournamentSeasonDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function ConferenceTournamentSeasonDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:onClickConfirm()
end

function ConferenceTournamentSeasonDetailView:onClickConfirm()
	if self.hasOpen == 0 then
		postNotification("MsgAddCTEnterAni")
		cc.UserDefault:getInstance():setIntegerForKey(self.keyStr , 1)
        cc.UserDefault:getInstance():flush()
	end
	
	self:call("closeSelf")
	
end

return ConferenceTournamentSeasonDetailView
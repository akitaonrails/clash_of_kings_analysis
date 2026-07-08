local FourthAnniversaryShareView = class("FourthAnniversaryShareView", function()
	return PopupBaseView:create()
end)

Drequire("game.activity.FourthAnniversary.FourthAnniversaryCmd")

-- shareType 1: 分享活动; 2: 分享数据; 3: 分享数据图片
function FourthAnniversaryShareView:create(shareType, paramTbl)
	local view = FourthAnniversaryShareView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	Drequire("game.activity.FourthAnniversary.FourthAnniversaryShareView_ui"):create(view, 0)
	if view:initView(shareType, paramTbl) then
		return view
	end
end

function FourthAnniversaryShareView:initView(shareType, paramTbl)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_weixinBtn, "icon_pengyouquan.png")
	self.ui.m_weixinBtn:setPreferredSize(cc.size(64,64))

	--[[
		--如果是谷歌包，且为俄语俄语就只显示vk,fb
	--]]	
	local langCode = CCCommonUtilsForLua:call("getLanguage")
	local source = GlobalData:call("shared"):getProperty("analyticID")
	if (source == "market_global" or source == "AppStore") and langCode == "ru" then
		if CCCommonUtilsForLua:isFunOpenByKey("vk_share") then
			self.ui.m_fbBtn:setVisible(true)
			self.ui.m_shareVKBtn:setVisible(true)
			self.ui.m_weiboBtn:setVisible(false)
			self.ui.m_weixinBtn:setVisible(false)
			self.ui.m_weixinChatBtn:setVisible(false)

			self.ui.m_fbBtn:setPositionX(80)
			self.ui.m_shareVKBtn:setPositionX(-80)
		else
			self.ui.m_fbBtn:setVisible(true)
			self.ui.m_shareVKBtn:setVisible(false)
			self.ui.m_weiboBtn:setVisible(false)
			self.ui.m_weixinBtn:setVisible(false)
			self.ui.m_weixinChatBtn:setVisible(false)
			self.ui.m_fbBtn:setPositionX(0)
		end
		
	elseif GlobalData:call("shared"):getProperty("analyticID") == "cn3" or GlobalData:call("shared"):getProperty("analyticID") == "cn1" or GlobalData:call("isXiaoMiPlatForm") then
		self.ui.m_fbBtn:setVisible(false)
		self.ui.m_shareVKBtn:setVisible(false)
		self.ui.m_weixinChatBtn:setPositionX(-120)
		self.ui.m_weixinBtn:setPositionX(0)
		self.ui.m_weiboBtn:setPositionX(120)
	--默认情况显示除了vk的四个
	else
		self.ui.m_shareVKBtn:setVisible(false)

		-- self.ui.m_weixinChatBtn:setPositionX(-120)
		-- self.ui.m_weixinBtn:setPositionX(0)
		-- self.ui.m_weiboBtn:setPositionX(120)
		-- self.ui.m_fbBtn:setPositionX(0)

	end

	
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
	self.m_shareId = FourthAnniversaryData.m_shareId

	self.m_webView = nil

	self.m_shareType = shareType or 1
	self.m_paramTbl = paramTbl or {}

	if self.m_shareType == 1 then
		self.ui.m_maskLayer:setVisible(false)
		self.ui.m_uiTitle:setVisible(false)

	elseif self.m_shareType == 2 then
		self.ui.m_maskLayer:setVisible(true)
		self.ui.m_uiTitle:setVisible(true)
		local webSize = self.ui.m_webNode:getContentSize()
		local scale = 1
		if CCCommonUtilsForLua:isIosAndroidPad() then
			scale = 2.4
		end
		local webViewPosition = cc.p(0, (1 - scale) * webSize.height)
		local webViewSize = cc.size(webSize.width * scale, webSize.height * scale)
		self.m_webView = CCWebView:call("create", webViewPosition, webViewSize, self.ui.m_webNode)

		GameController:call("getInstance"):call("showWaitInterface")
		local cmd = FourthAnniversarySharereport.create()
		cmd:send()

	elseif self.m_shareType == 3 then
		self.ui.m_maskLayer:setVisible(true)
		self.ui.m_uiTitle:setVisible(true)

		-- 第几天
		local curDate = self.m_paramTbl.date or 1

		-- 数据图片根节点
		local recordNode = cc.Node:create()

		-- 图片底板
		local bgLayer = cc.LayerColor:create(cc.c4b(42, 41, 47, 255), 640, 9999)
		recordNode:addChild(bgLayer)
		local leftLayer = cc.LayerColor:create(cc.c4b(31, 29, 32, 255), 6, 9999)
		recordNode:addChild(leftLayer)

		local offsetY = 0

		-- 记录数据

		local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()

		local recordConfig = nil
		local recordData = nil

		for i = 1, #FourthAnniversaryData.m_recordConfig do
			if tonumber(curDate) == tonumber(FourthAnniversaryData.m_recordConfig[i].date) then
				recordConfig = FourthAnniversaryData.m_recordConfig[i]
				break
			end
		end
		for i = 1, #FourthAnniversaryData.m_recordData do
			if tonumber(curDate) == tonumber(FourthAnniversaryData.m_recordData[i].date) then
				recordData = FourthAnniversaryData.m_recordData[i]
				break
			end
		end

		-- 图片数据界面

		local titleLabel = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(0, 0))
		titleLabel:setColor(cc.c3b(236, 220, 170))
		titleLabel:setPosition(cc.p(320, offsetY + 30))
		recordNode:addChild(titleLabel)

		if recordConfig then
			local title = ""
			if recordData and recordData.title and tonumber(recordData.title) > 0 and tonumber(recordData.title) <= #recordConfig.rank then
				title = getLang(recordConfig.rank[tonumber(recordData.title)])
			else
				title = getLang(recordConfig.rank[1])
			end
			titleLabel:setString(getLang("4249596", title))
		end

		offsetY = offsetY + 60

		local contentLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(450, 0))
		contentLabel:setColor(cc.c3b(184, 172, 132))
		contentLabel:ignoreAnchorPointForPosition(false)
		contentLabel:setAnchorPoint(ccp(0.5, 0))
		contentLabel:setPosition(cc.p(320, offsetY))
		recordNode:addChild(contentLabel)

		if recordConfig then
			local desc = ""
			if recordData and recordData.record then
				if #recordData.record == 1 then
					desc = getLang(recordConfig.description, recordData.record[1])
				elseif #recordData.record == 2 then
					desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2])
				elseif #recordData.record == 3 then
					desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2], recordData.record[3])
				elseif #recordData.record == 4 then
					desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2], recordData.record[3], recordData.record[4])
				elseif #recordData.record >= 5 then
					desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2], recordData.record[3], recordData.record[4], recordData.record[5])
				end
			else
				desc = getLang(recordConfig.description, "0", "0", "0", "0", "0")
			end
			contentLabel:setString(desc)
		end

		offsetY = offsetY + contentLabel:getContentSize().height

		local divideLine = CCLoadSprite:call("createScale9Sprite", "BG_4year_photo_2.png");
		divideLine:setAnchorPoint(ccp(0.5, 1))
		divideLine:setPosition(cc.p(320, offsetY + 30))
		divideLine:setContentSize(cc.size(500, 22))
		recordNode:addChild(divideLine)
		divideLine:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))

		offsetY = offsetY + 30

		local hole1 = CCLoadSprite:call('createSprite', "DEC_4year_tongquan.png")
		hole1:setAnchorPoint(cc.p(0, 0.5))
		hole1:setPosition(cc.p(0, offsetY + 40))
		recordNode:addChild(hole1)

		local hole2 = CCLoadSprite:call('createSprite', "DEC_4year_tongquan.png")
		hole2:setAnchorPoint(cc.p(0, 0.5))
		hole2:setPosition(cc.p(0, offsetY + 100))
		recordNode:addChild(hole2)

		local launchFrame = CCLoadSprite:call("createScale9Sprite", "BG_4year_photo_1.png");
		launchFrame:setInsetBottom(10)
		launchFrame:setInsetLeft(10)
		launchFrame:setInsetRight(10)
		launchFrame:setInsetTop(10)
		launchFrame:setPosition(cc.p(320, offsetY + 140))
		launchFrame:setContentSize(cc.size(500, 280))
		recordNode:addChild(launchFrame)
		launchFrame:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))

		local launchPic = CCLoadSprite:call('createSprite', "BG_4year_pic_1.png")
		launchPic:setPosition(cc.p(320, offsetY + 140))
		recordNode:addChild(launchPic)

		if recordConfig then
			local frame = CCLoadSprite:call("getSF", recordConfig.picture .. ".png")
			if frame then
				launchPic:setSpriteFrame(frame)
			end
		end

		offsetY = offsetY + 280 + 40

		-- 图片顶部装饰

		local topPic = CCLoadSprite:call('createSprite', "BG_4year_head_1.png")
		topPic:setAnchorPoint(cc.p(0.5, 0))
		topPic:setPosition(cc.p(320, offsetY))
		recordNode:addChild(topPic)

		local topLine = CCLoadSprite:call("createScale9Sprite", "DEC_4year_top.png");
		topLine:setAnchorPoint(ccp(0.5, 0.5))
		topLine:setPosition(cc.p(320, offsetY))
		topLine:setContentSize(cc.size(640, 7))
		recordNode:addChild(topLine)
		topLine:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))

		local ribbonPic1 = CCLoadSprite:call('createSprite', "DEC_hengfu1.png")
		ribbonPic1:setAnchorPoint(cc.p(0, 1))
		ribbonPic1:setPosition(cc.p(0, offsetY + 20))
		ribbonPic1:setFlipX(true)
		recordNode:addChild(ribbonPic1)

		local ribbonPic2 = CCLoadSprite:call('createSprite', "DEC_hengfu1.png")
		ribbonPic2:setAnchorPoint(cc.p(1, 1))
		ribbonPic2:setPosition(cc.p(320, offsetY + 20))
		ribbonPic2:setFlipX(false)
		recordNode:addChild(ribbonPic2)

		local ribbonPic3 = CCLoadSprite:call('createSprite', "DEC_hengfu1.png")
		ribbonPic3:setAnchorPoint(cc.p(0, 1))
		ribbonPic3:setPosition(cc.p(320, offsetY + 20))
		ribbonPic3:setFlipX(true)
		recordNode:addChild(ribbonPic3)

		local ribbonPic4 = CCLoadSprite:call('createSprite', "DEC_hengfu1.png")
		ribbonPic4:setAnchorPoint(cc.p(1, 1))
		ribbonPic4:setPosition(cc.p(640, offsetY + 20))
		ribbonPic4:setFlipX(false)
		recordNode:addChild(ribbonPic4)

		offsetY = offsetY + 200

		-- 绘制图片 保存到文件

		local texture = cc.RenderTexture:create(640, offsetY)
		texture:beginWithClear(0, 0, 0, 1.0)
		recordNode:visit()
		texture:endToLua()

		local fileName = "record_" .. getTimeStamp() .. ".png"
		self.m_picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. fileName
		texture:saveToFile(fileName, false)
		-- Dprint("self.m_picPath = " .. self.m_picPath)

		-- 在界面展示图片

		local webPosition = cc.p(self.ui.m_webNode:getPosition())
		local webSize = self.ui.m_webNode:getContentSize()
		local spr = CCSprite:createWithTexture(texture:getSprite():getTexture())
		spr:setFlipY(true)
		spr:setPosition(cc.p(webPosition.x + webSize.width / 2, webPosition.y + webSize.height / 2))
		local sprSize = spr:getContentSize()
		local scaleX = webSize.width / sprSize.width
		local scaleY = webSize.height / sprSize.height
		spr:setScale(math.min(scaleX, scaleY))
		self:addChild(spr)

	else
		return false

	end

	return true
end

function FourthAnniversaryShareView:onEnter()
	-- shareResult: 成功-1 失败-2 取消-3
	-- shareType: facebook-1 微信-2 微博-3 朋友圈-4 VKontakte-5
	local function callback(dict)
		GameController:call("getInstance"):call("removeWaitInterface")
		local tblData = dictToLuaTable(dict)

		-- 数据统计
		local shareType = tostring(tblData.shareType)
		local shareResult = tostring(tblData.shareResult)
		local shareIndex = tostring(self.m_shareType)
		local sharePicIndex = ""
		if self.m_shareType == 3 then
			sharePicIndex = tostring(self.m_paramTbl.date or 1)
		end

		if tblData.shareResult == 1 then
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			if not FourthAnniversaryData.m_shareReceived then
				GameController:call("getInstance"):call("showWaitInterface")
				local cmd = FourthAnniversaryShare.create()
				cmd:send()
			end
		end
		PopupViewController:call("removePopupView", self)
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_SHARE_RESULT")

	local function callback2(dict)
		GameController:call("getInstance"):call("removeWaitInterface")
		local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
		if self.m_webView then
			self.m_webView:call("loadUrl", FourthAnniversaryData.m_shareDataURL)
			self.m_webView:call("setVisible", true)
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "FOURTH_ANNIVERSARY_REPORT_DATA_REFRESH")
end

function FourthAnniversaryShareView:onExit()
	if self.m_webView then
		self.m_webView:call("setVisible", false)
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SHARE_RESULT")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FOURTH_ANNIVERSARY_REPORT_DATA_REFRESH")
end

function FourthAnniversaryShareView:onTouchBegan(x, y)
	if self.m_shareType == 1 then
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false
end

function FourthAnniversaryShareView:onTouchEnded(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) and ccpSquareDistance(ccp(x, y), self.m_touchPoint) < 100 then
		PopupViewController:call("removePopupView", self)
	end
end

function FourthAnniversaryShareView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function FourthAnniversaryShareView:onFbClick()
	if self:checkShareData() then
		local caption = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "caption"))
		local description = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "description"))
		local link = ""
		local pictureUrl = ""

		if self.m_shareType == 1 then
			link = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "link_facebook")
			FBUtiliesInLua:call("fbPublishFeedDialog", "", caption, description, link, pictureUrl, 0)

		elseif self.m_shareType == 2 then
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			link = FourthAnniversaryData.m_shareDataURL
			FBUtiliesInLua:call("fbPublishFeedDialog", "", caption, description, link, pictureUrl, 0)

		elseif self.m_shareType == 3 then
			pictureUrl = self.m_picPath
			local targetPlatform = cc.Application:getInstance():getTargetPlatform()
			if targetPlatform == cc.PLATFORM_OS_IPHONE or targetPlatform == cc.PLATFORM_OS_IPAD then
				FBUtiliesInLua:call("fbPublishFeedDialog", "", caption, description, pictureUrl, "", 0)
			elseif targetPlatform == cc.PLATFORM_OS_ANDROID then
				FBUtiliesInLua:call("fbSharePhotosByUrl", pictureUrl, caption .. description)
			end

		end
	end
end

function FourthAnniversaryShareView:onWeixinChatClick()
	if self:checkShareData() then
		local caption = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "caption"))
		local description = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "description"))
		local link = ""
		local pictureUrl = ""

		if self.m_shareType == 1 then
			link = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "link_weixin")
			SNSUtiliesForLua:call("shareHtmlWeiXin", "weiXin", caption, description, link, 0)

		elseif self.m_shareType == 2 then
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			link = FourthAnniversaryData.m_shareDataURL
			SNSUtiliesForLua:call("shareHtmlWeiXin", "weiXin", caption, description, link, 0)

		elseif self.m_shareType == 3 then
			pictureUrl = self.m_picPath
			SNSUtiliesForLua:call("shareWeiXin", "", caption .. description, pictureUrl, 0);

		end
	end
end

function FourthAnniversaryShareView:onWeixinClick() -- 朋友圈
	if self:checkShareData() then
		local caption = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "caption"))
		local description = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "description"))
		local link = ""
		local pictureUrl = ""

		if self.m_shareType == 1 then
			link = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "link_weixin_friends")
			SNSUtiliesForLua:call("shareHtmlWeiXin", "weiXin", caption, description, link, 1)

		elseif self.m_shareType == 2 then
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			link = FourthAnniversaryData.m_shareDataURL
			SNSUtiliesForLua:call("shareHtmlWeiXin", "weiXin", caption, description, link, 1)

		elseif self.m_shareType == 3 then
			pictureUrl = self.m_picPath
			SNSUtiliesForLua:call("shareWeiXin", "", caption .. description, pictureUrl, 1);

		end
	end
end

function FourthAnniversaryShareView:onWeiboClick()
	if self:checkShareData() then
		local caption = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "caption"))
		local description = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "description"))
		local link = ""
		local pictureUrl = ""

		if self.m_shareType == 1 then
			link = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "link_weibo")
			SNSUtiliesForLua:call("shareWeiBo", "weibo", caption .. description .. link, pictureUrl)

		elseif self.m_shareType == 2 then
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			link = FourthAnniversaryData.m_shareDataURL
			SNSUtiliesForLua:call("shareWeiBo", "weibo", caption .. description .. link, pictureUrl)

		elseif self.m_shareType == 3 then
			pictureUrl = self.m_picPath
			SNSUtiliesForLua:call("shareWeiBo", "weibo", caption .. description .. link, pictureUrl)

		end
	end
end

function FourthAnniversaryShareView:onVKClick( )
	if self:checkShareData() then
		local caption = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "caption"))
		local description = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "description"))
		local link = ""
		local pictureUrl = ""

		if self.m_shareType == 1 then
			link = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "link_vk")
			SNSUtiliesForLua:call("shareVK", caption .. description, pictureUrl, link)

		elseif self.m_shareType == 2 then
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			link = FourthAnniversaryData.m_shareDataURL
			SNSUtiliesForLua:call("shareVK", caption .. description, pictureUrl, link)

		elseif self.m_shareType == 3 then
			pictureUrl = self.m_picPath
			SNSUtiliesForLua:call("shareVK", caption .. description, pictureUrl, link)

		end
	end
end

function FourthAnniversaryShareView:checkShareData()
	if self.m_shareType == 1 then
		local data = CCCommonUtilsForLua:getPropDictByIdGroup("game_share", self.m_shareId)
		if table_is_empty(data)then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("132371"))
			return false
		end

	elseif self.m_shareType == 2 then
		local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
		if not FourthAnniversaryData.m_shareDataURL or FourthAnniversaryData.m_shareDataURL == "" then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("132371"))
			return false
		end

	elseif self.m_shareType == 3 then
		if not self.m_picPath or self.m_picPath == "" then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("132371"))
			return false
		end

	end
	return true
end

return FourthAnniversaryShareView

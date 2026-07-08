local CallOfDragonShareNode = class("CallOfDragonShareNode", Drequire("game.FestivalActivities.FestivalActivitiesShareNode"))

function CallOfDragonShareNode:create(actId)
	local node = CallOfDragonShareNode.new(actId)
	if node:initNode() then return node end
end

function CallOfDragonShareNode:initNode()
	-- 隐藏对话框
	self.ui.m_speakNode:setVisible(false)

	-- 添加标语
	local titlePath = self:getTitlePath()
	local titleSpr = CCLoadSprite:createSprite(titlePath)
	titleSpr:setScale(455 / titleSpr:getContentSize().width)
	titleSpr:setPosition(cc.p(0, -105))
	self.ui.m_bgNode:addChild(titleSpr)

	return true
end

function CallOfDragonShareNode:onClickShare()
	local function callback(tblData)
		if tblData.shareResult == 1 then
			self.shareCtl:reqReward(self.actId)
		end
	end

	-- 分享图片根节点
	local picNode = cc.Node:create()

	-- 图片底板
	local bgLayer = cc.LayerColor:create(cc.c4b(42, 41, 47, 255), 628, 1200)
	picNode:addChild(bgLayer)

	-- 分享底图
	local bgSpr = CCLoadSprite:call("createSprite", "CallOfDragon_Share_Bg.png")
	picNode:addChild(bgSpr)
	bgSpr:setPosition(cc.p(314, 600))

	-- 左上logo
	local logoStr = "logo.png"
	if CCCommonUtilsForLua:call("getLanguage") == "zh_CN" then
		logoStr = "logo_only.png"
	elseif CCCommonUtilsForLua:isVietnam() then
		CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    	logoStr = "logo_vietnam.png"
	end
	local logoSpr = CCLoadSprite:call("createSprite", logoStr)
	logoSpr:setScale(0.3)
	logoSpr:setAnchorPoint(cc.p(0,0.5))
	picNode:addChild(logoSpr)
	logoSpr:setPosition(cc.p(100, 1140))

	-- 右上二维码
	local qrSpr = CCLoadSprite:call("createSprite", "CallOfDragon_Share_QR.png")
	qrSpr:setScale(0.33)
	picNode:addChild(qrSpr)
	qrSpr:setPosition(cc.p(578, 1150))

	-- 分享中部标语
	local titlePath = self:getTitlePath()
	local titleSpr = CCLoadSprite:createSprite(titlePath)
	picNode:addChild(titleSpr)
	titleSpr:setScale(628 / titleSpr:getContentSize().width)
	titleSpr:setPosition(cc.p(320, 470))

	-- 底部标题
	local printLabel = cc.Label:createWithSystemFont(getLang("4249877"), "Helvetica", 24, cc.size(0, 0))--getLang("4249877")
	printLabel:setColor(cc.c3b(64, 63, 63))
	picNode:addChild(printLabel)
	printLabel:setAnchorPoint(cc.p(0, 0.5))
	printLabel:setPosition(cc.p(110, 82))

	-- 底部搜索
	local searchLabel = cc.Label:createWithSystemFont(getLang("4249878"), "Helvetica", 24, cc.size(0, 0))--getLang("4249878")
	searchLabel:setColor(cc.c3b(66, 125, 186))
	picNode:addChild(searchLabel)
	searchLabel:setPosition(cc.p(525, 82))

	-- 绘制图片
	local texture = cc.RenderTexture:create(628, 1200)
	texture:beginWithClear(0, 0, 0, 1.0)
	picNode:visit()
	texture:endToLua()
	local fileName = "share_" .. getTimeStamp() .. ".png"
	self.m_picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. fileName

	local function savePic( )
		texture:saveToFile(fileName,false)
	end

	local function openShareView()
		self.m_shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
		local view = Drequire("game.CommonPopup.CommonShareView"):create(3, self.m_shareId, self.m_picPath, callback, "FestivalActivities_" .. self.actId)
		if view and view:hasAnyShareChannel() then
			PopupViewController:addPopupView(view)	
		else
			callback({shareResult=1})
		end
	end
	local callFunc1 = cc.CallFunc:create(savePic)
	local callFunc2 = cc.CallFunc:create(openShareView)
	local delay = cc.DelayTime:create(0.15)
	local seq = cc.Sequence:create(callFunc1,delay,callFunc2)
	self:runAction(seq)
end

function CallOfDragonShareNode:getTitlePath()
	local titlePath = "CallOfDragon_Share_Title_" .. CCCommonUtilsForLua:call("getLanguage") .. ".png"
	local sf = CCLoadSprite:call("getSF", titlePath)
	if sf == nil then
		titlePath = "CallOfDragon_Share_Title_en.png"
	end
	return titlePath
end

return CallOfDragonShareNode
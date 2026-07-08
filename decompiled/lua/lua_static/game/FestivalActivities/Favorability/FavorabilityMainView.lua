local FavorabilityMainView = class("FavorabilityMainView", PopupBaseView)

function FavorabilityMainView:create(actId)
    local view = FavorabilityMainView.new(actId)
    Drequire("game.FestivalActivities.Favorability.FavorabilityMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FavorabilityMainView:ctor(actId)
    self.actId = actId
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
    self.itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
end

function FavorabilityMainView:initView()
    local extHeight = self:getExtendHeight()
    local winsize = cc.Director:getInstance():getIFWinSize()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        local up = 200
        local down = 40
        self.ui.m_upNode:setPositionY(self.ui.m_upNode:getPositionY() + up)
        self.ui.m_midNode:setPositionY(self.ui.m_midNode:getPositionY() + up)
        self.ui.m_downNode:setPositionY(self.ui.m_downNode:getPositionY()- extHeight - down)
        self.ui.m_pColorLayer:setContentSize(winsize.width,winsize.height/1.8-610)
    --iphoneX适配
    elseif CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_downNode:setPositionY(self.ui.m_downNode:getPositionY()-extHeight)
        self.ui.m_pNode_sprite:setScaleY(1.2)
    else
        self.ui.m_downNode:setPositionY(self.ui.m_downNode:getPositionY()-extHeight)
        self.ui.m_pColorLayer:setContentSize(winsize.width,winsize.height-610)
    end

    CCLoadSprite:call("loadDynamicResourceByName", "science")

    self.ui.m_nextTextLabel:setString(getLang("650162"))
    self.ui.m_shopLabel:setString(getLang("650164"))
    self.ui.m_detailLabel:setString(getLang("650165"))
    self.ui.m_donateLabel:setString(getLang("650166"))
    self.ui.m_giftLabel:setString(getLang("650168"))

    -- self:initHead()
    self:changeDefault()
    if self.itemId == "" then self.ui.m_plusNode:setVisible(false) end

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ctrl:reqData(self.actId)
    self.ctrl:reqGiftData(self.actId)

    return true
end

function FavorabilityMainView:initHead()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.ui.m_headNode:removeAllChildren()
    local picPath = playerInfo:getProperty("pic")
    if picPath == "" then
        picPath = "g044.png"
    else
        picPath = picPath .. ".png"
    end

    local spriteFrame = nil
    local picVer = playerInfo:getProperty("picVer")
    local headNode = cc.Node:create()
    if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        local uid = playerInfo:getProperty("uid")
        local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
        self.m_headImgNode:call("initHeadImgUrl2", headNode, picUrl, 1.0, iconWidth, true)
    end
    local urlIcon = headNode:getChildByTag(10)
    local scale = 1
    if urlIcon then
        spriteFrame = urlIcon:getSpriteFrame()
    end

    if not spriteFrame then
        spriteFrame = CCLoadSprite:call("getSF", picPath)
    else
        local size = spriteFrame:getRect()
        scale = 136 / size.width
    end
    if spriteFrame then
        local clip_node = IFRoundSprite:call("createWithSpriteFrame", spriteFrame, 70*(cc.Director:getInstance():getIFWinSize().width/640.0))
        clip_node:setScale(scale)
        self.ui.m_headNode:addChild(clip_node)
    end
end

function FavorabilityMainView:changeDefault()
    local bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.ui.m_bgNode:removeAllChildren()
	
	if bgPic and bgPic ~= "" then
		frame = CCLoadSprite:call("getSF", bgPic .. ".png")
        if frame then
            local bg = CCLoadSprite:createSprite()
            bg:setSpriteFrame(frame)
            bg:setScale(1.2)
            local clipNode = CCClipNode:call("create", 640, 350)
            clipNode:setAnchorPoint(ccp(0.5, 0.5))
            self.ui.m_bgNode:addChild(clipNode)

            bg:setPosition(ccp(320, 175))
            clipNode:addChild(bg)
        end
    end

    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("favorabilityBuff.png") 
	if frame then
		self.ui.m_detailSprite:setSpriteFrame(frame)
    end
    
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("favorabilityGift.png") 
	if frame then
		self.ui.m_giftSprite:setSpriteFrame(frame)
    end
    
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("favorabilityShop.png") 
	if frame then
		self.ui.m_shopSprite:setSpriteFrame(frame)
	end
end

function FavorabilityMainView:updateUI()
    local data = self.ctrl:getData(self.actId)
	if not data then return end

    local percent = data.exp / data.maxExp
    percent = percent > 1 and 1 or percent
    self.ui.m_progress:setScaleX(percent)
    self.ui.m_curPointLabel:setString(CC_CMDITOA(data.exp) .. "/" .. CC_CMDITOA(data.maxExp))

    local name = self.ctrl:getFavorabilityName(data.level)
    self.ui.m_levelLabel:setString(name)

    self.refreshTime = data.refreshTime
    self.haveUse = data.haveUse
    self:onEnterFrame()

    local config = self.ctrl:getFavorabilityConfigByLevel(data.level)
    config.effectStr = data.allConfigObj and data.allConfigObj[tostring(data.level)].effectStr

    local effect_icons = splitString(config.effect_icon, "|")
    local effect_dialogs = splitString(config.effect_dialog, "|")
    local dialogs = splitString(config.dialog, "|")
    local effectStrs = splitString(config.effectStr, "|")
    
    local effects = {}
    for _, effectStr in ipairs(effectStrs) do
        local effect = splitString(effectStr, ";")
        if #effect == 2 then
            table.insert(effects, atoi(effect[2]))
        end
    end

    local showData = {}
    local count = #effect_icons
    for index = 1, count, 1 do
        local data = {}
        data.icon = effect_icons[index]
        data.effectDialog = effect_dialogs[index]
        data.effectValue = effects[index]
        table.insert(showData, data)
    end
    dump(showData, "showData")
    self.ui:setTableViewDataSource("m_listTableView", showData)
end

function FavorabilityMainView:onEnterFrame()
    if self.haveUse and self.refreshTime and self.refreshTime > 0 then
        local remain = self.refreshTime - getTimeStamp()
        -- Dprint("remain", remain)
        if remain > 0 then
            self.ui.m_timeNode:setVisible(true)
            self.ui.m_timeLabel:setString(getLang("650167", format_time(remain)))
        else
            self.ui.m_timeNode:setVisible(false)
        end
    else
        self.ui.m_timeNode:setVisible(false)
    end
end

function FavorabilityMainView:onEnter()
    UIComponent:call("showPopupView", 0)
    self:setTitleName(getLang("650156"))
    self:updateUI()
    
    local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
    
    self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
end 

function FavorabilityMainView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FavorabilityMainView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

function FavorabilityMainView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if isTouchInside(self.ui.m_buffMoreSprite, x, y) then
        self:onClickBuffMore()
    elseif isTouchInsideVis(self.ui.m_plusSprite, x, y) then
        self:onGetMorePresClick()
    elseif isTouchInside(self.ui.m_giftSprite, x, y) then
        self:onGiftClick()
    elseif isTouchInside(self.ui.m_shopSprite, x, y) then
        self:onShopButtonClick()
    elseif isTouchInside(self.ui.m_detailSprite, x, y) then
        self:onDetailButtonClick()
    elseif isTouchInside(self.ui.m_donateSprite, x, y) then
        self:onDonateButtonClick()
    end
end

function FavorabilityMainView:onClickBuffMore()

end

function FavorabilityMainView:onGetMorePresClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(tostring(self.itemId))
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function FavorabilityMainView:onGiftClick()
    if self.haveUse and self.refreshTime and self.refreshTime > 0 then
        local remain = self.refreshTime - getTimeStamp()
        if remain > 0 then
            YesNoDialog:call("showTimeWithDes", getLang("173295"), getLang("108659"), remain)
            return
        end
    end

    if self.haveUse ~= nil then
        local view = Drequire("game.FestivalActivities.Favorability.FavorabilityGiftView"):create(self.actId)
        PopupViewController:addPopupView(view)
    end
end

function FavorabilityMainView:onShopButtonClick()
    local view = Drequire("game.FestivalActivities.Favorability.FavorabilityStoreView"):create(self.actId)
    PopupViewController:addPopupInView(view)
end

function FavorabilityMainView:onDetailButtonClick()
    local view = Drequire("game.FestivalActivities.Favorability.FavorabilityBuffView"):create(self.actId)
    PopupViewController:addPopupInView(view)
end

function FavorabilityMainView:onDonateButtonClick()
    local view = Drequire("game.FestivalActivities.Favorability.FavorabilityDonateView"):create(self.actId)
    PopupViewController:addPopupInView(view)
end

return FavorabilityMainView
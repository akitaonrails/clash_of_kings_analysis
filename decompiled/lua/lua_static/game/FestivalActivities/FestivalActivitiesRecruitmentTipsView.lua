
local FestivalActivitiesRecruitmentTipsView = class("FestivalActivitiesRecruitmentTipsView",
    function()
        return PopupBaseView:create()
    end
)


function FestivalActivitiesRecruitmentTipsView:create(isreturn)

	CCLoadSprite:call("loadDynamicResourceByName", "king_return_face")
    local view = FestivalActivitiesRecruitmentTipsView.new()
    Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentTipsView_ui"):create(view, 0)
    if view:initView(isreturn) then
        return view
    end
  	return nil
end

function FestivalActivitiesRecruitmentTipsView:initView( isreturn )
	if isreturn then 
		self:onRightBtnClick()
	else
		self:onLeftBtnClick()
	end
	return true
end

function FestivalActivitiesRecruitmentTipsView:onEnter()
	self:setTitleName(getLang("108730"))
end

function FestivalActivitiesRecruitmentTipsView:onExit(  )
end

function FestivalActivitiesRecruitmentTipsView:onLeftBtnClick( )
	self.ui.m_leftBtn:setEnabled(false)
	self.ui.m_rightBtn:setEnabled(true)
	self.ui.m_listNode:removeAllChildren()
	local offsetY = 0
	self.m_listView = cc.ScrollView:create()
	local viewSize = self.ui.m_listNode:getContentSize()
	self.m_listView:setViewSize(viewSize)
    self.m_listView:setPosition(cc.p(0,0))
    self.m_listView:setScale(1.0)
    self.m_listView:ignoreAnchorPointForPosition(true)
    self.m_listView:setDirection(1)
    self.m_listView:setClippingToBounds(true)
    self.m_listView:setBounceable(true)
    self.ui.m_listNode:addChild(self.m_listView)
    local spr = CCLoadSprite:call("createSprite", "KingReturnTips2_en.png")
    local curLanguage = LocalController:call("getLanguageFileName")
    local frame = CCLoadSprite:call("getSF", "KingReturnTips1_" .. curLanguage .. ".png")
    if frame then
        spr:setSpriteFrame(frame)
    end
    spr:setScale(1.3)
    -- spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(ccp(30, offsetY))
    
    self.m_listView:addChild(spr)
    local offsetY = offsetY + 630
    local msgLabel1 = cc.Label:createWithSystemFont(getLang("4250066"), "Helvetica", 24, cc.size(viewSize.width,0)) 
    msgLabel1:setPosition(ccp(200, offsetY))
    msgLabel1:setColor(cc.c3b(255, 255, 255))
    msgLabel1:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_listView:addChild(msgLabel1)
	local offsetY = offsetY + msgLabel1:getContentSize().height + 50
    local msgLabel2 = cc.Label:createWithSystemFont(getLang("4250065"), "Helvetica", 24, cc.size(viewSize.width,0)) 
    msgLabel2:setPositionY(offsetY)
    msgLabel2:setColor(cc.c3b(255, 255, 255))
    msgLabel2:setAnchorPoint(cc.p(0, 0))
    self.m_listView:addChild(msgLabel2)

    local offsetY = offsetY + msgLabel2:getContentSize().height



    if offsetY <= viewSize.height then
        self.m_listView:setTouchEnabled(false)
    end
    self.m_listView:setContentSize(CCSize(viewSize.width,offsetY))
    self.m_listView:setContentOffset(ccp(0, viewSize.height - offsetY))
end

function FestivalActivitiesRecruitmentTipsView:onRightBtnClick( )
	self.ui.m_leftBtn:setEnabled(true)
	self.ui.m_rightBtn:setEnabled(false)
	self.ui.m_listNode:removeAllChildren()
	local offsetY = 0
	self.m_listView = cc.ScrollView:create()
	local viewSize = self.ui.m_listNode:getContentSize()
	self.m_listView:setViewSize(viewSize)
    self.m_listView:setPosition(cc.p(0,0))
    self.m_listView:setScale(1.0)
    self.m_listView:ignoreAnchorPointForPosition(true)
    self.m_listView:setDirection(1)
    self.m_listView:setClippingToBounds(true)
    self.m_listView:setBounceable(true)
    self.ui.m_listNode:addChild(self.m_listView)
    local spr = CCLoadSprite:call("createSprite", "KingReturnTips1_en.png")
    local curLanguage = LocalController:call("getLanguageFileName")
    spr:setScale(1.3)
    local frame = CCLoadSprite:call("getSF", "KingReturnTips2_" .. curLanguage .. ".png")
    if frame then
        spr:setSpriteFrame(frame)
    end
    spr:setPosition(ccp(30, offsetY))
    
    self.m_listView:addChild(spr)
    local offsetY = offsetY + 630
    local msgLabel1 = cc.Label:createWithSystemFont(getLang("4250067"), "Helvetica", 24, cc.size(viewSize.width,0)) 
    msgLabel1:setPosition(ccp(200, offsetY))
    msgLabel1:setColor(cc.c3b(255, 255, 255))
    msgLabel1:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_listView:addChild(msgLabel1)
	local offsetY = offsetY + msgLabel1:getContentSize().height + 50
    local msgLabel2 = cc.Label:createWithSystemFont(getLang("4250065"), "Helvetica", 24, cc.size(viewSize.width,0)) 
    msgLabel2:setPositionY(offsetY)
    msgLabel2:setColor(cc.c3b(255, 255, 255))
    msgLabel2:setAnchorPoint(cc.p(0, 0))
    self.m_listView:addChild(msgLabel2)

    local offsetY = offsetY + msgLabel2:getContentSize().height



    if offsetY <= viewSize.height then
        self.m_listView:setTouchEnabled(false)
    end
    self.m_listView:setContentSize(CCSize(viewSize.width,offsetY))
    self.m_listView:setContentOffset(ccp(0, viewSize.height - offsetY))
end


return FestivalActivitiesRecruitmentTipsView
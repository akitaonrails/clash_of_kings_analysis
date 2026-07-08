local FestivalActivitiesExplainView = class("FestivalActivitiesExplainView",
	function ( )
		return PopupBaseView:create()
	end)

FestivalActivitiesExplainView.__index = FestivalActivitiesExplainView

--暂时只支持两个按钮
local SupportBtnNum = 2

--说明界面 参数：dialog
function FestivalActivitiesExplainView:create(text, params)
    local view = FestivalActivitiesExplainView.new()
    local ccbi = params and params.ccbi or "FestivalActivitiesExplainView.ccbi"
    utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,false,{"onClickBack","onClickBtn1","onClickBtn2"})
	--Drequire("game.FestivalActivities.FestivalActivitiesExplainView_ui"):create(view)
	if view:initView(text, params) then
		return view
	end
end

function FestivalActivitiesExplainView:initView(text, params)
    self:registerTouchFuncs()
    self.ui.m_Title:setString(getLang('108730'))	
    
    if params and params.btns then
        self.params = params
        self.ui.m_nodeDesc:setPosition(0, 20)
        self.ui.m_nodeDesc:setContentSize(500, 280)
        self:initBtns()
    end

	local viewSize = self.ui.m_nodeDesc:getContentSize()
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)

    if not text or text == ""then
        text = "Loading..."
        dump("FestivalActivitiesExplainView check param!!!!!")
    end
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(viewSize.width,0), false, false)
    contentLabel:setAnchorPoint(cc.p(0,0))
    scrollView:addChild(contentLabel)
    contentLabel:setVisible(false)

	local labelSize = contentLabel:getContentSize()
	local contentSize = self.ui.m_nodeDesc:getContentSize()
    scrollView:setContentSize(cc.size(contentSize.width, labelSize.height))
    local viewSize = scrollView:getViewSize()
    if labelSize.height < contentSize.height then
        scrollView:setTouchEnabled(false)
    else
        scrollView:setTouchEnabled(true)
    end
    scrollView:setContentOffset(CCPoint(0, viewSize.height - labelSize.height))
    self.scrollView = scrollView
    self.contentLabel = contentLabel
    if  params and params.title then
        self.ui.m_Title:setString(params.title)   
        if  params.titleColor then
            self.ui.m_Title:setColor(params.titleColor)
        end
    end
    if params and params.textColor then
        contentLabel:setColor(params.textColor)
    end
	return true
end

function FestivalActivitiesExplainView:initBtns()
    for index, btn in ipairs(self.params.btns) do
        if index > SupportBtnNum then break end
        if self.ui["m_btn" .. index] then
            self.ui["m_btn" .. index]:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', btn.image), CCControlStateNormal)
            self.ui["m_btn" .. index]:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', btn.image), CCControlStateHighlighted)
            self.ui["m_btn" .. index]:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "BTN_huianniu.png"), CCControlStateDisabled)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn" .. index], getLang(btn.title))
            self.ui["m_btn" .. index]:setVisible(true)
            self.ui["m_btn" .. index]:setPreferredSize(btn.size)
        end
    end

    if #self.params.btns == 1 then self.ui["m_btn1"]:setPositionX(0) end
end

function FestivalActivitiesExplainView:onEnter()
    self.contentLabel:setVisible(true)
end

function FestivalActivitiesExplainView:onClickBack( )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

function FestivalActivitiesExplainView:onClickBtn1()
    self:call("closeSelf")

    if self.params.btns[1] and self.params.btns[1].cb then
        self.params.btns[1].cb()
    end
end

function FestivalActivitiesExplainView:onClickBtn2()
    self:call("closeSelf")
    
    if self.params.btns[2] and self.params.btns[2].cb then
        self.params.btns[2].cb()
    end
end

function FestivalActivitiesExplainView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_buildBG, x, y) then
        self.touchType = 1
    end
    return true
end

function FestivalActivitiesExplainView:onTouchMoved(x, y)
end

function FestivalActivitiesExplainView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_buildBG, x, y)==false then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        PopupViewController:call("removePopupView", self)
    end
end

return FestivalActivitiesExplainView
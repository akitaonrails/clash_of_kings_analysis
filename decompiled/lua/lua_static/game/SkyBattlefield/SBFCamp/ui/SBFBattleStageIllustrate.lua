local SBFSkyBattleStageIllustrate = class("SBFSkyBattleStageIllustrate",
	function ( )
		return PopupBaseView:create()
	end)

SBFSkyBattleStageIllustrate.__index = SBFSkyBattleStageIllustrate

--暂时只支持两个按钮
local SupportBtnNum = 2

--说明界面 参数：dialog
function SBFSkyBattleStageIllustrate:create(text, params)
    local view = SBFSkyBattleStageIllustrate.new()
    local ccbi = params and params.ccbi or "SBFSkyBattleStageIllustrate.ccbi"
    utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,false,{"onClickBack","onClickBtn1","onClickBtn2"})
	--Drequire("game.FestivalActivities.SBFSkyBattleStageIllustrate_ui"):create(view)
	if view:initView(text, params) then
		return view
	end
end

function SBFSkyBattleStageIllustrate:initView(text, params)
    self:registerTouchFuncs()
    self.ui.m_Title:setString(getLang('108730'))	
    
    if params and params.btns then
        self.params = params
        self.ui.m_nodeDesc:setPosition(2, 33)
        self.ui.m_nodeDesc:setContentSize(470, 280)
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
        dump("SBFSkyBattleStageIllustrate check param!!!!!")
    end
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(viewSize.width,0), false, false)
    contentLabel:setAnchorPoint(cc.p(0,0))
    scrollView:addChild(contentLabel)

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
    end
    if params and params.textColor then
        contentLabel:setColor(params.textColor)
    end
	return true
end

function SBFSkyBattleStageIllustrate:initBtns()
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

function SBFSkyBattleStageIllustrate:onClickBack( )
	self:call("closeSelf")
end

function SBFSkyBattleStageIllustrate:onClickBtn1()
    self:call("closeSelf")

    if self.params.btns[1] and self.params.btns[1].cb then
        self.params.btns[1].cb()
    end
end

function SBFSkyBattleStageIllustrate:onClickBtn2()
    self:call("closeSelf")
    
    if self.params.btns[2] and self.params.btns[2].cb then
        self.params.btns[2].cb()
    end
end

function SBFSkyBattleStageIllustrate:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function SBFSkyBattleStageIllustrate:onTouchMoved(x, y)
end

function SBFSkyBattleStageIllustrate:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        PopupViewController:call("removePopupView", self)
    end
end

return SBFSkyBattleStageIllustrate
-- @Author:fenghaibin 
-- @Date: 2020-11-05
-- @Description: 幸运抽奖 抽奖码展示
local LuckyDrawSkinMykeysView = class("LuckyDrawSkinMykeysView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function LuckyDrawSkinMykeysView:create(data)
    local view = LuckyDrawSkinMykeysView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyDrawSkinMykeysView.ccbi",0,viewSize,true,
    {'onCloseButtonClick'})
    if view:initView(data) then
        return view
    end
end

function LuckyDrawSkinMykeysView:initView(data)
    self.m_data = data
    self:registerTouchFuncs()
    self.ui.m_titleLabel:setString(getLang("9461514"))
    self:refreshView()
	return true
end

function LuckyDrawSkinMykeysView:refreshView()
    local viewSize2 = self.ui.m_contentNode1:getContentSize()
    local labelHeight2 = math.ceil(#self.m_data / 5) * 50
    local scrollView2 = cc.ScrollView:create()
	scrollView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView2:setClippingToBounds(true)
	scrollView2:setBounceable(true)
    scrollView2:setViewSize(viewSize2)
    scrollView2:setContentSize(cc.size(550, labelHeight2))
    scrollView2:setPosition(ccp(0, 0))
    scrollView2:setContentOffset(ccp(0, viewSize2.height - labelHeight2))
    for k,v in ipairs(self.m_data) do
        local pos_x = math.mod(k - 1, 5) * 110
        local pos_y = labelHeight2 - math.ceil(k / 5) * 50
        local label = cc.Label:createWithSystemFont(v, "Helvetica", 18, cc.size(110,50))   
        label:setColor(cc.c3b(255, 255, 255))
        label:setAnchorPoint(ccp(0, 0.5))
        label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        label:setPosition(ccp(pos_x, pos_y))
        scrollView2:addChild(label)
    end
    self.ui.m_contentNode1:removeAllChildren()
    self.ui.m_contentNode1:addChild(scrollView2)
end

function LuckyDrawSkinMykeysView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function LuckyDrawSkinMykeysView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function LuckyDrawSkinMykeysView:onTouchMoved(x, y)
end

function LuckyDrawSkinMykeysView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function LuckyDrawSkinMykeysView:onCloseButtonClick()
    self:closeSelf()
end

return LuckyDrawSkinMykeysView
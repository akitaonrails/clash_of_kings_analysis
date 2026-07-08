local CivilizationTimeLimitedView =
    class(
    "CivilizationTimeLimitedView",
    function()
        return PopupBaseView:create()
    end
)

local CivilizationTimeLimitedCtl =
    require("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController").getInstance()

function CivilizationTimeLimitedView.create()
    local view = CivilizationTimeLimitedView.new()
    Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function CivilizationTimeLimitedView:initView()
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        local _height = 10
        self.ui.m_nodeActive:setContentSize(
            cc.size(self.ui.m_nodeActive:getContentSize().width, self.ui.m_nodeActive:getContentSize().height - _height)
        )
        self.ui.m_nodeActive:setPositionY(self.ui.m_nodeActive:getPositionY() - _height)
    end
    self:onClickBtnActive()
    return true
end

function CivilizationTimeLimitedView:onEnter()
end

function CivilizationTimeLimitedView:onExit()
end

-- 点击限时活动
function CivilizationTimeLimitedView:onClickBtnActive()
    self.ui.m_btnActive:setEnabled(false)

    self.ui.m_nodeActive:setVisible(true)
    self.ui.m_nodeGlobal:setVisible(false)
    self.ui.m_nodeLocal:setVisible(false)

    if self.ui.m_nodeActive:getChildrenCount() == 0 then
        local _scrollSize = self.ui.m_nodeActive:getContentSize()
        local _scrollView = cc.ScrollView:create()
        _scrollView:setViewSize(_scrollSize)
        _scrollView:setDirection(kCCScrollViewDirectionVertical)
        self.ui.m_nodeActive:addChild(_scrollView)

        local _node = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedActiveLayer").create()
        local _nodeHeight = _node:getContentSize().height
        _scrollView:addChild(_node)
        _scrollView:setContentSize(cc.size(_scrollSize.width, _nodeHeight))
        _scrollView:setContentOffset(cc.p(0, _scrollSize.height - _nodeHeight))
        _scrollView:setTouchEnabled(_scrollSize.height < _nodeHeight)
    end
    CivilizationTimeLimitedCtl:reqInfo()
end

-- 打开帮助
function CivilizationTimeLimitedView:onClickBtnHelp()
    Dprint("CivilizationTimeLimitedView:onClickBtnHelp 57182")
    -- 57182  训兵排行榜
    FaqHelper:call("showSingleFAQ", "57182")
end

return CivilizationTimeLimitedView

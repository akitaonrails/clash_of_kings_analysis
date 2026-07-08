--[[ 
    决战暗影岛退出界面
    @author: Awen
 ]]
local NA_ExitView = class("NA_ExitView", function() return PopupBaseView:create() end)

function NA_ExitView.create()
    local view = NA_ExitView.new()
    Drequire("game.NightArena.NA_ExitView_ui"):create(view, 0)
    view:initView()
    return view
end

function NA_ExitView:initView()
    registerTouchHandler(self)
    local dialogId = GlobalDataCtr.checkIsGreenServer() and "52045576" or "52045440"
    local labelText = cc.Label:createWithSystemFont(getLang(dialogId), "Helvetica", 20, cc.size(0.0,0))
    labelText:setPosition(cc.p(0,0))
    labelText:setAnchorPoint(cc.p(0, 0))
    labelText:setColor(cc.c3b(255,255,255))
    labelText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    labelText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    labelText:setDimensions(self.ui.m_nodeDesc:getContentSize().width, 0)
    if labelText:getContentSize().height > self.ui.m_nodeDesc:getContentSize().height then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.ui.m_nodeDesc:getContentSize())
            scrollView:setPosition(cc.p(0,0))
            scrollView:setScale(1.0)
            scrollView:ignoreAnchorPointForPosition(true)
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            self.ui.m_nodeDesc:addChild(scrollView);
            local mainNode = cc.Node:create();
            scrollView:addChild(mainNode);
            mainNode:addChild(labelText)
            mainNode:setPosition(cc.p(0, 0))
            scrollView:setContentSize(labelText:getContentSize())
            scrollView:setContentOffset(CCPoint(0, self.ui.m_nodeDesc:getContentSize().height - labelText:getContentSize().height))
            scrollView:setTouchEnabled(true)
        end
    else
        labelText:setAnchorPoint(cc.p(0.5, 0.5))
        labelText:setPositionX(self.ui.m_nodeDesc:getContentSize().width / 2)
        labelText:setPositionY(self.ui.m_nodeDesc:getContentSize().height / 2)
        self.ui.m_nodeDesc:addChild(labelText)
    end
    
end

function NA_ExitView:onClickBtnQuit()
    local function confirmFunc()        
        require("game.NightArena.NA_Controller").getInstance():reqExitBattle()
        self:closeSelf()
    end
    -- 52376290=退出战场后不可再次进入，奖励根据比赛结果发放。确认要退出嘛？
    YesNoDialog:call("show", getLang("52376290"), cc.CallFunc:create(confirmFunc))
end

-------------------------------------------------------------- 
function NA_ExitView:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        return true
    end
    return false
end

function NA_ExitView:onTouchMoved(x, y)
end

function NA_ExitView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        self:closeSelf()
    end
end

return NA_ExitView
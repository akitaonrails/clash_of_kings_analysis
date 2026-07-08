--@Description: 积分界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-27 14:35:10

local KnightActivityScoreView = class("KnightActivityScoreView",PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

--@params: 具体活动id
function KnightActivityScoreView:create(controller)
    local view = KnightActivityScoreView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KnightActivityScoreView.ccbi",5,nil,true,{"onClickClose","onClickFaqBtn","onClickRuleBtn"})
    if view:initView(controller) then
        return view
    end
end

function KnightActivityScoreView:initView(controller)
    self.mainCtl = controller    
    self.mainCtl:reqPanelBaseData()
    self.ui.m_listNode:removeAllChildren()
    local viewSize = self.ui.m_listNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    if viewSize.height > 670 then
        self.scrollView:setTouchEnabled(false)
    end
    self:addListNode()
    local npcText = self.mainCtl:getNpctext()   
    self.ui.m_npcTxtLbl:setString(npcText)
    local textSize = self.ui.m_npcTxtLbl:getContentSize()
    self.ui.m_talkSprBG:setPreferredSize(cc.size(400,math.min(textSize.height+25,145)))
    local talkParentNode = self.ui.m_npcTxtLbl:getParent()
    --- 尺寸过大的情况下添加滑动控件
    if textSize.height > 120 and talkParentNode then
        talkParentNode:setPositionY(58) --稍微调高一点
        local text_scrollView = cc.ScrollView:create()
        text_scrollView:setViewSize(cc.size(350,120))
        text_scrollView:ignoreAnchorPointForPosition(true)
        text_scrollView:setPosition(cc.p(-160,-60))
        text_scrollView:setDirection(1)
        text_scrollView:setClippingToBounds(true)
        text_scrollView:setBounceable(true)
        text_scrollView:setContentSize(textSize)
        talkParentNode:addChild(text_scrollView)
        self.ui.m_npcTxtLbl:retain()
        self.ui.m_npcTxtLbl:removeFromParent()
        text_scrollView:addChild(self.ui.m_npcTxtLbl)
        self.ui.m_npcTxtLbl:release()
        self.ui.m_npcTxtLbl:setPosition(ccp(0,0))
        text_scrollView:setContentOffset(ccp(0,120-textSize.height))
    end
    ---
    local name = self.mainCtl:getObjName()
    self.ui.m_titleTxt:setString(name)
    if string.isNilOrEmpty(self.mainCtl:getFaqId()) then
        self.ui.m_faqBtn:setVisible(false)
    end
    self.ui.m_ruleBtn:setVisible(false)
    return true
end

--根据不同类型活动添加不同内容节点
function KnightActivityScoreView:addListNode( )
    local viewSize = self.ui.m_listNode:getContentSize()
    local node = self.mainCtl:getScoreViewNode(viewSize)
    if node then
        self.scrollView:addChild(node)
    end
end

function KnightActivityScoreView:refreshView( )
    --积分
    self.ui.m_currentScore:setString(getLang("681928",self.mainCtl:getScoreValue())) 
    -- 进度宝箱
    local _precessData = self.mainCtl:getProgressData()
    if not table.isNilOrEmpty(_precessData) then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 560)
        if _view then
            self.ui.m_progressNode:removeAllChildren()            
            self.ui.m_progressNode:addChild(_view)
        end
    end
end

function KnightActivityScoreView:onClickClose( )
    PopupViewController:call("goBackPopupView")
end

function KnightActivityScoreView:onEnter( )
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.updatePanelData)
end

function KnightActivityScoreView:onExit()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updatePanelData)
end

--FAQ
function KnightActivityScoreView:onClickFaqBtn( )
    local id = self.mainCtl:getFaqId()
    FaqHelper:call("getInstance"):call("showSingleFAQ", id)
end

--点击查看规则
function KnightActivityScoreView:onClickRuleBtn( )
    --TODO
end

return KnightActivityScoreView
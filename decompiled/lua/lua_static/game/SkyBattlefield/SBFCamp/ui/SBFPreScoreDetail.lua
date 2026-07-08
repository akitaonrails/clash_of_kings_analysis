local SBFPersonScoreDetail = class("SBFPersonScoreDetail",
	function ( )
		return PopupBaseView:create()
	end)

SBFPersonScoreDetail.__index = SBFPersonScoreDetail

--积分详情界面 参数：dialog
function SBFPersonScoreDetail:create()
    local view = SBFPersonScoreDetail.new()
    local ccbi = "SBFPersonScoreDetail.ccbi"
    utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,false,{"onClickBack","onTabClick"})
	if view:initView() then
		return view
	end
end

function SBFPersonScoreDetail:initView()
    -- 初始化滚动列表
    local viewSize = self.ui.m_listNode:getContentSize()
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setDirection(1)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(self.m_scrollView)
    -- 请求数据
    local cmd = "skyGameHandler.scoreDetail"
    local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd = "skyFightHandler.scoreDetail"
    end
    utils.requestServer( cmd, 
    {{"test",CCBool:create(true)},{"personal",CCBool:create(true)}}, nil, function ( tbl )
        self.m_data = tbl
       -- self:refreshView()
    end ,nil) 
  
	return true
end
-- 刷新界面
function SBFPersonScoreDetail:refreshView()
    self.m_scrollView:getContainer():removeAllChildren()
	
    local height = #self.m_data.scoreDetail * 40
	local y = height
	for i = 1, #self.m_data.scoreDetail, 1 do
        self:createBattleScore(self.m_data.scoreDetail[i],y)
		y = y - 40
	end
    self.m_scrollView:setContentSize(CCSize(self.viewSize.width,self.viewSize.height - height/2))
    self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height - 40))
end
-- 战场积分
function SBFPersonScoreDetail:createBattleScore(data,sizeHeight)
    local time = score_des[tonumber(data.type)]
	local label = CCLabelIF:call("create1", time)
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(191,191,191))
    label:setPosition(30,sizeHeight)
	label:setAnchorPoint(ccp(0, 1))
	self.m_scrollView:addChild(label)

    local label1 = cc.Label:create()
    label1:setAnchorPoint(cc.p(1, 1))
    label1:setSystemFontSize(18)
    label1:setColor(cc.c3b(191,191,191))
    label1:setString(data.score) --‘永久’
    label1:setPosition(self:getContentSize().width - 10,sizeHeight)
    label1:setDimensions(viewSize.width, 0)
	self.m_scrollView:addChild(label1)
end

function SBFPersonScoreDetail:onClickBack( )
	self:call("closeSelf")
end

function SBFPersonScoreDetail:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_buildBG, x, y) then
        self.touchType = 1
    end
    return true
end

function SBFPersonScoreDetail:onTouchMoved(x, y)
end

function SBFPersonScoreDetail:onTouchEnded(x, y)
   
end

return SBFPersonScoreDetail
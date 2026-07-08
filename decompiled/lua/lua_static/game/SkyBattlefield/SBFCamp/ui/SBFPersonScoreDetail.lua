local SBFPersonScoreDetail = class("SBFPersonScoreDetail",
	function ( )
		return PopupBaseView:create()
	end)

SBFPersonScoreDetail.__index = SBFPersonScoreDetail
local score_des = {"52661208","52661209","52661210","52661211","52661211","52661211","52661211","52661211","52661212","52661213","52661214"}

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
    self:registerTouchFuncs()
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

       
	self.ui.m_Title:setString(getLang("52661202"))
    -- 请求数据
    local cmd = "skyGameHandler.scoreDetail"
    local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd = "skyFightHandler.scoreDetail"
    end
    utils.requestServer(cmd, 
    {{"round",CCInteger:create(tonumber(SBFCampCtrl.getInstance().m_loop))},{"personal",CCBool:create(true)},{"campId",CCInteger:create(tonumber(SBFCampCtrl.getInstance().m_cId))}}, nil, function ( tbl )
        self.m_data = tbl
       -- self:refreshView()
       CCSafeNotificationCenter:postNotification("skyFightHandler.scoreDetail")
    end ,nil) 
  
	return true
end

function SBFPersonScoreDetail:onEnter(  )
    registerScriptObserver(self, self.refreshView, "skyFightHandler.scoreDetail")
end

function SBFPersonScoreDetail:onExit(  )
    unregisterScriptObserver(self, "skyFightHandler.scoreDetail")
end

-- 刷新界面
function SBFPersonScoreDetail:refreshView()
    self.m_scrollView:getContainer():removeAllChildren()
	
    local height = (#self.m_data.scoreDetail - 4) * 40
	local y = height
    local score = 0
	for i = 1, #self.m_data.scoreDetail, 1 do
        local _data = self.m_data.scoreDetail[i]
        if tonumber(_data.type) >=  4 and tonumber(_data.type) <= 8 then
            score = score + tonumber(_data.score)
        else
            score = tonumber(_data.score)
        end
        if tonumber(_data.type) <  4 or tonumber(_data.type) >= 8 then
            self:createBattleScore(self.m_data.scoreDetail[i],y,score)
		    y = y - 40
            score = 0
        end
	end
    local viewSize = self.ui.m_listNode:getContentSize()
    self.m_scrollView:setContentSize(CCSize(viewSize.width,height+40))
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height - 40))
end
-- 战场积分
function SBFPersonScoreDetail:createBattleScore(data,sizeHeight,score)
    local time = getLang(score_des[tonumber(data.type)])
	local label = CCLabelIF:call("create1", "")
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(191,191,191))
    label:setPosition(0,sizeHeight)
	label:setAnchorPoint(ccp(0, 1))
    self.m_scrollView:addChild(label)

    local labelName = cc.Marquee:createEasy(time, {x=0, y=0, width=200, height=25}, 18, 8)
    labelName:setPosition(ccp(30, sizeHeight))
    labelName:setAnchorPoint(ccp(0, 0))
    labelName:setColor(cc.c3b(191, 191, 191))
    labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.m_scrollView:addChild(labelName, 2)

    score = score > 0 and score or data.score
    local label1 = cc.Label:create()
    label1:setAnchorPoint(cc.p(1, 1))
    label1:setSystemFontSize(18)
    label1:setColor(cc.c3b(191,191,191))
    label1:setString(CC_CMDITOA(score)) --‘永久’
    label1:setPosition(350,25)
    label1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
    label1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
	label:addChild(label1)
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
    if (not isTouchInside(self.ui.m_touchNode, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

return SBFPersonScoreDetail
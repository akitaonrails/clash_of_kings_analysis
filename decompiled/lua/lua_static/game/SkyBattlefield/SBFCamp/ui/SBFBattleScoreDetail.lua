local SBFBattleScoreDetail = class("SBFBattleScoreDetail",
	function ( )
		return PopupBaseView:create()
	end)

SBFBattleScoreDetail.__index = SBFBattleScoreDetail
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local score_des = {"52661205","52661206","52661207","积分类型4","积分类型5","积分类型6","积分类型7"}
-- 积分详情界面 
function SBFBattleScoreDetail:create(data)
    local view = SBFBattleScoreDetail.new()
    local ccbi = "SBFBattleScoreDetail.ccbi"
    utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,false,{"onClickBack","onTabClick"})
	if view:initView(data) then
		return view
	end
end

function SBFBattleScoreDetail:initView(data)
    self:registerTouchFuncs()
    self.ui.m_Title:setString(getLang('52661202'))	
    -- 初始化页签
    self.m_select = 1
    local name = {"52661203","52661204"}
	for i = 1, 2, 1 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_tabBtn"..i], getLang(name[i]))  
		self.ui["m_tabBtn"..i]:setEnabled(i ~= self.m_select)
	end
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
    local cmd = "skyGameHandler.scoreDetail"
    
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd = "skyFightHandler.scoreDetail"
    end
    -- 请求数据
	utils.requestServer( cmd, {{"round",CCInteger:create(tonumber(SBFCampCtrl.getInstance().m_loop))},{"personal",CCBool:create(false)},{"campId",CCInteger:create(tonumber(data.campId))}}, nil, function ( tbl )
      self.m_data = tbl
	  self:refreshView()
    end ,nil) 

	return true
end
-- 刷新界面
function SBFBattleScoreDetail:refreshView()
    self.m_scrollView:getContainer():removeAllChildren()
	
    local data = {}
    local height = 0
	local y = height
    -- 战场积分
    if self.m_select == 1 then
        data = self.m_data.scoreDetail
        height = #data * 40   
        y = height - 40
        for i = 1, #data, 1 do
            self:createBattleScore(data[i],y)         
            y = y - 40
        end
    -- 额外积分
    else
        data = self.m_data.fightScoreDetail
        for i = #data, 1, -1 do     
            y = y + self:createAddScore(data[i],y)
        end
        height = y
    end
	
    self.m_scrollView:setContentSize(CCSize(self.ui.m_listNode:getContentSize().width,height))
    self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_listNode:getContentSize().height - height))

    self.ui.m_emptTips:setString("")
    if self.m_select ~= 1 and #data == 0 then
        self.ui.m_emptTips:setString(getLang("52661240"))
    end
end
-- 战场积分
function SBFBattleScoreDetail:createBattleScore(data,sizeHeight)
    
    local des = score_des[tonumber(data.type)]
	local label = CCLabelIF:call("create1", getLang(des)..": "..CC_CMDITOA(data.score))
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(191,191,191))
    label:setPosition(30,sizeHeight)
	label:setAnchorPoint(ccp(0, 1))
	self.m_scrollView:addChild(label)

	local label1 = CCLabelIF:call("create1", CC_CMDITOA(data.score))
    label1:call("setFontSize", 18)
    label1:call("setColor",cc.c3b(191,191,191))
    label1:setPosition(self:getContentSize().width - 10,sizeHeight)
	label1:setAnchorPoint(ccp(1, 1))
	--self.m_scrollView:addChild(label1)
end
-- 额外积分
function SBFBattleScoreDetail:createAddScore(data,sizeHeight)
    local height = 0
  
    local campName = ""
	local toCampName = ""
	if data.campData then
		campName = SBFCampCtrl.getInstance():getCampName(data.campData,data.campData.angleType)
	end
	if data.toCampData then
		toCampName = SBFCampCtrl.getInstance():getCampName(data.toCampData,data.toCampData.angleType)
	end

    local time = os.date("!%H:%M:%S",tonumber(data.createTime)/1000).."  "..getLang(data.dialog,campName,toCampName)

    local label = cc.Label:create()
	label:setString(time)
    label:setAnchorPoint(cc.p(0, 1))
    label:setSystemFontSize(18)
	label:setPosition(30,sizeHeight)
    label:setColor(cc.c3b(191,191,191))
    label:setDimensions(500, 0)
    self.m_scrollView:addChild(label)

    if label then
		height = label:getContentSize().height
	end
	return height + 11
end

function SBFBattleScoreDetail:onClickBack( )
	self:call("closeSelf")
end

function SBFBattleScoreDetail:onTabClick(pSender, event)
    local tag = pSender:getTag()
	if tag == self.m_select then
		return
	end
	self.m_select = tag
	for i = 1, 2, 1 do
		self.ui["m_tabBtn"..i]:setEnabled(i ~= tag)
    end
    self:refreshView()
end

function SBFBattleScoreDetail:onTouchBegan(x, y)
   
    return true
end

function SBFBattleScoreDetail:onTouchMoved(x, y)
end

function SBFBattleScoreDetail:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_touchNode, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end


return SBFBattleScoreDetail
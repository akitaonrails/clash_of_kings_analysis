local SBFCampCurRecord = class("SBFCampCurRecord",
	function ( )
		return PopupBaseView:create()
	end)

SBFCampCurRecord.__index = SBFCampCurRecord
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local score_des = {"52661205","52661206","52661207","积分类型4","积分类型5","积分类型6","积分类型7"}
-- 积分详情界面 
function SBFCampCurRecord:create(data)
    local view = SBFCampCurRecord.new()
    local ccbi = "SBFCampCurRecord.ccbi"
    utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,false,{"onClickBack","onTabClick"})
	if view:initView(data) then
		return view
	end
end

function SBFCampCurRecord:initView(data)
    self:registerTouchFuncs()
    self.ui.m_Title:setString(getLang('52661391'))	
    -- 初始化页签
    self.m_select = 1
    local name = {"52661392","52661393"}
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
  
    -- 请求数据
	self:req(1)
	return true
end
function SBFCampCurRecord:req(type)
    utils.requestServer( "skyGameHandler.campCurrencyLog", {{"isAdd",CCInteger:create(type)}}, nil, function ( tbl )
        self.m_data = tbl
        self:refreshView()
    end ,nil) 
end

-- 刷新界面
function SBFCampCurRecord:refreshView()
    self.m_scrollView:getContainer():removeAllChildren()

    local data = {}
    for key, v in pairs(self.m_data.logArr) do       
        table.insert(data,v)      
    end

    local height = 0
	local y = height
    local dialog = {"52661358","52661359","52661360","52661361","52661362","52661363","52661364","52661365"}
    --data = self.m_data.fightScoreDetail
    for i = #data, 1, -1 do     
        y = y + self:createAddScore(data[i],y,dialog[tonumber(data[i].type)])
    end
    height = y
    
	
    self.m_scrollView:setContentSize(CCSize(self.ui.m_listNode:getContentSize().width,height))
    self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_listNode:getContentSize().height - height))

    self.ui.m_emptTips:setString("")
    if self.m_select == 1 and #data == 0 then
        self.ui.m_emptTips:setString(getLang("52661394"))
    elseif self.m_select ~= 1 and #data == 0 then
        self.ui.m_emptTips:setString(getLang("52661395"))
    end
end

-- 额外积分
function SBFCampCurRecord:createAddScore(data,sizeHeight,dialog)
    local height = 0
    local param2 = data.param2
    local param3 = data.param3
    if data.type == "1" then
        param2 =  getLang(SBFCampCtrl.getInstance():getSkyFightTask(data.param2).title)
    elseif data.type == "7" then
        param2 =  getLang(SBFCampCtrl.getInstance():getScienceById(data.param2).name)
    elseif data.type == "8" then 
        local toolInfo = ToolController:call("getToolInfoForLua", atoi(data.param3))
        if toolInfo then
            param3 = toolInfo:call("getName")
        end
    end
    local time = os.date("!%Y-%m-%d %H:%M:%S",tonumber(data.createTime)/1000).."  "..getLang(dialog,data.num,data.param1,param2,param3,data.param4)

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

function SBFCampCurRecord:onClickBack( )
	self:call("closeSelf")
end

function SBFCampCurRecord:onTabClick(pSender, event)
    local tag = pSender:getTag()
	if tag == self.m_select then
		return
	end
	self.m_select = tag
	for i = 1, 2, 1 do
		self.ui["m_tabBtn"..i]:setEnabled(i ~= tag)
    end
    local type = (tag == 2 and 0 or 1)
    self:req(type)
end

function SBFCampCurRecord:onTouchBegan(x, y)
   
    return true
end

function SBFCampCurRecord:onTouchMoved(x, y)
end

function SBFCampCurRecord:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_touchNode, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end


return SBFCampCurRecord
-- 文明商团特殊任务
local CivilizedBusinessGroupSpecialTaskView = class("CivilizedBusinessGroupSpecialTaskView",
	function()
		return PopupBaseView:create()
	end
)

function CivilizedBusinessGroupSpecialTaskView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizedBusinessGroup_face")
	local view = CivilizedBusinessGroupSpecialTaskView.new()
	Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupSpecialTaskView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function CivilizedBusinessGroupSpecialTaskView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.cbgCtrl = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance()

	self.m_params = params
	local limitTime = tonumber(self.m_params.time) or 0
	self.ui.m_timeLabel:setString(getLang("624229", CC_SECTOA(limitTime*60)))
	self:addRuleContent(self.m_params.desText or "")
	self.rewardId = self.m_params.reward
	self:getRewardData()

	return true
end

function CivilizedBusinessGroupSpecialTaskView:onEnter( )
	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
	
end

function CivilizedBusinessGroupSpecialTaskView:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function CivilizedBusinessGroupSpecialTaskView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function CivilizedBusinessGroupSpecialTaskView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function CivilizedBusinessGroupSpecialTaskView:onClickGiveUp()
	local function confirm()
		self.cbgCtrl:requestGetNextLink()
		self:onClickClose()
	end
	YesNoDialog:show(_lang("624233"), confirm)
end

function CivilizedBusinessGroupSpecialTaskView:onClickGetTask()
	self.cbgCtrl:requestGetSpecialTask()
	self:onClickClose()
end

function CivilizedBusinessGroupSpecialTaskView:onClickClose()
	self:call("closeSelf")
end

-- 添加规则文本
function CivilizedBusinessGroupSpecialTaskView:addRuleContent(ruleStr)
	self.ui.m_dialogNode:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_dialogNode:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_dialogNode:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang(ruleStr), "Helvetica", 20, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function CivilizedBusinessGroupSpecialTaskView:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:getRewardData()
	end
end

function CivilizedBusinessGroupSpecialTaskView:getRewardData()
	-- self.rewardId = "249319"
	local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    self.m_rewardData = arrayToLuaTable(rwd)
    local count = #self.m_rewardData
	if count == 0 then
		GlobalData:call("checkAndRequestRewardData", self.rewardId)
	else
		self:addRewardTable()
	end
end

function CivilizedBusinessGroupSpecialTaskView:addRewardTable()
	self.ui.m_nodeReward:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeReward:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
	self.ui.m_nodeReward:addChild(scrollView)
	
	local line_num = 4
	local cell_height = 75
	local rewardLayer = cc.Layer:create()
	local cellNum = #self.m_rewardData
	local heightNum = math.ceil(cellNum / line_num)
	rewardLayer:setContentSize(cc.size(cell_height * line_num, cell_height * heightNum))

	local function creatRewardIcon(data)
		local itemId = data.value.id
		local num = data.value.num
		local type = data.type
		local node = cc.Node:create()
		local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
		node:addChild(spr_bg)
		local goodsNode = cc.Node:create()
		node:addChild(goodsNode)
		local itemData = {}
		if tonumber(type) == RewardTypeConfig.R_EQUIP then
			itemData.type = 1 --装备
		elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
			itemData.type = 2 --龙技能
		else
			itemData.type = 0 --道具
		end
		itemData.itemId = itemId
		itemData.desScale = 1
		itemData.num = num
		LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
			
		local label_spr = CCLoadSprite:createSprite("frame_03.png")
		label_spr:setFlipX(true)   
		label_spr:setAnchorPoint(ccp(1,0))
		label_spr:setPosition(ccp(45,-45))
		CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
		node:addChild(label_spr)
	
		local label1 = CCLabelIF:call("create","")
		label1:call("setString",tostring(num))
		label1:call("setFontSize",20)
		label1:setAnchorPoint(ccp(1,0))
		label1:setPosition(ccp(43,-45))
		node:addChild(label1)

		return node
	end

	local dis_x = 60
    local dis_y = rewardLayer:getContentSize().height + cell_height/2
	for i=1, cellNum  do
		v = self.m_rewardData[i]
        if i % line_num == 1 then
            dis_x = 60
            dis_y = dis_y - cell_height 
        end
        local node = creatRewardIcon(v)        
        rewardLayer:addChild(node)
        node:setAnchorPoint(ccp(0, 0))
        node:setScale(0.7)
        node:setPositionX(dis_x)
        node:setPositionY(dis_y)
        dis_x = dis_x + cell_height   
	end
	
    scrollView:addChild(rewardLayer)
    scrollView:setContentSize(rewardLayer:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - rewardLayer:getContentSize().height))
end

return CivilizedBusinessGroupSpecialTaskView
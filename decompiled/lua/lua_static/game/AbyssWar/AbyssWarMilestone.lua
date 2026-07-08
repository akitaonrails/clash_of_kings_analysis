

local AbyssWarMilestone = class("AbyssWarMilestone", function( )
	return  cc.Node:create()
end)

 local  MilestoneCell = class("MilestoneCell", cc.Layer) --运输线

function AbyssWarMilestone:create(listWidth, interval, maxwidth)
    local view = AbyssWarMilestone.new()
	if view:initView(listWidth, interval, maxwidth) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarMilestone:ctor()
  
 
end


--miniMap
function AbyssWarMilestone:initView(listWidth, interval, maxwidth)
    
	
	self.interval = interval or 100
	maxwidth = maxwidth or 640
	-- 设置滑动条长度
	self.m_listWidth = listWidth or 620
	if self.m_listWidth < 150 then
		self.m_listWidth = 150
	elseif self.m_listWidth > maxwidth then
		self.m_listWidth = maxwidth
	end

	self.milestoneList = {}
	self.milestoneConfig = AbyssWarController:getInstance():getAbyssWarModle():getAbyssWarMilestoneConfig()
	
	self:initScrollView(listWidth, interval, maxwidth)
	self:requestMilestoneReward()
	self:updateView()
	--self:initTableVeiw()
	
	local pic = CCLoadSprite:call("createSprite","icon_Abysswar.png")
	pic:setScale(0.9)
	self.m_pSpriteIcon:addChild(pic)
    return true
end


function AbyssWarMilestone:requestMilestoneReward()
    local rewardArr = {}
	self.maxScore = 0
    if self.milestoneConfig and #self.milestoneConfig > 0 then
        for k, v in ipairs(self.milestoneConfig) do
            -- local reward = v.reward
            -- local rwd = GlobalData:call("getCachedRewardData", reward)
            -- local rwdData = arrayToLuaTable(rwd)
            -- if #rwdData == 0 then
            --     table.insert(rewardArr,reward)
            -- end
			self.maxScore = math.max(self.maxScore,tonumber(v.point))
        end
    end
    -- if #rewardArr > 0 then
    --     registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)
    --     GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
	-- else 
	-- 	self:updateView()
    -- end
end 

function AbyssWarMilestone:showRewards()
	self:updateView()
end 



function AbyssWarMilestone:initScrollView(listWidth, interval, maxwidth)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "AbyssWarMilestone"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)

	self.m_progressBarLeft:setContentSize(cc.size(self.m_listWidth / 2, self.m_progressBarLeft:getContentSize().height))
    self.m_progressBarRight:setContentSize(cc.size(self.m_listWidth / 2, self.m_progressBarRight:getContentSize().height))
    self.m_listNode:setContentSize(cc.size(self.m_listWidth - 50, self.m_listNode:getContentSize().height))
    
	local scrollView = cc.ScrollView:create()
    local viewSize = self.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end
    scrollView:setDelegate()
    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)

    self.m_mountNode:removeFromParent()
    self.scrollView:addChild(self.m_mountNode)
    self.m_mountNode:setPositionX(5)
   
	self.m_pNodeTag:setPositionX(-self.m_listWidth / 2)
end 

function AbyssWarMilestone:scrollViewDidScroll( view )
    local dx = self.scrollView:getContentOffset().x
    if (dx > 0) then
        self.scrollView:setContentOffset(cc.p(0, 0))
    end
end

function AbyssWarMilestone:getContentOffset()
	return self.scrollView:getContentOffset()
end

function AbyssWarMilestone:setContentOffset(offset)
	self.scrollView:setContentOffset(offset)
end



local const_proLen = 100
function AbyssWarMilestone:refreshPro(  )
	self.m_mountNode:removeAllChildren()
	self.proNodeTbl = {}

	local  callback = function ( rewardId )
		
	end

	local mark = 0
	local totalW = 0
	local local_proLen = self.interval or const_proLen
	local markLen = 0
	local tailLen = nil
	for i=1,#self.milestoneList do
		local tdata = self.milestoneList[i]
		-- dump(tdata,"tdata+++")
		local proLen = tdata.interval or local_proLen
	
		local node =  MilestoneCell:create(tdata,proLen,callback)
		
		node:setPositionX(totalW)
		table.insert(self.proNodeTbl, #self.proNodeTbl+1, node)
		if i == #self.milestoneList - 2 and #self.milestoneList > 2 then
			tailLen = totalW
		end
		
		self.m_mountNode:addChild(node)
		if mark == 0 and node:shouldBeShow() then
			if i >= #self.milestoneList - 2 and #self.milestoneList > 2 then
				mark = #self.milestoneList - 2
				markLen = tailLen
			else
				mark = i
				markLen = totalW
			end
			
		end

		totalW = totalW + proLen
	end

	if mark == 0 then
		mark = 1
	end

	-- local totalW = #self.milestoneList * proLen
	totalW = totalW + self.m_mountNode:getPositionX() + 100

	self.scrollView:setContentSize(cc.size(totalW, self.m_listNode:getContentSize().height))
	-- self.scrollView:setContentOffset(cc.p(-proLen * (mark - 1), 0))
	self.scrollView:setContentOffset(cc.p(-markLen, 0))


end
---滚动到第一个可领奖的节点
function AbyssWarMilestone:scrollToFirstCanRewardNode()
	local firstIndex = 0 --记录第一个可领奖宝箱的位置

	for i=1,#self.milestoneList do

		if self.milestoneList[i].state == "2" then
			--可领奖
            firstIndex = i
            break
		end
	end
	local local_proLen = self.interval or const_proLen
	local offset = math.max(-local_proLen * (firstIndex - 1),self.scrollView:getViewSize().width - self.scrollView:getContentSize().width)
    self.scrollView:setContentOffset(cc.p(offset, 0))
end

function AbyssWarMilestone:onButtonTips( ... )
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("52793160"))
end


function AbyssWarMilestone:updateView()
     
	self.milestoneList = {}
	local nowScore = AbyssWarController:getInstance().milestoneScore
	local tagReward = ""
	for index =1, #self.milestoneConfig do --这里要添加宝箱是否被领取的状态
		
		local v =  self.milestoneConfig[index]
        
		local data = {}
		data.point = tonumber(v.point) 
		data.reward = v.reward
		data.state = "0"
		data.currPoint = AbyssWarController:getInstance().milestoneScore
		data.currRewardPoint = AbyssWarController:getInstance().milestone_reward
		if  index == 1 then 
			data.min = 0 
			data.max =  tonumber(v.point) 
		else 
			data.min = tonumber(self.milestoneList[index - 1].point) 
			data.max = tonumber(v.point) 
		end 

		if  nowScore < data.max and   nowScore >=  data.min then
			tagReward = v.reward
		end
		self.milestoneList[#self.milestoneList + 1]	= data
    end
	

	-- local rwd = GlobalData:call("getCachedRewardData",tagReward)
    -- local rwdData = arrayToLuaTable(rwd)
	--  if #rwdData > 0 then
	    
	-- 	local rwdInfo = rwdData[1]
	-- 	LibaoCommonFunc.createRewardItemInfo(rwdInfo, self.m_pSpriteIcon, 98, nil, nil, nil, true)
	-- 	self.m_pSpriteIcon:getChildByTag(GOODS_BG_TAG):setVisible(false)
        
    -- end

	self.m_pLabelPerText:setString(nowScore.." / "..self.maxScore)
	--self.m_pLabelPerText:setString("9999/9999")
	self:refreshPro()
	
end





function MilestoneCell:create(tdata,proLen,callback)
    local view = MilestoneCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarMilestoneCell.ccbi",0,nil,true,nil)

    if  view:initView(tdata,proLen,callback) then  return view end 
end 

function MilestoneCell:initView(tdata,proLen,callback) 

   

	self.data = tdata
	proLen = proLen or 100
    
	self.callback = callback
    self:refreshView()
    
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:addChild(self.touchLayer)

    return true
end 

function MilestoneCell:onEnter()
end 

function MilestoneCell:onExit()
end 

function MilestoneCell:onTouchBegan( x, y )
	if self:isVisible(true) == false then return false end

	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.ui.m_touchNode, x, y) then
		return true
	end

	return false
end

function MilestoneCell:onTouchEnded( x, y )
	dump("touch end+++")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

	if isTouchInside(self.ui.m_touchNode, x, y) == false then
		return
	end

	-- dump(data, "data+++")
	if self.state == 2 then
		return
	end
	
	if self.state == 0 then
		return
	end

	if self.state == 1 then

		if self.callback then
			--self.callback(self.data.reward)
			AbyssWarController:getInstance():requestReward()
		end
		return
	end
end

function MilestoneCell:addParticle( )
	-- 显示可领取特效
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.ui.m_boxParNode:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.ui.m_boxParNode2:addChild(particle2)
	self.ui.m_boxParNode:setZOrder(0)
end
function MilestoneCell:refreshView()
 	self.ui.m_topLabel:setString(self.data.point)
    self.ui.m_spriteBg1:setVisible(false)

	self.ui.m_boxParNode2:removeAllChildren()
	self.ui.m_boxParNode:removeAllChildren()

	self.state =  0 -- 0 不可领奖 -- 1 可领奖 -- 2 已领奖
	local isEnought = false 
	if  self.data.currPoint == 0  then 
		self.ui.m_bar:setScaleX(0)
	else 
        if self.data.currPoint <= self.data.min then
		self.ui.m_bar:setScaleX(0)
		elseif self.data.currPoint>= self.data.max then
			self.ui.m_bar:setScaleX(1)
			isEnought = true
		else 
			local curr =   self.data.currPoint - self.data.min
			self.ui.m_bar:setScaleX(curr / (self.data.max - self.data.min))
		end
	end 
	
	if isEnought then
		if self.data.currRewardPoint >= self.data.point then
			self.state = 2
		else 
			self.state = 1
			self:addParticle()
		end
	end
	 
	--奖励展示及领取状态
	local rwd = GlobalData:call("getCachedRewardData", self.data.reward)
    local rwdData = arrayToLuaTable(rwd)
	 if #rwdData > 0 then
	    
		local rwdInfo = rwdData[1]

		
		LibaoCommonFunc.createRewardItemInfo(rwdInfo, self.ui.m_pNodeItem, 64, nil, nil, nil, true,nil,{touchShowTime = 0.15})
		self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

	    local corlor = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(rwdInfo.value.id), "color")
 		Dprint("rwdData",rwdData)
		local bgName = AbyssWarController:getInstance():getAbyssWarMilestoneBg(corlor)
		local sf =  CCLoadSprite:call("getSF", bgName)
		if sf then
			self.ui.m_spriteBg:setSpriteFrame(sf)
		end

		local sf1 =  CCLoadSprite:call("getSF", bgName)
		if sf1 then
			self.ui.m_spriteBg1:setSpriteFrame(sf)
		end
	    
		self.ui.m_pLabelTTF4:setString(rwdInfo.value.num)
    end
     self.ui.m_spriteBg1:setVisible(self.state == 2)
	 self.ui.m_pSpriteYes:setVisible(self.state == 2)
	 
end 
function MilestoneCell:updateCell(data)
     
end 

function MilestoneCell:shouldBeShow(  )
	return false
end

return AbyssWarMilestone
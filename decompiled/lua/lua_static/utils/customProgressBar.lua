-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:适配iphone x 底部类
]]
local customProgressBar = class("customProgressBar",cc.Node)
utils.customProgressBar = customProgressBar

local NodeProIndex = utils.toNumberEnum({
    {"Node",1},
    {"ProNum"}, --
    {"ScaleX"},
    {"PosX"},
})

function customProgressBar.create(diCCBUrl,proArr,uiArr,createFuncArr,refreshFuncArr)

    local ret = customProgressBar.new()
    ret:initWithParam(diCCBUrl,proArr,uiArr,createFuncArr,refreshFuncArr)
    return ret
end


function customProgressBar:initWithParam( diCCBUrl,proArr,uiArr,createFuncArr,refreshFuncArr )
	assert(not table.isNilOrEmpty(createFuncArr),"createFuncArr must not empty")
	if refreshFuncArr then
		assert(#createFuncArr == #refreshFuncArr ,"createFuncArr and refreshFuncArr must be equal")
		self.m_refreshFuncCalled = {}
	end

	self.m_proArr = proArr
	self.m_uiArr = uiArr
	self.m_createFuncArr = createFuncArr
	self.m_refreshFuncArr = refreshFuncArr

	self.m_proActTag = 1

	local  proxy = cc.CCBProxy:create()
	diCCBUrl = diCCBUrl or "ccbi/CustomProgressBar.ccbi"
  	local ccbNode = CCBReaderLoad(diCCBUrl,proxy, self)
	if ccbNode == nil then
		dump("customProgressBar loadccb error")
		return false
	end

	self.m_di_barNode = ccbNode
	self:addChild(ccbNode)

	local nodeNum = #createFuncArr
	self.m_nodeNum = nodeNum
	local totalLen = nodeNum + 0.5

	local viewSize = self.m_listNode:getContentSize()
	local barHeight = self.m_barRoot:getContentSize().height

	local interval,pro_res = unpack(uiArr)
	pro_res = pro_res or "PRO_huangse.png"
	local totalWidth = totalLen * interval
	self.m_totalWidth = totalWidth
	self.m_nodeWidth = nodeNum * interval

	local tn = cc.ScrollView:create()
    tn:setViewSize(viewSize)
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(false)
    tn:setContentSize(cc.size(totalWidth,viewSize.height))
    self.m_scrollView = tn
    -- tn:setPosition(cc.p(-viewSize.width/2,-viewSize.height/2))
    self.m_listNode:addChild(tn,-1)

    local bar = self:makeBarSprite(pro_res,cc.size(nodeNum*interval,barHeight))
    local bar_x,bar_y = self.m_barRoot:getPosition()
    cclog("bar_x and bar_y is %s,%s",bar_x,bar_y)
    bar:setPosition(cc.p(bar_x,bar_y))
    self.m_bar = bar
    tn:addChild(bar)

    local bar_par = self:makeProParticle()
    bar_par:setPositionY(self.m_barRoot:getContentSize().height/2 + self.m_barRoot:getPositionY())
    -- self.m_barRoot:addChild(bar_par)
    tn:addChild(bar_par)
    self.m_bar_par = bar_par


    local nodeProArr = {}
    self.m_nodeProArr = nodeProArr
    for i,createFunc in ipairs(createFuncArr) do
    	local r = createFunc(i) or {cc.Node:create(),i*10}
    	local px = i * interval
    	r[NodeProIndex.ScaleX] = i == nodeNum and (self.m_totalWidth / px) or (i / nodeNum)
    	r[NodeProIndex.PosX] = i == nodeNum and self.m_totalWidth or px

    	local tNode,nodePro = unpack(r)
    	tNode:setPosition(cc.p(px, bar_y))
    	tn:addChild(tNode)
    	table.insert(nodeProArr,r)

    	if i == nodeNum then
    		self.m_maxProgress = nodePro
    	end
    end

    self.m_initFlag = true
    self:setProgress(proArr[1])
end

function customProgressBar:focusPercent(  )
	local curPro = self.m_curPro
	local bar_par_x = self.m_bar_par:getPositionX()
	local delta_x = self.m_listNode:getContentSize().width - bar_par_x
	if delta_x < 0 then
		local innerContainer = self.m_scrollView:getChildren()[1]
		local inner_off_x = self.m_scrollView:getViewSize().width - self.m_scrollView:getContentSize().width
		local max_x = math.max(delta_x,inner_off_x)
		innerContainer:setPositionX(max_x)
	end
end

function customProgressBar:makeBarSprite( pro_res,ts )
	assert(pro_res)
	local sprite = CCLoadSprite:call("createScale9Sprite", pro_res)

	sprite:setAnchorPoint(cc.p(0,0))
	sprite:setContentSize(ts)
    sprite:setScaleX(0)

    return sprite
end

function customProgressBar:setDiPosition( pos )
	self.m_di_barNode:setPosition(pos)
end

function customProgressBar:tryCleanPrevProAct(  )
	local prev_act = self:getActionByTag(self.m_proActTag)
	if prev_act then
		self:stopActionByTag(self.m_proActTag)
	end
end

function customProgressBar:setProgressWithTime( pro,dt )
	local oldPro = self.m_curPro or 0
	if oldPro == pro then
		return
	end

	self:tryCleanPrevProAct()
	local porAct = cc.ActionFloat:create(dt,oldPro,pro,function ( v )
		self:setProgress(v)
	end)
	porAct:setTag(self.m_proActTag)
	self:runAction(porAct)
end

function customProgressBar:setProgress( pro,dt )
	pro = math.min( pro or 0, self.m_maxProgress )

	if dt then
		self:setProgressWithTime(pro,dt)
		return
	end
	if self.m_curPro == pro then
		return
	end

	self.m_curPro = pro
	local low,high = 0,1
	for i,v in ipairs(self.m_nodeProArr) do
		local tp = v[NodeProIndex.ProNum]
		if pro <= tp then
			high = i
			break
		end
	end

	low = high - 1

	local is_last_but_not_to_goal = high == self.m_nodeNum and pro < self.m_maxProgress

	local low_s = low == 0 and 0 or self.m_nodeProArr[low][NodeProIndex.ScaleX]
	local high_s = is_last_but_not_to_goal and 1 or self.m_nodeProArr[high][NodeProIndex.ScaleX]

	local low_v = low == 0 and 0 or self.m_nodeProArr[low][NodeProIndex.ProNum]
	local high_v = self.m_nodeProArr[high][NodeProIndex.ProNum]

	local low_posx = low == 0 and 0 or self.m_nodeProArr[low][NodeProIndex.PosX]
	local high_posx = is_last_but_not_to_goal and self.m_nodeWidth - 2 or self.m_nodeProArr[high][NodeProIndex.PosX]

	local t_len = high_v - low_v
	local delta = pro - low_v

	-- 计算缩放
	local ds = (delta / t_len) * (high_s - low_s)
	local fs = low_s + ds --final scale

	-- 计算位置
	-- local len_x = high_posx - low_posx
	local dx = (delta / t_len) * (high_posx - low_posx)
	local fx = math.max( low_posx + dx - 2,2 )--final x

	self.m_bar:setScaleX(fs)
	self.m_bar_par:setPositionX(fx)

	if self.m_refreshFuncArr then
		local initFlag = self.m_initFlag
		self.m_initFlag = false

		for i,refreshFunc in ipairs(self.m_refreshFuncArr) do
			if self.m_curPro >= self.m_nodeProArr[i][NodeProIndex.ProNum] and not 
				self.m_refreshFuncCalled[i] then

				self.m_refreshFuncCalled[i] = true
				refreshFunc(initFlag)
			end
		end
	end
end

function customProgressBar:makeProParticle(  )
	local tn = cc.Node:create()
	local beginColor = cc.c4b(0, 0, 0, 0)
	local endColor = cc.c4b(0, 0, 0, 0)
	for i = 1, 3 do
		local path = string.format("Loading_%d", i)
		local particle = ParticleController:call("createParticle", path)
		if (i == 1) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 100 / 255, 100 / 255)
		elseif (i == 2) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 0 / 255, 100 / 255)
		else
			beginColor = cc.c4b(255 / 255, 255 / 255, 255 / 255, 100 / 255)
		end

		particle:setStartColor(beginColor)
		particle:setEndColor(endColor)
		particle:setContentSize(cc.size(1000, 1000))
		tn:addChild(particle)
	end
	return tn
end

return customProgressBar
-- @Author: yanwei
-- @Date: 2021-04-13 09:59:45
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-13 09:59:45
-- 抽卡奖励
local HeroBadgeLuckyDrawReward = class('HeroBadgeLuckyDrawReward', PopupBaseView)

local ViewType = {
	Normal = 'Normal',--普通抽卡
	Senior = 'Senior',--高级抽卡
}

local DrawTimes = {
    Draw_1 = 1,
    Draw_10 = 10,
}

function HeroBadgeLuckyDrawReward:create(dataList, panelId)
	local view = HeroBadgeLuckyDrawReward.new()
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeLuckyDrawReward.ccbi",0,nil,true,
        {"onClickBtnDraw", "onClickBtnOK"})
    if view:initView(dataList, panelId) then
        return view
    end
end

function HeroBadgeLuckyDrawReward:initView(dataList, panelId)
    self:registerTouchFuncs()
	self.control = HeroBadgeController:getInstance()
	self.badgeModel = self.control:getBadgeModel()
	self.m_dataList = dataList
	self.m_tpe = ViewType.Normal
	if #dataList>1 then
		self.m_tpe = ViewType.Senior
	end
	self.m_panelId = panelId --奖池Id
	self.m_poolInfo = self.badgeModel:getPoolInfoById(panelId)
	self.m_gacha_item = self.m_poolInfo.baseConfig.gacha_item -- 消耗道具
    self.gacha_type = self.m_poolInfo.baseConfig.gacha_type
	self:setData(dataList)
	self:setButtonState()
    if self.gacha_type  == "3" then 
		self.ui.m_drawMoreNode:setVisible(false)
		self.ui.m_senior10Node:setPositionX(300)
    end
    -- 更新动态资源
    if CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face") then
    	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    	self.ui.m_bgNode:removeAllChildren()
    	self.ui.m_dybg:setVisible(true)
  		self:showAnimBg()
  	else
  		self:showAnimCell( )
	end

    return true
end

function HeroBadgeLuckyDrawReward:setButtonState()
	-- 设置按钮状态
	local drawTime = DrawTimes.Draw_1
	if self.m_tpe == ViewType.Senior then
		drawTime = DrawTimes.Draw_10
	end
	self.ui.m_drawTitle:setString(getLang('671773', drawTime))
    if not string.isNilOrEmpty(self.m_gacha_item) then
		self.ui.m_nodeIcon1:removeAllChildren()
		CCCommonUtilsForLua:createGoodsIcon(self.m_gacha_item, self.ui.m_nodeIcon1, cc.size(40, 40))
		self.ui.m_nodeIcon1:removeChildByTag(GOODS_BG_TAG)
		self.ui.m_cost:setString(drawTime)
	end 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("101274"))
end

-- 生成奖励项
function HeroBadgeLuckyDrawReward:setData( dataList )
	self.itemSize = 0			-- 奖品数量
	if dataList then
		local HeroBadgeLuckyDrawRewardCell = Drequire("game.hero.badge.HeroBadgeLuckyDrawRewardCell")
		-- 解析物品
		self.itemSize = #dataList
		for i=1,self.itemSize do
			local item = dataList[i]
			local cell = HeroBadgeLuckyDrawRewardCell:create(item)
			cell:setTag(i)
			cell:setScale(0.8)
			cell:setPosition(self:getCellPosition(i))
			self.ui.m_bg:addChild(cell)
		end

		-- 如果最终只抽到一个奖品，则将奖品居中显示
		if self.itemSize == 1 then
			local cell = self.ui.m_bg:getChildByTag(1)
			if cell then
				local sizeBg = self.ui.m_bg:getContentSize()
				local sizeCell = cell:getContentSize()
				cell:setScale(1)
				cell:setPosition((sizeBg.width -sizeCell.width)/ 2, (sizeBg.height - sizeCell.height)/ 2)
			end

			self.ui.m_labelGet:setString(getLang('169846'))	--169846=恭喜获得
		end
	else
		Dprint("HeroBadgeLuckyDrawRewardCell:setData dict is nil")
	end
end

-- 获取单元格位置
function HeroBadgeLuckyDrawReward:getCellPosition( index )
	index = atoi(index)
	if index == 10 then
		index = 11
	end
	local startX = 55
	local startY = 400
	local idx1 = math.floor((index-1)/3)
	local idx2 = (index-1)%3
	return ccp(startX+150*idx2, startY-140*idx1)
end

-- 背景动画
function HeroBadgeLuckyDrawReward:showAnimBg(  )
	local delay = 0
	if self.ui.m_sprBg then
		local scaleTo1 = cc.ScaleTo:create(0.2, 8)
		local scaleTo2 = cc.ScaleTo:create(0.1, 8, 7.5)
		local scaleTo3 = cc.ScaleTo:create(0.1, 8, 8)

		local function callback() self:showAnimCell() end
    	local call = cc.CallFunc:create(callback)
		local sequence = cc.Sequence:create(scaleTo1, scaleTo2, scaleTo3, call)
		self.ui.m_sprBg:runAction(sequence)
	else
		self:showAnimCell()
	end
end

-- 奖励项动画
function HeroBadgeLuckyDrawReward:showAnimCell(  )
	if self.ui.m_lineLeft then
		self.ui.m_lineLeft:setVisible(true)
	end
	if self.ui.m_lineRight then
		self.ui.m_lineRight:setVisible(true)
	end

	self.itemIndex = 1
	local delt = 0.1
	if self.itemSize <= 1 then
		delt = 0
	end
	self.m_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateItem() end, delt, false)
end


-- 奖励物品逐个显示
function HeroBadgeLuckyDrawReward:updateItem(  )
	if self.itemIndex <= self.itemSize then
		local cell = self.ui.m_bg:getChildByTag(self.itemIndex)
		if cell then
			cell:showAnim(self.itemSize)
		end
	    if self.itemIndex == self.itemSize then
            self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
        end
    end
    self.itemIndex = self.itemIndex + 1
end

function HeroBadgeLuckyDrawReward:onTouchBegan(x, y)
	return true
end

function HeroBadgeLuckyDrawReward:onTouchMoved(x, y)
end

function HeroBadgeLuckyDrawReward:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function HeroBadgeLuckyDrawReward:onClickBtnDraw()
	-- 抽卡
	local times = 1
	if self.m_tpe == ViewType.Senior then
		times = 10
	end
	self:call('closeSelf')
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqDraw(self.m_panelId, times)
end

function HeroBadgeLuckyDrawReward:onClickBtnOK()
    self:call('closeSelf')
end

function HeroBadgeLuckyDrawReward:onEnter()
    
end

function HeroBadgeLuckyDrawReward:onExit()
    if self.m_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
    end
end

return HeroBadgeLuckyDrawReward
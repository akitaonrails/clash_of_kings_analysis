-- @Author: yanwei
-- @Date:   2019-12-30 18:02:00
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-28 11:40:33
-- 抽卡奖励展示界面

local FTLuckDrawRewardView = class('FTLuckDrawRewardView', function()
    return PopupBaseView:create()
end)
local ViewType = {
	Normal = 'Normal',--普通抽卡
	Senior = 'Senior',--高级抽卡
}
FTLuckDrawRewardView.__index = FTLuckDrawRewardView

local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr'):getInstance()

function FTLuckDrawRewardView:create( dataList, callback, just_show, isAssist )
	local view = FTLuckDrawRewardView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
	Drequire("game.formationTrain.luck.FTLuckDrawRewardView_ui"):create(view, 0)
	view.callback = callback
	view.m_justShow = just_show
	if view:initView(dataList, isAssist) then
		return view
	end
end

function FTLuckDrawRewardView:initView( dataList, isAssist )
    self.bagModel = FormationTrainCtr:getBagModel()
    self.configModel = FormationTrainCtr:getConfigModel()

	if self.m_justShow == true then
		local parentSize = self.ui.m_nodeBtns:getContentSize()
		self.ui.m_senior10Node:setPositionX(parentSize.width/2)
		self.ui.m_drawMoreNode:setVisible(false)
	end

	self.tpe = ViewType.Senior--界面类型
	self.dataList = dataList
	if #self.dataList == 1 then
		self.tpe = ViewType.Normal
	end
	self.v_isAssist = isAssist
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

    self:setData(dataList)

    -- 更新动态资源
    if CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face") then
    	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    	self.ui.m_bgNode:removeAllChildren()
    	self.ui.m_dybg:setVisible(true)

  		self:showAnimBg()
  	else
  		self:showAnimCell( )
    end

    if self.v_isAssist then
		self.ui.m_nodeBtns:setVisible(false)
	end
	if self.ui.m_drawMoreNode:isVisible() then
		self:initBtn()
	end
	self:setEffect()

	return true
end

function FTLuckDrawRewardView:getPoolData(  )
	-- 获取奖池数据
	if isFunOpenByKey('formation_train_period') then
		return self.bagModel:getDrawPool()[FormationTrainCtr.clickPoolIdx]
	else
		local drawInfo = self.bagModel:getDrawInfor()
		return {
			activityId = '0',
			drawId = '0',
			goodsId = self.configModel:getDrawCostItemId(),
			score = '1',
			freeTimes = drawInfo.freeTimes,
			updateTime = drawInfo.updateTime,
		}
	end
end

function FTLuckDrawRewardView:initBtn(  )
	local poolData = self:getPoolData()
	self.itemId = tonumber(poolData.goodsId)
	-- 设置按钮
	CCCommonUtilsForLua:createGoodsIcon(self.itemId, self.ui.m_nodeIcon1, cc.size(36, 36))
    self.ui.m_nodeIcon1:removeChildByTag(GOODS_BG_TAG)
    CCCommonUtilsForLua:createGoodsIcon(self.itemId, self.ui.m_nodeIcon2, cc.size(36, 36))
    self.ui.m_nodeIcon2:removeChildByTag(GOODS_BG_TAG)
    self:updateNumber()
    if self.tpe == ViewType.Normal then
    	self.ui.m_cost:setString('1')
    	self.ui.m_drawTitle:setString(getLang('9711907', '1'))--9711907=演练{0}次
		local freeTimes = atoi(poolData.freeTimes)
		if freeTimes and freeTimes>0 then
			--免费
			self.ui.m_lblFree:setVisible(true)
			self.ui.m_nodeIcon1:setVisible(false)
			self.ui.m_cost:setVisible(false)
		else
			self.ui.m_lblFree:setVisible(false)
			self.ui.m_nodeIcon1:setVisible(true)
			self.ui.m_cost:setVisible(true)
		end
    else
    	self.ui.m_cost:setString('10')
    	self.ui.m_drawTitle:setString(getLang('9711907', '10'))
    end
end

function FTLuckDrawRewardView:updateNumber()
    local itemId = tonumber(self.itemId)
    if itemId > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo == nil then
            return
        end
        local count = tinfo:call("getCNT")
        self.ui.m_lblTotal:setString('X' .. count)
    end
end

function FTLuckDrawRewardView:setEffect(  )
	-- 设置特效
    local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi3')
    if particle1 then
    	self.ui.m_nodeParticle1:removeAllChildren()
    	self.ui.m_nodeParticle1:addChild(particle1)
    end
    local particle2 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing1')
    if particle2 then
    	self.ui.m_nodeParticle2:removeAllChildren()
        self.ui.m_nodeParticle2:addChild(particle2)
    end
    local particle3 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi2')
    if particle3 then
    	self.ui.m_nodeParticle3:removeAllChildren()
    	self.ui.m_nodeParticle3:addChild(particle3)
    end    
    local particle4 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi1')
    if particle4 then
    	self.ui.m_nodeParticle4:removeAllChildren()
    	self.ui.m_nodeParticle4:addChild(particle4)
    end
    local particle5 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu2')
    if particle5 then
    	self.ui.m_nodeParticle5:removeAllChildren()
    	self.ui.m_nodeParticle5:addChild(particle5)
    end
    local particle6 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu1')
    if particle6 then
    	self.ui.m_nodeParticle6:removeAllChildren()
    	self.ui.m_nodeParticle6:addChild(particle6)
    end
end

-- 生成奖励项
function FTLuckDrawRewardView:setData( dataList )
	self.itemSize = 0			-- 奖品数量
	if dataList then
		local FTLuckDrawRewardCell = Drequire("game.formationTrain.luck.FTLuckDrawRewardCell")
		-- 解析物品
		self.itemSize = #dataList
		for i=1,self.itemSize do
			local item = dataList[i]
			local cell = FTLuckDrawRewardCell:create(true, item)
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
		Dprint("FTLuckDrawRewardView:setData dict is nil")
	end
end

-- 获取单元格位置
function FTLuckDrawRewardView:getCellPosition( index )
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
function FTLuckDrawRewardView:showAnimBg(  )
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
function FTLuckDrawRewardView:showAnimCell(  )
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
function FTLuckDrawRewardView:updateItem(  )
	if self.itemIndex <= self.itemSize then
		local cell = self.ui.m_bg:getChildByTag(self.itemIndex)
		if cell and cell:isNotPlayedAnim() then
			cell:showAnim(self.itemSize)
		end
		if not cell:isPlayDrawOrange() then
			self.itemIndex = self.itemIndex + 1
		end
	else
		if self.v_isAssist then
			if self.itemIndex > self.itemSize + 8 then
				self:onClickBtnOK()
				CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
			end
			self.itemIndex = self.itemIndex + 1
		else
			self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
		end
	end
end

function FTLuckDrawRewardView:onClickBtnDraw(  )
	--点击继续
	local cmdManager = FormationTrainCtr:getCmdManager()
	local times = 1
	if self.tpe == ViewType.Senior then
		times = 10
	end
	self:onClickBtnOK()
	local poolData = self:getPoolData()
	cmdManager:reqFormationTrainDraw(times, poolData.activityId, poolData.drawId)
end

function FTLuckDrawRewardView:onClickBtnOK(  )
	-- 点击确定
	PopupViewController:call("removePopupView", self)
	if self.callback then
		self.callback()
	end
end

function FTLuckDrawRewardView:onTouchBegan(x, y)
	if self.v_isAssist then 
		return false
	end

	return true
end

function FTLuckDrawRewardView:onTouchMoved(x, y)
end

function FTLuckDrawRewardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, x, y)) then
		HeroLuckDrawController.v_isReqing = 0
		PopupViewController:call("removePopupView", self)
		if self.callback then
			self.callback()
		end
	end
end

function FTLuckDrawRewardView:onEnter(  )
	
end

function FTLuckDrawRewardView:onExit(  )
	if self.m_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
	end
end

return FTLuckDrawRewardView
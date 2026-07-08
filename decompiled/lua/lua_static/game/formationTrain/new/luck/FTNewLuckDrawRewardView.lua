-- @Author: yanwei
-- @Date: 2020-12-03 17:01:32
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-29 17:38:42
-- 抽卡 奖励展示
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTNewLuckDrawRewardView = class('FTNewLuckDrawRewardView', function()
    return PopupBaseView:create()
end)
local ViewType = {
	Normal = 'Normal',--普通抽卡
	Senior = 'Senior',--高级抽卡
	Super = 'Super',--百连抽
}
FTNewLuckDrawRewardView.__index = FTNewLuckDrawRewardView

local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr'):getInstance()

function FTNewLuckDrawRewardView:create( dataList, callback, just_show )
	local view = FTNewLuckDrawRewardView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
	Drequire("game.formationTrain.new.luck.FTNewLuckDrawRewardView_ui"):create(view, 0)
	view.callback = callback
	view.m_justShow = just_show
	if view:initView(dataList) then
		return view
	end
end

function FTNewLuckDrawRewardView:initView( dataList )
	self:addModelLayer()
	self.v_isAssist = false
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
	elseif #self.dataList<=10 then
		self.tpe = ViewType.Senior
	else
		self.tpe = ViewType.Super
		table.sort(dataList, function(a, b)
			--按品质排序
			local aCfg = a.baseConfig
			local bCfg = b.baseConfig
			return aCfg.quality > bCfg.quality
		end)
	end
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
	end
	self.ui.m_touchLayer:setTouchEnabled(true)
    -- self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	if self.tpe == ViewType.Super then
		self.ui.m_nodeList:setVisible(false)
		self.m_tableview = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
	end
    self:setData(dataList)

    -- 更新动态资源
    if CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face") then
    	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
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

function FTNewLuckDrawRewardView:addModelLayer()
	self:call("setModelLayerDisplay", false)
	local layer1 = CCModelLayerColor:call("create")
	layer1:setAnchorPoint(cc.p(0, 0))
	layer1:setContentSize(self:getContentSize())
	layer1:setPosition(0, 0)
	layer1:setOpacity(0)
	layer1:runAction(cc.FadeTo:create(0.5, 180))
	layer1:setColor(cc.BLACK)
	self.ui.m_nodeModel:addChild(layer1)
end

function FTNewLuckDrawRewardView:getPoolData(  )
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

function FTNewLuckDrawRewardView:initBtn(  )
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
    elseif self.tpe == ViewType.Senior then
    	self.ui.m_cost:setString('10')
    	self.ui.m_drawTitle:setString(getLang('9711907', '10'))
	else
		self.ui.m_cost:setString('100')
    	self.ui.m_drawTitle:setString(getLang('9711907', '100'))
    end
end

function FTNewLuckDrawRewardView:updateNumber()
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

function FTNewLuckDrawRewardView:setEffect(  )
	-- 设置特效
	local particleNames = {'chouka_one1', 'chouka_one2', 'chouka_one3'}
	if self.tpe == ViewType.Senior then
		-- particleNames = {'chouka_ten1', 'chouka_ten2', 'chouka_ten3'}
	end
    self.ui.m_nodeParticle2:removeAllChildren()
	for i,v in ipairs(particleNames) do
		local particle = Utils.createParticle(v)
		if particle then
			self.ui.m_nodeParticle2:addChild(particle)
		end
	end
end

-- 生成奖励项
function FTNewLuckDrawRewardView:setData( dataList )
	self.itemSize = 0			-- 奖品数量
	if dataList then
		local FTLuckDrawRewardCell = Drequire("game.formationTrain.new.luck.FTNewLuckDrawRewardCell")
		-- 解析物品
		self.itemSize = #dataList
		if self.tpe == ViewType.Super then
			-- 百连抽
			self.m_tableview:reloadData()
		else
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
		end
	else
		Dprint("FTNewLuckDrawRewardView:setData dict is nil")
	end
end

function FTNewLuckDrawRewardView:numberOfCellsInTableView()
    return math.ceil(#self.dataList/3)
end

function FTNewLuckDrawRewardView:numberOfGridsInCell()
    return 3
end

function FTNewLuckDrawRewardView:gridSizeForTable()
    return 166, 170
end


function FTNewLuckDrawRewardView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.dataList then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.dataList[luaIdx]

    if not cell then 
		local FTLuckDrawRewardCell = Drequire("game.formationTrain.new.luck.FTNewLuckDrawRewardCell")
        cell = FTLuckDrawRewardCell:create(false, itemData)
		cell:setRootPos(cc.p(33,50))
	else
		cell:refreshCell(itemData, false)
    end

	return cell
end

-- 获取单元格位置
function FTNewLuckDrawRewardView:getCellPosition( index )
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
function FTNewLuckDrawRewardView:showAnimBg(  )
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
function FTNewLuckDrawRewardView:showAnimCell(  )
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
	if self.tpe == ViewType.Super then
		self.ui.m_nodeList:setVisible(true)
	else
		self.m_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateItem() end, delt, false)
	end
end


-- 奖励物品逐个显示
function FTNewLuckDrawRewardView:updateItem(  )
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

function FTNewLuckDrawRewardView:onClickBtnDraw(  )
	--点击继续
	if self.bagModel:checkBagMax() then
		LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
		return
	end
	local cmdManager = FormationTrainCtr:getCmdManager()
	local times = 1
	if self.tpe == ViewType.Senior then
		times = 10
	elseif self.tpe == ViewType.Super then
		times = 100
	end
	local drawInfor = self:getPoolData()
	local freeTimes = tonumber(drawInfor.freeTimes or 0)
	local count = Utils.getItemNum(self.itemId)
	if count<times-freeTimes then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
		return
	end
	PopupViewController:call("removePopupView", self)
	local poolData = self:getPoolData()
	cmdManager:reqFormationTrainDraw(times, poolData.activityId, poolData.drawId)
	gNotifierCenter:trigger(Events.FTNewLuckCloseReward, 1)
end

function FTNewLuckDrawRewardView:onClickBtnOK(  )
	-- 点击确定
	PopupViewController:call("removePopupView", self)
	if self.callback then
		self.callback()
	end
	gNotifierCenter:trigger(Events.FTNewLuckCloseReward, 0)
end

function FTNewLuckDrawRewardView:onTouchBegan(x, y)
	if self.v_isAssist then 
		return false
	end

	return true
end

function FTNewLuckDrawRewardView:onTouchMoved(x, y)
end

function FTNewLuckDrawRewardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, x, y)) then
		HeroLuckDrawController.v_isReqing = 0
		PopupViewController:call("removePopupView", self)
		if self.callback then
			self.callback()
		end
	end
end

function FTNewLuckDrawRewardView:onEnter(  )
	
end

function FTNewLuckDrawRewardView:onExit(  )
	if self.m_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
	end
end

return FTNewLuckDrawRewardView
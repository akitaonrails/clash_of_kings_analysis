-- @Author: haoyanwei
-- @Date:   2020-02-10 19:31:17
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-23 14:57:33
--阵法筛选界面
local FTFilterBtn = Drequire('game.formationTrain.bag.FTFilterBtn')
local FTFilterView = class('FTFilterView',  function() return PopupBaseView:create() end)
FTFilterView.__index = FTFilterView

local ViewType = {
	Change = 'Change',--更换
	Bag = 'Bag',--背包
	Auction = 'Auction', --阵法拍卖行
	AuctPutOn = 'AuctPutOn', --阵法拍卖行上架
}

local ViewConfig = {
	quality = {--品质
		2,3,4,5
	},
	combination = {--套装
		1,2,3,4--,5,6,7,8 --如果回到8个，需要同步修改ccb中节点尺寸
	},
	position = {--位置
		1,2,3,4,5,6,7,8
	},
	wear_lock = {--穿戴锁定
		1,2,3,4--未穿戴  穿戴  未解锁  解锁
	},
	extra_group = {--额外属性兵种
		1,2,3,4,--5,6,7,8
	}
}

function FTFilterView:create( tpe, selects, callback )
	local view = FTFilterView.new()
	Drequire("game.formationTrain.bag.FTFilterView_ui"):create(view, 0)
	if view:initView(tpe, selects, callback) then
		return view
	end
end

function FTFilterView:initView( tpe, selects, callback )
	self.m_tpe = tpe
	self.callback = callback
	--title
	self.dataList = {}--cell
	self.isDetail = false --展开
	self.m_selects = self:copySelects(selects) --选中的key
	self.m_items = {}--所有button
	if tpe == ViewType.Change then
		self.ui.m_titleLabel:setString(getLang('9711871'))--9711871=阵法筛选-更换
		self.dataList = {'quality', 'combination','extra','extra_group'}
	elseif tpe == ViewType.Bag then
		self.ui.m_titleLabel:setString(getLang('9711870'))--9711870=阵法筛选-背包
		self.dataList = {'position', 'combination', 'quality', 'wear_lock','extra','extra_group'}
	elseif tpe == ViewType.Auction then
		self.ui.m_titleLabel:setString(getLang('9711870'))--9711870=阵法筛选
		self.dataList = {'combination'}
	elseif tpe == ViewType.AuctPutOn then
		self.ui.m_titleLabel:setString(getLang('9711870'))--9711870=阵法筛选
		self.dataList = {'position', 'combination', 'quality','extra','extra_group'}
	end
	self:createSW()

	if tpe == ViewType.Change then
		self:onClickQualityDetail()
	end
	return true
end

function FTFilterView:copySelects( selects )
	-- 深拷贝
	local _res = {}
	local function deepCpy( origin, tbl )
		for k,v in pairs(tbl) do
			if type(v) == 'table' then
				origin[k] = {}
				deepCpy(origin[k], v)
			else
				origin[k] = v
			end
		end
	end
	deepCpy(_res, selects)
	return _res
end

function FTFilterView:createSW(  )
	-- 创建滑动
	local viewSize = self.ui.m_nodeList:getContentSize();
	self.scrollView = CCScrollView:create(viewSize)
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.ui.m_nodeList:addChild(self.scrollView)

    self.ui.m_nodeContent:retain()
    self.ui.m_nodeContent:removeFromParent()
    self.ui.m_nodeContent:setPositionX(0)
    self.scrollView:addChild(self.ui.m_nodeContent)
    self.ui.m_nodeContent:release()

    --创建节点
    local h = 0
    for i,v in ipairs(self.dataList) do
    	local node = self:createCell(v)
    	node:setPositionY(h)
    	h = h-node:getContentSize().height
    end
    local contentSize = cc.size(viewSize.width, -h)
    self.scrollView:setContentSize(contentSize)
    self.ui.m_nodeContent:setPositionY(-h)
    self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTFilterView:getNodeByKey( key )
	-- 根据键取节点
	if key == 'quality' then
		return self.ui.m_nQuality
	elseif key == 'combination' then
		return self.ui.m_nSuit
	elseif key == 'position' then
		return self.ui.m_nPosition
	elseif key == 'wear_lock' then
		return self.ui.m_nWearLock
	elseif key == 'extra' then
		return self.ui.m_nMore
	elseif key == 'extra_group' then
		return self.ui.m_nExtraGroup
	end
end

function FTFilterView:createCell( key )
	-- 创建cell
	local FTFilterBtn = Drequire('game.formationTrain.bag.FTFilterBtn')
	local createBtns = function ( node, data )
		-- 创建button
		local parent = node:getChildByTag(100)
		if not parent or not data then
			return
		end
		local startX = 0
		local startY = -27
		for i,v in ipairs(data) do
			local btn = FTFilterBtn:create(key, v, self.m_selects)
			parent:addChild(btn)
			local idx1 = math.floor((i-1)/4)
			local idx2 = (i-1)%4
			local x = startX+idx2*130
			local y = startY-idx1*60
			btn:setPosition(ccp(x, y))
			self.m_items[#self.m_items+1] = btn
		end
	end
	local data = ViewConfig[key]
	local node = self:getNodeByKey(key)
	node:setVisible(true)
	createBtns(node, data)
	return node
end

function FTFilterView:updateDetail( ... )
	-- 刷新折叠
	if self.isDetail then
		self.ui.m_sprArrow:setRotation(90)
	else
		self.ui.m_sprArrow:setRotation(0)
	end

	local h = 0
	local extra = false
	for i,v in ipairs(self.dataList) do
		if extra then
			local node = self:getNodeByKey(v)
			node:setPositionY(h)
			local itemNode = node:getChildByTag(100)
			if not self.isDetail then
				itemNode:setVisible(false)
			else
				--折叠
				itemNode:setVisible(true)
				h = h-150
			end
			h = h-node:getContentSize().height
		end
		if v == 'extra' then
			extra = true
			local node = self:getNodeByKey(v)
			h = node:getPositionY()-node:getContentSize().height
		end
	end
	local viewSize = self.scrollView:getViewSize()
	local contentSize = cc.size(viewSize.width, -h)
    self.scrollView:setContentSize(contentSize)
    self.ui.m_nodeContent:setPositionY(-h)
    self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTFilterView:onClickClose(  )
	-- 关闭
	PopupViewController:call("removePopupView", self)
end

function FTFilterView:onClickClear(  )
	-- 清空
	self.m_selects = {}
	for i,item in ipairs(self.m_items) do
		item:reset(self.m_selects)
	end
end

function FTFilterView:onClickOK( ... )
	-- 点击确定
	-- dump(self.m_selects, 'FTFilterView:onClickOK--')
	if self.callback then
		self.callback(self.m_selects)
	end
	self:onClickClose()
end

function FTFilterView:onClickDetail( ... )
	-- 展开、折叠
	self.isDetail = not self.isDetail
	self:updateDetail()
end

function FTFilterView:onClickWearDetail( )
	-- 展开、折叠
	self.isWearDetail = not self.isWearDetail
	self.ui.m_sprWearLockArrow:setRotation(self.isWearDetail and 90 or 0)
	self:updateNodePos('wear_lock', self.isWearDetail)
end

function FTFilterView:onClickQualityDetail( )
	-- 展开、折叠
	self.isQualityDetail = not self.isQualityDetail
	self.ui.m_sprQualityArrow:setRotation(self.isQualityDetail and 90 or 0)
	self:updateNodePos('quality', self.isQualityDetail)
end

function FTFilterView:updateNodePos( node_name, is_show )
	local move_h = 0
	local start = false
	for i,v in ipairs(self.dataList) do
		local node = self:getNodeByKey(v)
		local itemNode = node:getChildByTag(100)
		if start then
			local h = node:getPositionY() - move_h
			node:setPositionY(h)
		end
		if v == node_name then
			start = true
			if is_show then
				itemNode:setVisible(true)
				move_h = 62
			else
				itemNode:setVisible(false)
				move_h = -62
			end
		end
	end
	local viewSize = self.scrollView:getViewSize()
	local contentSize = cc.size(viewSize.width, viewSize.height + move_h)
    self.scrollView:setContentSize(contentSize)
    self.ui.m_nodeContent:setPositionY(contentSize.height)
    self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

return FTFilterView
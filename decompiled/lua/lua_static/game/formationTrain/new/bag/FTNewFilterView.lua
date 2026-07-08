-- @Author: yanwei
-- @Date: 2020-11-30 17:44:25
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 17:47:09
--筛选
local FTFilterBtn = Drequire('game.formationTrain.bag.FTFilterBtn')
local FTNewFilterView = class('FTNewFilterView', PopupBaseView)
local ViewType = {
	Change = 'Change',--更换
	Merge = 'Merge', --合成
	Bag = 'Bag',--背包
}
local ViewConfig = {
	quality = {--品质
		key = 'quality',
		value = {2,3,4,5},
		big = 'Quality',
		small = 'quality'
	},
	combination = {--套装
		key = 'combination',
		value = {1,2,3,4},--,5,6,7,8 --如果回到8个，需要同步修改ccb中节点尺寸
		big = 'Suit',
		small = 'suit'
	},
	-- position = {--位置
	-- 	key = 'position',
	-- 	value = {1,2,3,4,5,6,7,8},
	-- 	big = 'Position',
	-- 	small = 'position'
	-- },
	wear_lock = {--穿戴锁定
		key = 'wear_lock',
		value = {1,2,3,4},--未穿戴  穿戴  未解锁  解锁
		big = 'Wear',
		small = 'wear'
	},
	extra_group = {--额外属性兵种
		key = 'extra_group',
		value = {1,2,3,4},--5,6,7,8
		big = 'ExtGroup',
		small = 'extGroup'
	}
}
function FTNewFilterView:create(tpe, selects, callback)
    local view = FTNewFilterView.new()
	Drequire("game.formationTrain.new.bag.FTNewFilterView_ui"):create(view, 0)
	if view:initView(tpe, selects, callback) then
		return view
	end
end

function FTNewFilterView:initView(tpe, selects, callback)
    self.m_tpe = tpe
    self.callback = callback
	self.m_selects = self:copySelects(selects) --选中的key
	self.m_viewConfig = {'quality', 'wear_lock', 'combination'}
	if tpe == ViewType.Bag then
		self.ui.m_titleLabel:setString(getLang('9711870'))--9711870=阵法筛选-背包
		self.m_viewConfig = {'quality', 'wear_lock'}
	elseif tpe == ViewType.Change then
		self.ui.m_titleLabel:setString(getLang('6000016'))--6000016=阵法筛选
		self.m_viewConfig = {'quality', 'combination'}
	elseif tpe == ViewType.Merge then
		self.ui.m_titleLabel:setString(getLang('6000016'))--6000016=阵法筛选
		self.m_viewConfig = {'quality'}
	end

	for k,v in pairs(ViewConfig) do
		local node = self.ui['m_n'..v.big]
		if node then
			node:setVisible(false)
		end
	end
	local height = 0
	for i,v in ipairs(self.m_viewConfig) do
		local config = ViewConfig[v]
		local node = self.ui['m_n'..config.big]
		if node then
			node:setVisible(true)
			node:setPositionY(height)
			height = height - node:getContentSize().height - 30
			self:refreshTab(config)
		end
	end
	
    return true
end

function FTNewFilterView:copySelects( selects )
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

function FTNewFilterView:refreshTab(viewConfig)
	-- 刷新tab
	local value = viewConfig.value
	local key = viewConfig.key
	local big = viewConfig.big
	local small = viewConfig.small
	local select = self.m_selects[key] or {}
	for i, v in ipairs(value) do
		local isSelect = select[v]
		self.ui['m_btn'..big..i]:setEnabled(true)
		self.ui['m_'..small..'Nor'..i]:setVisible(not isSelect)
		self.ui['m_'..small..'Sel'..i]:setVisible(isSelect)
	end
end

function FTNewFilterView:onClickKey(key, tag)
	local viewConfig = ViewConfig[key]
	local _value = viewConfig.value[tag]
	self.m_selects[key] = self.m_selects[key] or {}
	self.m_selects[key][_value] = not self.m_selects[key][_value]
	if not self.m_selects[key][_value] then
		self.m_selects[key][_value] = nil
	end
	self:refreshTab(viewConfig)
end

function FTNewFilterView:onClickExtGroup(pSender)
	local tag = pSender:getTag()
	local key = 'extra_group'
	self:onClickKey(key, tag)
end

function FTNewFilterView:onClickSuit(pSender)
	local tag = pSender:getTag()
	local key = 'combination'
	self:onClickKey(key, tag)
end

function FTNewFilterView:onClickWear(pSender)
	local tag = pSender:getTag()
	local key = 'wear_lock'
	self:onClickKey(key, tag)
end

function FTNewFilterView:onClickQuality(pSender)
	local tag = pSender:getTag()
	local key = 'quality'
	self:onClickKey(key, tag)
end

function FTNewFilterView:onClickClear()
	for i,v in ipairs(self.m_viewConfig) do
		self.m_selects[v] = {}
		local config = ViewConfig[v]
		self:refreshTab(config)
	end
end

function FTNewFilterView:onClickOK()
	if self.callback then
		self.callback(self.m_selects)
	end
	self:onClickClose()
end

function FTNewFilterView:onClickClose()
	-- body
	PopupViewController:call("removePopupView", self)
end

return FTNewFilterView
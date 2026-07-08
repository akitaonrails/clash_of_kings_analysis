--[[
	先祖战场：战场内提示
	2018.8.21	Awen
]]

local AncestralTrialTipView = class("AncestralTrialTipView", function()
    return PopupBaseView:create()
end)
AncestralTrialTipView.__index = AncestralTrialTipView

local AncestralTrialTipCell = class("AncestralTrialTipCell", function()
	return CCTableViewCell:new()
end)
--------------------------------------------------------------------------
function AncestralTrialTipView.create()
	local view = AncestralTrialTipView.new()
	Drequire("game.Battlefield.AncestralTrialTipView_ui"):create(view, 0)

	view:initView()
  	return view
end

function AncestralTrialTipView:initView()
	Dprint("AncestralTrialTipView:initView")

	CCLoadSprite:call("loadDynamicResourceByName", "BattlefieldIntro_face")
	-- 标题
	self.ui.m_labelTitle:setString(getLang('3200101'))	--3200101=杀戮战场提示
	self.ui.m_labelNoShow:setString(getLang('3200104'))	--3200104=以后不再提示
	
	-- 
	local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_guide")
	self.showData = {}
	-- dump(xmlData, "xmlData")
	for _, intro in pairs(xmlData) do
		table.insert(self.showData, intro)
	end

	local function sort(i1, i2)
		return atoi(i1.list) < atoi(i2.list)
	end

	if #self.showData > 1 then table.sort(self.showData, sort) end

	self.v_cellCount = #self.showData
	self.v_tableViewSize = self.ui.m_nodeList:getContentSize()

	if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end

	local function createFunc(index)
		return AncestralTrialTipCell.create(self.showData[index + 1])
	end

	local function refreshFunc(cell, index)
		cell:refresh(self.showData[index + 1])
	end

	local function cellMoveEvent(cell, index)
		self.v_index = index + 1
		self:refresh(self.showData[index + 1])
	end

	self.m_tableView = Drequire("game.utility.TableViewCircle").new({
		size          = self.v_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = self.v_cellCount,
		cellSize      = self.v_tableViewSize
	})

	self.ui.m_nodeList:addChild(self.m_tableView)

	self.v_index = 1
	self:moveCellToIndex(self.v_index)

	-- 
	self.ui.m_sprShowFlag:setVisible(true)
	cc.UserDefault:getInstance():setBoolForKey("isAncestralShowTipNew", false)
end

function AncestralTrialTipView:refresh()
	self.ui.m_labelProcess:setString(getLang('102173', self.v_index, self.v_cellCount))	--102173={0}/{1}
	-- if self.v_index == 1 then
	-- 	self.ui.m_labelDes:setString(getLang('3200103'))	-- 3200103=击杀怪物获得积分
	-- elseif self.v_index == 2 then
	-- 	self.ui.m_labelDes:setString(getLang('3200105'))	-- 3200105=存好描述测试文本
	-- elseif self.v_index == 3 then
	-- 	self.ui.m_labelDes:setString(getLang('3200106'))	-- 3200106=PVP攻城胜利描述测试文本
	-- end

	local desc = self.showData[self.v_index].describe
	self.ui.m_labelDes:setString(getLang(desc))
end

function AncestralTrialTipView:moveCellToIndex(index, showAciton)
	self:refresh()

	if showAciton and showAciton == true then
		self.m_tableView:moveNextCell(index - 1, false)
	else
		self.m_tableView:moveNextCell(index - 1, true)
	end
end

function AncestralTrialTipView:onEnter()
	Dprint('AncestralTrialTipView:onEnter')
	registerScriptObserver(self, self.onClickBtnClose, 'AncestralTrialTipView:onClickBtnClose')
end

function AncestralTrialTipView:onExit(  )
	Dprint('AncestralTrialTipView:onExit')
	unregisterScriptObserver(self, 'AncestralTrialTipView:onClickBtnClose')
end

-- 点击关闭
function AncestralTrialTipView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

-- 点击👈
function AncestralTrialTipView:onClickBtnLeft(  )
	self.v_index = self.v_index - 1
	if self.v_index < 1 then
		self.v_index = self.v_cellCount
	end
	self:moveCellToIndex(self.v_index, true)
end

-- 点击👉
function AncestralTrialTipView:onClickBtnRight(  )
	self.v_index = self.v_index + 1
	if self.v_index > self.v_cellCount then
		self.v_index = 1
	end
	self:moveCellToIndex(self.v_index, true)	
end

-- 点击不再显示
function AncestralTrialTipView:onClickBtnNoShow()
	local _isShow = cc.UserDefault:getInstance():getBoolForKey("isAncestralShowTipNew", true)
	_isShow = not _isShow
	cc.UserDefault:getInstance():setBoolForKey("isAncestralShowTipNew", _isShow)
	self.ui.m_sprShowFlag:setVisible(_isShow)
end

--------------------------------------------------------------------------
function AncestralTrialTipCell.create(info)
	local ret = AncestralTrialTipCell.new()
    ret:initView(info)
    return ret
end

function AncestralTrialTipCell:initView(info)
	-- Dprint('AncestralTrialTipCell:initView', index)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/BattlefieldAncestralTipCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("loadccb BattlefieldAncestralTipCell error -->"..ccbiURL)
        return
	end
	self:addChild(nodeccb)
	
	self:refresh(info)
end

function AncestralTrialTipCell:refresh(info)
	local sf = CCLoadSprite:call("loadResource", info.img .. ".png")
	if sf then
		self.m_sprBg:setSpriteFrame(sf)
	end
	self.m_labelTip:setString(getLang(info.title))
end
--------------------------------------------------------------------------

return AncestralTrialTipView
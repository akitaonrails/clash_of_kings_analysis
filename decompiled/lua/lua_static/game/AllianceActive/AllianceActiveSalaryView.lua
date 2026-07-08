-- 联盟任务俸禄界面
local AllianceActiveSalaryView = class("AllianceActiveSalaryView",
	function() 
		return cc.Layer:create()
	end
)

local AllianceActiveSalarPosterCell = class("AllianceActiveSalarPosterCell", function()
	return CCTableViewCell:new()
end)

function AllianceActiveSalaryView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceActive_face")
	local view = AllianceActiveSalaryView.new()
	Drequire("game.AllianceActive.AllianceActiveSalaryView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function AllianceActiveSalaryView:initView()
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()

	self.m_data = {{pic="AA_post_alliance_member.png", dialog="42500219"},
					{pic="AA_post_alliance_officials.png", dialog="42500218"}, 
					{pic="AA_post_alliance_champion.png", dialog="42500217"}}
	self:sendCmdGetData()
	return true
end

function AllianceActiveSalaryView:onClickAllianceRank()
    local view = Drequire("game.AllianceActive.AllianceActiveAllRankView"):create()
    PopupViewController:addPopupView(view)
end

function AllianceActiveSalaryView:sendCmdGetData()
	self.aaCtrl:requestSalaryInfoData()
end

function AllianceActiveSalaryView:refreshView(params)
	 local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceActiveSalaryView:refreshView", 10)
	
	self:setRewardInfo(tbl)
	self:createPosterTableView()
end

function AllianceActiveSalaryView:createPosterTableView()
	self.m_curIndex = 1
	self.m_cellCount = #self.m_data
	self.pointArr = {}
	self.m_tableViewSize = self.ui.m_layerImage:getContentSize()

	if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end

	local function createFunc(index)
		return AllianceActiveSalarPosterCell.create(self.m_data[index + 1])
	end

	local function refreshFunc(cell, index)
		cell:refresh(self.m_data[index + 1])
	end

	local function cellMoveEvent(cell, index)
		self.m_curIndex = index + 1
		self:refresh()
	end

	self.m_tableView = Drequire("game.utility.TableViewCircle").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = self.m_cellCount,
		cellSize      = self.m_tableViewSize
	})

	self.ui.m_layerImage:addChild(self.m_tableView)
	self:setTabPoint()
	self:moveCellToIndex(self.m_curIndex)
end

function AllianceActiveSalaryView:setTabPoint()
	local basePosX = 50
	local firstPosX = - (self.m_cellCount - 1)/2 * basePosX
	for i=1, self.m_cellCount do 
		local pointSpr1 = CCLoadSprite:createSprite("Gold_01_gold_new.png")
		local pointSpr2 = CCLoadSprite:createSprite("Gold_02_gold_new.png")
		pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		self.ui.m_nodeTabPoint:addChild(pointSpr1)
		self.ui.m_nodeTabPoint:addChild(pointSpr2)
		local data = {p1 = pointSpr1, p2 = pointSpr2}
		table.insert(self.pointArr, #self.pointArr+1, data)
	end
	self:updateTabPoint()
end

function AllianceActiveSalaryView:updateTabPoint()
	for i=1, #self.pointArr do
		if self.m_curIndex == i then
			self.pointArr[i].p1:setVisible(true)
			self.pointArr[i].p2:setVisible(false)
		else
			self.pointArr[i].p1:setVisible(false)
			self.pointArr[i].p2:setVisible(true)
		end
	end
end

function AllianceActiveSalaryView:setRewardInfo(params)
	self.ui.m_layerActiveReward:removeAllChildren()
	local scrollViewSize = self.ui.m_layerActiveReward:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_layerActiveReward:addChild(scrollView)
	self.m_infoNode = Drequire("game.AllianceActive.AllianceActiveSalaryRewardNode"):create(params)
	local scrollContentHeight = self.m_infoNode:getContentSize().height
	scrollView:addChild(self.m_infoNode)
	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end
end

function AllianceActiveSalaryView:onEnter()
	registerScriptObserver(self, self.refreshView, "MsgAllianceSalaryInfo")
end

function AllianceActiveSalaryView:onExit()
	unregisterScriptObserver(self, "MsgAllianceSalaryInfo")
end

function AllianceActiveSalaryView:refresh()
	self:updateTabPoint()
	if self.m_infoNode then
		self.m_infoNode:refreshView(self.m_curIndex)
	end
	self.ui.m_qualityTitle:setString(getLang(self.m_data[self.m_curIndex].dialog))
end

function AllianceActiveSalaryView:moveCellToIndex(index, showAciton)
	self:refresh()

	if showAciton and showAciton == true then
		self.m_tableView:moveNextCell(index - 1, false)
	else
		self.m_tableView:moveNextCell(index - 1, true)
	end
end

function AllianceActiveSalaryView:onClickLeft()
	self.m_curIndex = self.m_curIndex - 1
	if self.m_curIndex < 1 then
		self.m_curIndex = self.m_cellCount
	end
	self:moveCellToIndex(self.m_curIndex, true)
end

function AllianceActiveSalaryView:onClickRight()
	self.m_curIndex = self.m_curIndex + 1
	if self.m_curIndex > self.m_cellCount then
		self.m_curIndex = 1
	end
	self:moveCellToIndex(self.m_curIndex, true)
end

--------------------------------------------------------------------------
function AllianceActiveSalarPosterCell.create(data)
	local ret = AllianceActiveSalarPosterCell.new()
    ret:initView(data)
    return ret
end

function AllianceActiveSalarPosterCell:initView(data)
	-- Dprint('AllianceActiveSalarPosterCell:initView', data)
	self.m_sprBg = CCLoadSprite:createSprite(data.pic or "")
	self.m_sprBg:setPosition(cc.p(self.m_sprBg:getContentSize().width/2,self.m_sprBg:getContentSize().height/2))
	self:addChild(self.m_sprBg)
	self:refresh(data)
end

function AllianceActiveSalarPosterCell:refresh(data)
	local _spr = CCLoadSprite:call('getSF', data.pic)
	if _spr then
		self.m_sprBg:setSpriteFrame(_spr)
	end
end
--------------------------------------------------------------------------

return AllianceActiveSalaryView
-- @Author: yanwei
-- @Date: 2020-11-25 11:55:33
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-20 21:20:49
-- 阵法更换界面cell
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewChangeCell = class('FTNewChangeCell', CCTableViewCell)
local HandleType = {}

function FTNewChangeCell:create( page, btns )
	-- body
	local view = FTNewChangeCell.new()
	CCBLoadFile('FTNewChangeCell', view)
	if view:initView(page, btns) then
		return view
	end
end

function FTNewChangeCell:initView( page, btns )
	-- body
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.datas = {}
	self.m_page = page
	self.m_btns = btns or {}
	self.pageState = self.bagModel:getPageStateByIdx(page)

	self.m_tableView = self:createFTProsTableView(self.m_nodeList)
	self:refreshBtns(self.m_btns)
	local btns = {self.m_btnLock, self.m_btnCollect, self.m_btnDetail, self.m_btnyellow, self.m_btngreen, self.m_btnred}
	for i, v in ipairs(btns) do
		v:setSwallowsTouches(false)
	end
	self.m_nodeEnable:setVisible(false)
	self.m_nodeDisable:setVisible(true)
	self.m_lblNo:setString(getLang('9712314'))--9712314=请在下方选择阵法
	return true
end

function FTNewChangeCell:setPage(page)
	self.m_page = page
	self.pageState = self.bagModel:getPageStateByIdx(page)
end

function FTNewChangeCell:refreshBtns(btns)
	--刷新按钮
	local uibtns = {self.m_btnyellow, self.m_btngreen, self.m_btnred}
	for i, v in ipairs(uibtns) do
		v:setVisible(false)
	end

	self.m_btns = btns or {}
	self:setButtonDisplay()
end

function FTNewChangeCell:showNewFT(visible)
	self.m_sprNew:setVisible(visible)
end

function FTNewChangeCell:createFTProsTableView(parent)
	local cellSizeForTable = function(tab, idx)
		return 540, 26
	end

	local tableCellAtIndex = function(tab, idx)
		local cell = tab:dequeueCell()
		if not cell then
			local FTNewChangeCell = Drequire('game.formationTrain.new.main.FTNewProsCell')
			cell = FTNewChangeCell:create()
		end
		cell:refreshCell(self.datas[idx+1], idx, self.maxEffect)
		return cell
	end

	local numberOfCellsInTableView = function(tab, idx)
		return #self.datas
	end

	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTNewChangeCell:refreshCell(info , idx)
	self.m_info = info
	self.m_idx = idx

	self.m_nodeEnable:setVisible(false)
	self.m_nodeDisable:setVisible(false)
	if info then
		self.m_nodeEnable:setVisible(true)
	else
		self.m_nodeDisable:setVisible(true)
		return
	end
	-- 属性
	FTIconBase:setNormalPros({icon = self.m_icon, 
					bg = self.m_kuang_bg, 
					name_pos = self.m_name, 
					lv = self.m_nowLevel,
					ftDes = self.m_fightDes,
					ft = self.m_fight,
					lock = self.m_sprLock,
					bind = self.m_lblBind,
					collect = self.m_sprCollect
				}, self.m_info)
	if not self.m_info.lock then
		self.m_btnLock:setVisible(false)
	end
	if not self.m_info.collect then
		self.m_btnCollect:setVisible(false)
	end
	self.m_fight:setPositionX(self.m_fightDes:getPositionX()+self.m_fightDes:getContentSize().width+2)
	--属性条目
	self.datas = self.bagModel:getAllPros(info)
	self.maxEffect = self.bagModel:getMaxExtEffectByObj(info)
	self:refreshTableView()
end

function FTNewChangeCell:refreshTableView()
	self.m_tableView:reloadData()
end

function FTNewChangeCell:setButtonEnableByType(tpe, state)
	-- 设置按钮状态
	for i, v in ipairs(self.m_btns) do
		if v.type == tpe then
			local btn = self['m_btn'..v.color]
			if btn then
				btn:setEnabled(state)
			end
			break
		end
	end
end

function FTNewChangeCell:setButtonDisplay()
	--type = 升级/卸下/合成/更换/分解/重置
	--btn = {type = upgrade/dismount/compose/change/decompose/reset, color = red/green/yellow, title = '名字', isup=是否是升级, callback回调}
	local posConfigs = {
		{0},
		{-120, 120},
		{-170, 0, 170}
	}
	local posConfig = posConfigs[#self.m_btns]
	for i, v in ipairs(self.m_btns) do
		local btn = self['m_btn'..v.color]
		if btn then
			btn:setVisible(true)
			btn:setEnabled(true)
			btn:setPositionX(posConfig[i])
			btn.btnConfig = v
			CCCommonUtilsForLua:setButtonTitle(btn, v.title)
			if v.type == 'upgrade' then
				self.m_sprUp:setVisible(v.isup)
			end
		end
	end
end

function FTNewChangeCell:setLineVisible(visible)
	-- 显示线
	self.m_sprLine:setVisible(visible)
end

function FTNewChangeCell:checkPageState(  )
	-- 检查阵法页的状态
	if self.pageState == 1 then
		--9700221=该阵法正在使用中
		LuaController:flyHint("", "", getLang('9700221'))
		return false
	end
	return true
end

function FTNewChangeCell:onClickLock()
	-- 锁定
	local cmdManager = self.control:getCmdManager()
	local lock = tonumber(self.m_info.lock)
	lock = (lock+1)%2
	cmdManager:reqFormationTrainLock(self.m_info.uuid, lock)
end

function FTNewChangeCell:onClickCollect()
	--收藏
	local cmdManager = self.control:getCmdManager()
	local collect = tonumber(self.m_info.collect) or 0
	collect = (collect+1)%2
	cmdManager:reqFormationTrainCollect(self.m_info.uuid, collect)
end

function FTNewChangeCell:onClickDetail()
	-- 属性详情
	local view = Drequire('game.formationTrain.main.FTDetailProps'):create(self.m_info)
	PopupViewController:addPopupView(view)
end

HandleType.upgrade = function(self)
	--升级
	local FTNewLevelUp = Drequire('game.formationTrain.new.main.FTNewLevelUp')
	local view = FTNewLevelUp:create(self.m_info)
	PopupViewController:addPopupView(view)
end

HandleType.dismount = function(self)
	--卸下
	if not self:checkPageState() then
		return
	end
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDismount(self.m_info.uuid)
end

HandleType.compose = function(self)
	--合成
	local FTNewMergeView = Drequire('game.formationTrain.new.main.FTNewMergeView')
	local view = FTNewMergeView:create(self.m_info)
	PopupViewController:addPopupInView(view)
end

HandleType.begincompose = function(self)
	-- 开始合成
end

HandleType.selectcompose = function(self)
	-- 选择合成

end

HandleType.change = function(self)
	--更换
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainMount(self.m_info.uuid, self.m_page)
end

HandleType.decompose = function(self)
	--分解
	local group = self.m_info.baseConfig.group
	local name = FTIconBase:getFTName(group)
	--9711869=是否确定分解{0}？
	YesNoDialog:show(getLang('9711869', getLang(name)), function ( ... )
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainBreak(self.m_info.uuid)
	end)	
end

HandleType.reset = function(self)
	--重置
	local lv = tonumber(self.m_info.lv) or 1
	if lv<=1 then
		LuaController:flyHint("", "", getLang("52034851"))--52034851=未升级阵法重置后无法获得升级道具
		return
	end
	-- 重置  9711937=是否确定还原此阵法？还原将返还100%的阵法升级材料
	local dialog = YesNoDialog:call("showYesDialog", getLang('9711937'),false,cc.CallFunc:create(function() 
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainReset(self.m_info.uuid)
	end ), false)
end

function FTNewChangeCell:onClickButton(pSender)
	-- 点击按钮
	local btnConfig = pSender.btnConfig
	--type = 升级/卸下/合成/更换/分解/重置
	--type = upgrade/dismount/compose/change/decompose/reset
	local tpe = btnConfig.type
	local callback = HandleType[tpe]
	if callback then
		callback(self)
	end
	if btnConfig.callback then
		btnConfig.callback(self.m_info)
	end
end

function FTNewChangeCell:onLock( uuid )
	-- 锁定或上锁
	if not self.m_info then
		return
	end
	if uuid == self.m_info.uuid then
		FTIconBase:setFTLock(self.m_sprLock, self.m_info.lock)
	end
end

function FTNewChangeCell:onCollect(uuid)
	-- 收藏
	if not self.m_info then
		return
	end
	if uuid == self.m_info.uuid then
		FTIconBase:setFTCollect(self.m_sprCollect, self.m_info.collect)
	end
end

function FTNewChangeCell:onEnter()
	-- body
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
	gNotifierCenter:listen(Events.FormationTrainCollect, self.onCollect, self)--收藏
end

function FTNewChangeCell:onExit()
	-- body
	gNotifierCenter:ignoreScope(self)
end

return FTNewChangeCell
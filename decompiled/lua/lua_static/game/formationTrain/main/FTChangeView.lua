-- @Author: yanwei
-- @Date:   2020-01-08 16:12:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-21 17:22:52
--传承 或者 更换界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTChangeNode = Drequire('game.formationTrain.main.FTChangeNode')
local FTMergeDialog = Drequire('game.formationTrain.main.FTMergeDialog')
local FTChangeView = class('FTChangeView', function()
    return PopupBaseView:create()
end)
FTChangeView.__index = FTChangeView

local ViewType = {
	Change = 'change',--更换
	Merge = 'merge',--合成
}

local quality2AniName = {
	[2] = "green",
	[3] = "blue",
	[4] = "violet",
	[5] = "orange",
}

function FTChangeView:create( ftObj, tpe )
	local view = FTChangeView.new()
	Drequire("game.formationTrain.main.FTChangeView_ui"):create(view, 1)
	if view:initView(ftObj, tpe) then
		return view
	end
end

function FTChangeView:initView( ftObj, tpe )
	--适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeList, NODEPOS_X.CENTER)
	
	self.ftObj = ftObj --选择的阵法球
	self.viewType = tpe	
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.control.clickChangeItemPos = nil
	self.selectItemPos = nil --选中的列表中的位置
	self.selects = {} --筛选的条件

	self.ui.m_swapBtn:setVisible(false)
	self.selectPos = ftObj.baseConfig.position
	self.ui.m_btnDone:setEnabled(false)
	if tpe == ViewType.Change then
		--替换		
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDone, getLang('9711858'))--9711858=更换
		self.ui.m_probNode:setVisible(false)		
	elseif tpe == ViewType.Merge then
		--合成
		self.selects["wear_lock"] = self.selects["wear_lock"] or {}
		self.selects["wear_lock"][1] = true
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDone, getLang('9711838'))--9711838=合成
		local composeStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","formation_compose","k1")
		if string.isNilOrEmpty(composeStr) then
			self.ui.m_probNode:setVisible(false)			
		else
			self.composeProp = string.splitNSep(composeStr,"|;")
			for k,v in pairs(self.composeProp) do
				v[1] = tonumber(v[1])
				v[2] = tonumber(v[2])
			end
			self.ui.m_probNode:setVisible(true)
			self:calProbability()
		end
	end

	self.leftPro = FTChangeNode:create()
	self.ui.m_nodeLeft:addChild(self.leftPro)
	self.leftPro:refresh(ftObj)

	self.rightPro = FTChangeNode:create()
	self.rightPro:setVisible(false)
	self.rightPro:setPositionX(-20)
	self.rightPro:showArrow(true)
	self.ui.m_nodeRight:addChild(self.rightPro)
	self.ui.m_rightNone:setVisible(true)
	local group = self.viewType == ViewType.Merge and ftObj.baseConfig.group or nil
	self.allList = self.bagModel:getNotWornItems(self.selectPos,group)
	for _,cellData in ipairs(self.allList or {}) do
		for index,obj in ipairs(cellData) do
			if obj.uuid == ftObj.uuid then
				table.remove(cellData, index)
				break
			end
		end
	end
	-- self.dataList = self.allList
	self.dataList = self.bagModel:getFilterObjs(self.allList, self.selects)
	self:createTableView()
	self.resetCellBg = false
	self.m_tableView:reloadData()

	return true
end

function FTChangeView:resetView(  )
	-- 重置
	self.selectItemPos = nil --选中的列表中的位置
	self.control.clickChangeItemPos = nil
	self.rightPro:setVisible(false)
	self.ui.m_rightNone:setVisible(true)
	self.ui.m_swapBtn:setVisible(false)
	local group = self.viewType == ViewType.Merge and self.ftObj.baseConfig.group or nil
	self.allList = self.bagModel:getNotWornItems(self.selectPos,group)
	for _,cellData in ipairs(self.allList or {}) do
		for index,obj in ipairs(cellData) do
			if obj.uuid == self.ftObj.uuid then
				table.remove(cellData, index)
				break
			end
		end
	end
	self.dataList = self.bagModel:getFilterObjs(self.allList, self.selects)
	self.resetCellBg = false
	self.m_tableView:reloadData()
end

function FTChangeView:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTChangeView:cellSizeForTable( tab, idx )
	return 640, 150
end

function FTChangeView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if cell then
	else
		local FTListCell = Drequire('game.formationTrain.main.FTChangeCell')
		cell = FTListCell:create()
	end
	local info = self.dataList[idx+1]
	cell:refreshCell(info, idx)
	if self.resetCellBg then
		for _,v in ipairs(cell.items) do
			if v.dataPos.x == self.selectItemPos.x and v.dataPos.y == self.selectItemPos.y then
				-- v:setState(self.selectItemPos)
				v.m_light_bg:setVisible(true)
				break;
			end
		end
	end
	return cell
end

function FTChangeView:numberOfCellsInTableView( tab, idx )
	return #self.dataList
end

function FTChangeView:onFilter( selects )
	self.selects = selects
	self:resetView()
end

function FTChangeView:onClickDone(  )
	-- 点击中间绿按钮
	if self.viewType == ViewType.Merge then
		local ftRight = self.dataList[self.selectItemPos.x][self.selectItemPos.y]
		--判断锁定
		local lockL = tonumber(self.ftObj.lock)
		local lockR = tonumber(ftRight.lock)
		if lockL == 1 or lockR == 1 then
			--9711853=该阵法已锁定
			LuaController:flyHint("", "", getLang('9711853'))
			return
		end
		local dialog = FTMergeDialog:create(self.ftObj, ftRight, function ( ... )			
			self:reqCombItems()
		end)
		PopupViewController:addPopupView(dialog)			
	elseif self.viewType == ViewType.Change then
		--更换
		PopupViewController:call("goBackPopupView")
		
		local ftObj = self.dataList[self.selectItemPos.x][self.selectItemPos.y]
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainMount(ftObj.uuid, self.ftObj.page)
	end
end

function FTChangeView:onClickSelect(  )
	-- 筛选
	local FTFilterView = Drequire('game.formationTrain.bag.FTFilterView')
	local view = FTFilterView:create('Change', self.selects, function ( selects )
		self:onFilter(selects)
	end)
	PopupViewController:addPopupView(view)
end

function FTChangeView:onClickBreak(  )
	-- 分解
	if not self.selectItemPos then
		return
	end
	local obj = self.dataList[self.selectItemPos.x][self.selectItemPos.y]
	local group = obj.baseConfig.group
	local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
	local name = FTIconBase:getFTName(group)
	--9711869=是否确定分解{0}？
	YesNoDialog:show(getLang('9711869', getLang(name)), function ( ... )
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainBreak(obj.uuid)
	end)
end

function FTChangeView:onClickItem( dataPos)
	--选中某一个Item
	self.ui.m_btnDone:setEnabled(true)
	self.control.clickChangeItemPos = dataPos
	self.selectItemPos = dataPos
	local ftObj = self.dataList[dataPos.x][dataPos.y]
	local position = tonumber(ftObj.baseConfig.position)

	self.rightPro:refresh(ftObj)
	self.ui.m_rightNone:setVisible(false)
	if self.viewType == ViewType.Merge then
		self.ui.m_swapBtn:setVisible(true)
	end
	self:calProbability()
end

function FTChangeView:onBreak( goods, uuid )
	-- 分解完成
	self:resetView()
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTChangeView:onEnter(  )
	gNotifierCenter:listen(Events.FTChangeItemSelect, self.onClickItem, self) --选择某一个Item
	gNotifierCenter:listen(Events.FormationTrainBreak, self.onBreak, self)
	gNotifierCenter:listen(Events.FormationTrainMerge, self.onBeginMerge, self) --发起合成
end

function FTChangeView:onExit(  )
	gNotifierCenter:ignore(Events.FTChangeItemSelect, self.onClickItem, self)
	gNotifierCenter:ignore(Events.FormationTrainBreak, self.onBreak, self)
	gNotifierCenter:ignore(Events.FormationTrainMerge, self.onBeginMerge, self) --发起合成
end

--计算合成后随机属性的品质概率
function FTChangeView:calProbability( )
	if self.viewType ~= ViewType.Merge then
		return
	end
	if self.selectItemPos == nil then
		for i=2,5 do
			self.ui["m_progressLabel"..i]:setString("0%")
		end
		return
	end
	local left_quality = self.ftObj.baseConfig.quality
	local ftObj = self.dataList[self.selectItemPos.x][self.selectItemPos.y]
	local right_quality = ftObj.baseConfig.quality
	local totalScore = 0
	
	local start_index = math.min(atoi(left_quality),atoi(right_quality))
	local end_index = math.max(atoi(left_quality),atoi(right_quality))
	for k,v in pairs(self.composeProp) do
		if v[1] >= start_index and v[1] <= end_index then
			totalScore  = totalScore + atoi(v[2])			
		end
	end
	for k,v in ipairs(self.composeProp) do
		if v[1] >= start_index and v[1] <= end_index then
			local percent = v[2] / totalScore * 100			
			self.ui["m_progressLabel"..v[1]]:setString(string.format("%.2f%%",percent))
		else
			self.ui["m_progressLabel"..v[1]]:setString(string.format("%d%%",0))
		end
	end
end

function FTChangeView:reqCombItems()
	self.ui.m_btnDone:setEnabled(false)
	local cmdManager = self.control:getCmdManager()
	local ftRight = self.dataList[self.selectItemPos.x][self.selectItemPos.y]
	cmdManager:reqFormationTrainMerge(self.ftObj.uuid, ftRight.uuid)
end

function FTChangeView:onBeginMerge( data )
	self.ui.m_btnDone:setEnabled(true)
	if nil == data then
		return
	end
	local thirdObj = {basicId = data.third, thisEffect = data.thirdEffect, extraEffect = data.newEffect, lv = 1}
	local bagModel = self.control:getBagModel()
	bagModel:setBaseConfig(thirdObj)
	
	local ftRight = self.dataList[self.selectItemPos.x][self.selectItemPos.y]	
	self.ui.m_nodeBottom:stopAllActions()
	local func1 = cc.CallFunc:create(function (  )
		self:showCombAni()
	end)
	local delay = cc.DelayTime:create(0.5)
	local func2 = cc.CallFunc:create(function ()		
		local quality = thirdObj.baseConfig.quality
		self:showBoomAni(quality2AniName[atoi(quality)])
	end)

	local openSelectView = function ()
		local FTSelectView = Drequire('game.formationTrain.main.FTSelectView')
		local view = FTSelectView:create(self.ftObj, ftRight,data)
		PopupViewController:addPopupInView(view)
		self:call("closeSelf")
	end
	local func3 = cc.CallFunc:create(function ()
		local FTLuckDrawRewardView = Drequire('game.formationTrain.luck.FTLuckDrawRewardView')
		local view = FTLuckDrawRewardView:create( { thirdObj }, openSelectView, true )
		PopupViewController:addPopupView(view)
	end)
	local delay2 = cc.DelayTime:create(0.30)
	local seq = cc.Sequence:create(func1,delay,func2,delay2,func3)
	self.ui.m_nodeBottom:runAction(seq)		
end

function FTChangeView:showCombAni()
	--动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_formation_comb.atlas" 
	local skin_json = rootPath .. "sk_formation_comb.json"
	if not cc.FileUtils:getInstance():isFileExist(skin_file) 
		or not cc.FileUtils:getInstance():isFileExist(skin_json) then
			return
		end
	local function getAngleByPos(p1,p2)
		local x = p2.x - p1.x
		local y = p2.y - p1.y
		return math.atan2(y, x) * 180/math.pi
	end
	local function createAni(aniName,parentNode,stPos,edPos)
		if string.isNilOrEmpty(aniName) then
			return
		end
		parentNode:removeChildByTag(58)
		local spine = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if spine then
        	spine:setToSetupPose()
        	spine:setTag(58)
			spine:setAnimation(0, aniName, false)
			local rotation = getAngleByPos(stPos, edPos)
			spine:setRotation(rotation*-1)
			spine:setPosition(ccp(84,480))
            parentNode:addChild(spine)
        end
	end
	
	local left_quality = atoi(self.ftObj.baseConfig.quality)
	local ftObj = self.dataList[self.selectItemPos.x][self.selectItemPos.y]
	if ftObj then
		local right_quality = atoi(ftObj.baseConfig.quality)
		createAni(quality2AniName[left_quality],self.ui.m_nodeLeft,ccp(84,480),ccp(320,0))
		createAni(quality2AniName[right_quality],self.ui.m_nodeRight,ccp(84+320,480),ccp(320,0))
	end
end

function FTChangeView:showBoomAni(aniName)
	if string.isNilOrEmpty(aniName) then
		return
	end
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_formation_boom.atlas" 
	local skin_json = rootPath .. "sk_formation_boom.json"
	if not cc.FileUtils:getInstance():isFileExist(skin_file) 
	or not cc.FileUtils:getInstance():isFileExist(skin_json) then
		return
	end
	self.ui.m_nodeLeft:removeChildByTag(58)
	self.ui.m_nodeRight:removeChildByTag(58)	
	local spine = IFSkeletonAnimation:call("create", skin_json, skin_file)
	if spine then
		spine:setToSetupPose()
		spine:setTag(58)
		spine:setAnimation(0, aniName, false)				
		spine:setPosition(ccp(-30,160))
		self.ui.m_nodeRight:addChild(spine)
	end
end

function FTChangeView:onBtnSwap()
	if atoi(self.ftObj.page) ~= 0 then
		LuaController:flyHint("", "", getLang("9712312"))
		return
	end
	local oldFtObj = self.ftObj
	self.ftObj = self.rightPro.ftObj
	self.leftPro:refresh(self.ftObj)
	-- self.rightPro:refresh(oldFtObj)
	self:resetView()
	for xIdx,oneRaw in pairs(self.dataList) do
		for yIdx,v in pairs(oneRaw) do
			if oldFtObj.uuid == v.uuid then
				self.rightPro:refresh(oldFtObj)
				self.ui.m_swapBtn:setVisible(true)
				self.ui.m_rightNone:setVisible(false)
				self.selectItemPos = { x = xIdx, y = yIdx }
				self.resetCellBg = true
				self.m_tableView:reloadData()
				break
			end
		end
	end
end

return FTChangeView
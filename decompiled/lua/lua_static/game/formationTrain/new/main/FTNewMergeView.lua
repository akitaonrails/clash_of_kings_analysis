-- @Author: yanwei
-- @Date: 2020-11-27 16:36:21
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-22 09:28:00
-- 合成界面
local FTNewMergeView = class('FTNewMergeView', PopupBaseView)

function FTNewMergeView:create( ftObj )
	local view = FTNewMergeView.new()
	Drequire("game.formationTrain.new.main.FTNewMergeView_ui"):create(view, 1)
	if view:initView(ftObj) then
		return view
	end
end

function FTNewMergeView:initView( ftObj )
    --适配
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeList:getContentSize()
		self.ui.m_nodeList:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
    local FTNewMergeCell = Drequire('game.formationTrain.new.main.FTNewChangeCell')
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
    self.ftObj = ftObj
    self.control.clickChangeItemPos = nil
    self.secondObj = nil --第二个阵法球
    self.thirdObj = nil --第三个阵法球
    self.selects = {} --筛选的条件
    self.maxQuality = 2 --三个球最大品质
    --检查上一次
    local merge = self.bagModel:getLastMerge()
    self.m_lastMerge = merge
    if merge then
        self.ftObj = self.bagModel:getFtObjByUUID(merge.first)
        ftObj = self.ftObj
        self.secondObj = self.bagModel:getFtObjByUUID(merge.second)

    end
    self.selects["wear_lock"] = self.selects["wear_lock"] or {}
    self.selects["wear_lock"][1] = true
    local ftPos = ftObj.baseConfig.position
    local group = ftObj.baseConfig.group
    self.m_page = tonumber(ftObj.page)
    self.allList = self.bagModel:getNotWornItems(ftPos,group, ftObj.uuid)
    self.dataList = self.bagModel:getFilterObjs(self.allList, self.selects)
    --三个Item
    self.m_mergeItem1 = FTNewMergeCell:create(self.m_page)
    self.m_mergeItem1:refreshCell(self.ftObj, -1)
    self.m_mergeItem2 = FTNewMergeCell:create(self.m_page, {
        {type = 'decompose', color = 'red', title = getLang('190007')},
        {type = 'begincompose', color = 'green', title = getLang('9711838'), callback = function(ftObj) self:onClickMerge(ftObj) end},
    })
    self.m_mergeItem2:refreshCell(self.secondObj, nil)
    self.m_mergeItem3 = FTNewMergeCell:create(self.m_page)
    self.m_mergeItem3:setVisible(false)
    for i = 1, 3 do
        self.ui['m_cell'..i]:addChild(self['m_mergeItem'..i])
    end
    --进度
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
    --tableView
    self:createTableView()
    self.m_tableView:reloadData()
    if merge then
        self:onBeginMerge(merge)
    end
    self.ui.m_lblLastMerge:setVisible(merge ~= nil)
    --52034883=上一次阵法合成后未选择，请先完成选择再进行阵法合成
    self.ui.m_lblLastMerge:setString(getLang('52034883'))
    self:checkListNull()
	return true
end

function FTNewMergeView:refreshView()
    if self.composeProp then
        self:calProbability()
    end
    local ftPos = self.ftObj.baseConfig.position
    local group = self.ftObj.baseConfig.group
    self.allList = self.bagModel:getNotWornItems(ftPos,group, self.ftObj.uuid)
    self.dataList = self.bagModel:getFilterObjs(self.allList, self.selects)
    self.m_tableView:reloadData()
    self:checkListNull()
end

function FTNewMergeView:resetView(ftObj)
    self.ftObj = ftObj
    self.secondObj = nil --第二个阵法球
    self.thirdObj = nil --第三个阵法球
    local ftPos = ftObj.baseConfig.position
    local group = ftObj.baseConfig.group
    self.m_page = tonumber(ftObj.page)
    self.allList = self.bagModel:getNotWornItems(ftPos,group, ftObj.uuid)
    self.dataList = self.bagModel:getFilterObjs(self.allList, self.selects)
    self.m_mergeItem1:refreshCell(self.ftObj, -1)
    self.m_mergeItem1:refreshBtns(nil)

    self.m_mergeItem2:refreshCell(self.secondObj, -1)
    self.m_mergeItem2:refreshBtns({
        {type = 'decompose', color = 'red', title = getLang('190007')},
        {type = 'begincompose', color = 'green', title = getLang('9711838'), callback = function(ftObj) self:onClickMerge(ftObj) end},
    })

    self.m_mergeItem3:refreshCell(self.thirdObj, -1)
    self.m_mergeItem3:setVisible(false)

    if self.composeProp then
        self:calProbability()
    end

    self.ui.m_nodeSelect:setVisible(true)
    self.m_tableView:reloadData()
    self:checkListNull()
    self.ui.m_lblLastMerge:setVisible(false)

    local returnBtn = UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
    returnBtn:setVisible(true)
end

function FTNewMergeView:checkListNull()
    if #self.dataList <= 0 then
        if not self.m_nodeListNull then
            self.m_nodeListNull = Drequire('game.formationTrain.new.main.FTNewJumpCell'):create()
            self.ui.m_nodeList:addChild(self.m_nodeListNull)
            local size = self.ui.m_nodeList:getContentSize()
            self.m_nodeListNull:setPosition(cc.p(size.width/2, size.height))
        end
        self.m_nodeListNull:setVisible(true)
    else
        if self.m_nodeListNull then
            self.m_nodeListNull:setVisible(false)
        end
    end
end

function FTNewMergeView:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTNewMergeView:cellSizeForTable( tab, idx )
	return 640, 150
end

function FTNewMergeView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if cell then
	else
		local FTListCell = Drequire('game.formationTrain.new.main.FTNewMergeSelectCell')
		cell = FTListCell:create()
	end
	local info = self.dataList[idx+1]
	cell:refreshCell(info, idx)
	return cell
end

function FTNewMergeView:numberOfCellsInTableView( tab, idx )
	return #self.dataList
end

--计算合成后随机属性的品质概率
function FTNewMergeView:calProbability( )
    local setPercent = function(i, percent)
        i = i-1
        self.ui['m_lblPgb'..i]:setString(string.format("%.2f%%",percent))
        self.ui['m_sprPgb'..i]:setScaleX(percent/100)

    end
	if self.secondObj == nil then
		for i=2,5 do
            setPercent(i, 0)
		end
		return
	end
	local left_quality = self.ftObj.baseConfig.quality
	local ftObj = self.secondObj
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
            setPercent(v[1], percent)
		else
            setPercent(v[1], 0)
		end
	end
end

function FTNewMergeView:checkMaxQuality()
    -- 选出最大品质的阵法球
    local ftSecond = self.secondObj
    local ftObjs = {self.ftObj, ftSecond, self.thirdObj}
    for i=1,3 do
		local quality = tonumber(ftObjs[i].baseConfig.quality)
		if quality>self.maxQuality then
			self.maxQuality = quality
		end
	end
end

function FTNewMergeView:onClickFAQ(  )
	FaqHelper:call("showSingleFAQ", "45301")
end

function FTNewMergeView:onClickFilter()
    -- 筛选
    local FTNewFilterView = Drequire('game.formationTrain.new.bag.FTNewFilterView')
	local view = FTNewFilterView:create('Merge', self.selects, function(selects)
		self.selects = selects
		self.dataList = self.bagModel:getFilterObjs(self.allList, self.selects)
        self.m_tableView:reloadData()
        self:checkListNull()
	end)
	PopupViewController:addPopupView(view)
end

function FTNewMergeView:onClickItem( dataPos)
	--选中某一个Item
	self.control.clickChangeItemPos = dataPos
    local ftObj = self.dataList[dataPos.x][dataPos.y]
    self.secondObj = ftObj
	local position = tonumber(ftObj.baseConfig.position)

	self.m_mergeItem2:refreshCell(ftObj, i)
	self:calProbability()
end

function FTNewMergeView:onClickMerge(ftObj)
    -- 点击合成
    local ftRight = self.secondObj
    --判断锁定
    local lockL = tonumber(self.ftObj.lock)
    local lockR = tonumber(ftRight.lock)
    if lockL == 1 or lockR == 1 then
        --9711853=该阵法已锁定
        LuaController:flyHint("", "", getLang('9711853'))
        return
    end
    local canMergeL = self.control:canMerge(self.ftObj.page)
    local canMergeR = self.control:canMerge(ftRight.page)
    if not canMergeL or not canMergeR then
        return
    end

    local FTMergeDialog = Drequire('game.formationTrain.new.main.FTNewMergeDialog')
    local dialog = FTMergeDialog:create(self.ftObj, ftRight, function ( ... )			
        local cmdManager = self.control:getCmdManager()
	    cmdManager:reqFormationTrainMerge(self.ftObj.uuid, ftRight.uuid)
    end)
    PopupViewController:addPopupView(dialog)
end

function FTNewMergeView:onSelectMerge(ftObj, idx)
    -- 选择合成的阵法
	local quality = tonumber(ftObj.baseConfig.quality)
	if quality<self.maxQuality then
		--选择品质弱的给个提醒
		local dialog = getLang('9712316')--9712316=此阵法品质非最高品质，是否确认选择？
		local dialogView = YesNoDialog:call("showYesDialog", dialog,false,cc.CallFunc:create(function() 
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainChoose(idx)
		end ), false)
	else
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainChoose(idx)
	end
end

function FTNewMergeView:onBreak( goods, uuid )
    -- 分解完成
    if not self.secondObj then
        return
    end
    local ftObj = self.secondObj
    if ftObj.uuid ~= uuid then
        return
    end
    self.control.clickChangeItemPos = nil
    self.secondObj = nil
    self.m_mergeItem2:refreshCell(nil, -1)
    self:refreshView()
    
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTNewMergeView:onBeginMerge( data )
	if nil == data then
		return
    end
    UIComponent:call("hideReturnBtn")
    local thirdObj = {basicId = data.third, thisEffect = data.thirdEffect, extraEffect = data.newEffect, lv = 1}
    if self.ftObj.bind == '1' or self.secondObj.bind == '1' then
        thirdObj.bind = '1'
    end
	local bagModel = self.control:getBagModel()
    bagModel:setBaseConfig(thirdObj)
    self.thirdObj = thirdObj
    self:checkMaxQuality()

    self.ui.m_nodeSelect:setVisible(false)
    self.m_mergeItem3:setVisible(true)
    self.m_mergeItem1:refreshBtns({
        {type = 'selectcompose', color = 'green', title = getLang('4250101'), callback = function(ftObj) self:onSelectMerge(ftObj, 1) end},
    })
    self.m_mergeItem2:refreshBtns({
        {type = 'selectcompose', color = 'green', title = getLang('4250101'), callback = function(ftObj) self:onSelectMerge(ftObj, 2) end},
    })
    self.m_mergeItem3:refreshBtns({
        {type = 'selectcompose', color = 'green', title = getLang('4250101'), callback = function(ftObj) self:onSelectMerge(ftObj, 3) end},
    })
    self.m_mergeItem3:refreshCell(thirdObj, -1)
    self.m_mergeItem3:showNewFT(true)
end

function FTNewMergeView:onChooseFT( data )
    -- 收到选择
    local secondObj = self.secondObj
    local curFtObj = self.bagModel:chooseFtObj(self.ftObj, secondObj, data.ball)
    
    -- PopupViewController:call("goBackPopupView")
    self:resetView(curFtObj)
end

function FTNewMergeView:onEnter(  )
	gNotifierCenter:listen(Events.FTChangeItemSelect, self.onClickItem, self) --选择某一个Item
	gNotifierCenter:listen(Events.FormationTrainBreak, self.onBreak, self)
    gNotifierCenter:listen(Events.FormationTrainMerge, self.onBeginMerge, self) --发起合成
    gNotifierCenter:listen(Events.FormationTrainChoose, self.onChooseFT, self) --选择合成
    if self.m_lastMerge then
        UIComponent:call("hideReturnBtn")
    end
end

function FTNewMergeView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return FTNewMergeView
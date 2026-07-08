-- @Author: yanwei
-- @Date:   2020-06-28 15:37:44
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-08 12:14:35
-- 自动分解
local GroupName = {
	[1] = '9712276',
	[2] = '9712277',
	[3] = '9712278',
	[4] = '9712279',
	[5] = '164443',
	[6] = '164444',
	[7] = '164445',
	[8] = '164446'
}
local Group = {1,2,3,4}
local GroupSize = #Group
local Quality = {2,3,4,5} --属性颜色
local QualityObj = {2,3,4,5} --阵法球颜色
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAutoBreakView = class('FTAutoBreakView', PopupBaseView)
function FTAutoBreakView:create( callBack, selects )
	local view = FTAutoBreakView.new()
	Drequire("game.formationTrain.bag.FTAutoBreakView_ui"):create(view, 1)
	if view:initView(callBack, selects) then
		return view
	end
end

function FTAutoBreakView:initView(callBack, selects)
	self:registerTouchFuncs()
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.bagModel = self.control:getBagModel()
	self.m_callBack = callBack

	self.m_originData = self.configModel:getFTAutoBreak()
	self.m_data = {} --tableview的数据
	self.m_titleStates = {} --标题的状态
	self.m_selects = selects or {} --选择的结果
	self.selectIndex = Group[1] --选择的兵种
    self.selectIndex2 = Quality[1] --选择的品质

    self.m_sprTbl = {group = {}, quality = {}}

	for i=1,GroupSize do
        local name = table.concat({'m_btnLbl', i}, '')
        self.ui[name]:setString(getLang(GroupName[i]))
        name = table.concat({'m_btnSpr', i}, '')
        table.insert(self.m_sprTbl.group, name)

        local group = Group[i]
        self.m_titleStates[group] = {}
        self.m_selects[group] = self.m_selects[group] or {}
        for k = 1, #QualityObj do
            local qualityObj = QualityObj[k]
            self.m_selects[group][qualityObj] = self.m_selects[group][qualityObj] or {}
            self.m_titleStates[group][qualityObj] = {}
            for j = 1, #Quality do
                local quality = Quality[j]
                self.m_titleStates[group][qualityObj][quality] = {
                    tpe = 0,
                    quality = quality, 
                    name = getLang('9712329',getLang(FTIconBase:getColorsDialogByQuality(quality))),--9712329={0}品质属性
                    open = 0,
                    select = 0,
                }
            end
        end
    end

    for i = 1, #QualityObj do
        local quality = QualityObj[i]
        local name = table.concat({'m_lbl', quality}, '')
        self.ui[name]:setString(getLang(FTIconBase:getColorsDialogByQuality(quality)))
        name = table.concat({'m_sprBg', quality}, '')
        table.insert(self.m_sprTbl.quality, name)
    end


    self.m_pTableView = self:createTableView()
    self:updateTabData()
	return true
end

function FTAutoBreakView:createTableView(  )
	local parent = self.ui.m_nodeList
	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTAutoBreakView:reloadData( tv )
	-- 刷新tableview
	local originOffset = tv:getContentOffset()
	local originMinOffSet = tv:minContainerOffset()
    tv:reloadData()
    if originOffset then 
        local maxOffset = tv:maxContainerOffset()
        local minOffset = tv:minContainerOffset()
        local h = minOffset.y-originMinOffSet.y
        originOffset.y = originOffset.y+h
        
        if originOffset.x > maxOffset.x then originOffset.x = maxOffset.x end
        if originOffset.y > maxOffset.y then originOffset.y = maxOffset.y end
        if originOffset.x < minOffset.x then originOffset.x = minOffset.x end
        if originOffset.y < minOffset.y then originOffset.y = minOffset.y end
        
        tv:setContentOffset(originOffset) 
    end
end

function FTAutoBreakView:updateTabData(  )
    for i=1,GroupSize do
        local sprName = table.concat({'m_btnSpr', i}, '')
        local lblName = table.concat({'m_btnLbl', i}, '')
        if self.selectIndex == i then
            --选中
            self.ui[sprName]:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn2.png"))
            self.ui[lblName]:setColor(cc.c3b(167, 219, 245))
        else
            self.ui[sprName]:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn1.png"))
            self.ui[lblName]:setColor(cc.c3b(126, 138, 144))
        end
    end
    for i = 1,#Quality do
        local quality = Quality[i]
        local sprName = table.concat({'m_sprBg', quality}, '')
        local lblName = table.concat({'m_lbl', quality}, '')
        if self.selectIndex2 == quality then
            --选中
            self.ui[sprName]:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn2.png"))
            self.ui[lblName]:setColor(cc.c3b(167, 219, 245))
        else
            self.ui[sprName]:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn1.png"))
            self.ui[lblName]:setColor(cc.c3b(126, 138, 144))
        end
    end

    self.m_data = {}
    local originData = self.m_originData[self.selectIndex]
    for i = 1, #Quality do
    	local quality = Quality[i]
    	local qData = originData[quality]
    	--标题
    	local titleData = self.m_titleStates[self.selectIndex][self.selectIndex2][quality]
    	self.m_data[#self.m_data+1] = titleData
        if self.m_selects[self.selectIndex][self.selectIndex2][quality] == 1 then
            titleData.select = 1
        end
    	--内容
    	for i,v in ipairs(qData) do
    		if titleData.open == 1 then
    			self.m_data[#self.m_data+1] = v
    		end
    	end
    end
    self:reloadData(self.m_pTableView)
end
function FTAutoBreakView:checkSelectAll(  )
	--检查全选
	local originData = self.m_originData[self.selectIndex]
	for i = 1, #Quality do
    	local quality = Quality[i]
    	local qData = originData[quality]
    	--标题
    	local titleData = self.m_titleStates[self.selectIndex][quality]
    	local isAll = 1
    	for i,v in ipairs(qData) do
    		if v.select ~= 1 then
    			isAll = 0
    			break
    		end
    	end
    	if isAll ~= titleData.select then
    		titleData.select = isAll
    		--发消息
    		gNotifierCenter:trigger(Events.FTAutoBreakRefreshTitle)
    	end
    end
end

function FTAutoBreakView:cellSizeForTable( tab, idx )
	return  540, 60
end

function FTAutoBreakView:tableCellAtIndex( tab, idx )
	-- body
	local dataIdx = idx+1
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.formationTrain.bag.FTAutoBreakCell'):create()
	end
	cell:refreshCell(self.m_data[dataIdx], idx, self.m_selects[self.selectIndex][self.selectIndex2])
	return cell
end

function FTAutoBreakView:numberOfCellsInTableView( tab )
	-- body
	return #self.m_data
end

function FTAutoBreakView:onTouchBegan(x, y)
	self._clickTempNum = 0
    self._clickTempQua = 0
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    else
    	for i=1,GroupSize do
            local name = self.m_sprTbl.group[i]
            if isTouchInside(self.ui[name],x,y) then
                self._clickTempNum = i
                return true
            end
        end
        for i=1,#QualityObj do
            local quality = QualityObj[i]
            local name = self.m_sprTbl.quality[i]
            if isTouchInside(self.ui[name],x,y) then
                self._clickTempQua = quality
                return true
            end
        end
    end

    return false
end

function FTAutoBreakView:onTouchMoved(x, y)

end

function FTAutoBreakView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    elseif self._clickTempNum ~= 0 then
        for i=1,GroupSize do
            local name = self.m_sprTbl.group[i]
            if isTouchInside(self.ui[name],x,y) and self._clickTempNum == i then
                if self.selectIndex ~= i then
                    self.selectIndex = i
                    self:updateTabData()
                    break
                end
            end
        end
    elseif self._clickTempQua ~= 0 then
        for i=1,#QualityObj do
            local quality = QualityObj[i]
            local name = self.m_sprTbl.quality[i]
            if isTouchInside(self.ui[name],x,y) and self._clickTempQua == quality then
                if self.selectIndex2 ~= quality then
                    self.selectIndex2 = quality
                    self:updateTabData()
                    break
                end
            end
        end
    end
end

function FTAutoBreakView:onClickOK(  )
	self:call("closeSelf")
	if self.m_callBack then
		self.m_callBack(self.m_selects)
	end
end

function FTAutoBreakView:onSelectOpen( quality )
	-- 折叠
	local titleData = self.m_titleStates[self.selectIndex][self.selectIndex2][quality]
	titleData.open = (titleData.open+1)%2
	self:updateTabData()
end

function FTAutoBreakView:onSelectAll( quality, tpe )
	-- 全选
	if tpe == 0 then
		local titleData = self.m_titleStates[self.selectIndex][quality]
		titleData.select = (titleData.select+1)%2
		local originData = self.m_originData[self.selectIndex]
		local qData = originData[quality]
		for i,v in pairs(qData) do
			v.select = titleData.select
		end
		self:updateTabData()
	end
end

function FTAutoBreakView:onClickBtn( sender )
    local tag = tonumber(sender:getTag())

end

function FTAutoBreakView:onEnter(  )
	gNotifierCenter:listen(Events.FTAutoBreakSelectOpen, self.onSelectOpen, self)
end

function FTAutoBreakView:onExit(  )
	gNotifierCenter:ignore(Events.FTAutoBreakSelectOpen, self.onSelectOpen, self)
end

return FTAutoBreakView
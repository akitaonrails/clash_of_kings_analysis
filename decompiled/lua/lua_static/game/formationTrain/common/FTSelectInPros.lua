-- @Author: yanwei
-- @Date: 2021-08-17 10:18:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-17 10:18:39
-- 阵法锦盒属性选择
local Utils = Drequire("game.formationTrain.utils.Utils")
local FTSelectInPros = class('FTSelectInPros', PopupBaseView)

function FTSelectInPros:create(basicId, itemId)
    local view = FTSelectInPros.new()
	Drequire("game.formationTrain.common.FTSelectInPros_ui"):create(view, 1)
	if view:initView(basicId, itemId) then
		return view
	end
end

function FTSelectInPros:initView(basicId, itemId)
    registerTouchHandler(self)
    self.control = FormationTrainCtr:getInstance()
    self.configModel = self.control:getConfigModel()
    self.bagModel = self.control:getBagModel()
    self.m_baseConfig = self.configModel:getFTBasicConfigById(basicId)
    self.m_basicId = basicId
    self.m_itemId = itemId
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if not tinfo then
        return false
    end
    self.m_nums = tonumber(tinfo:getProperty('para2')) or 4 -- 属性条目
    local maxNum = self.configModel:getFTMaxRandomNumByQuality(self.m_baseConfig.quality)
    self.m_nums = math.min(self.m_nums, maxNum)

    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
    self.configModel = self.control:getConfigModel()

    self.effectList = self.bagModel:getRandomEffects(basicId, self.m_baseConfig.quality)

    self.m_tableView = Utils.createTableView({parent = self.ui.m_listNode, owner = self})

    self.selects = {} -- 选中的属性 格式{{randomId},{},{},{}}
    self.opens = {1,1,1,1} -- 是否展开
    self:updateView()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("confirm"))
    self.ui.m_okButton:setEnabled(false)
    self.ui.m_titleLabel:setString(getLang("175200"))
    self.ui.m_desLabel:setString(getLang('52145776')) --52145776=您可以制定一个您需要的阵法作为您的奖励
    local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
    FTIconBase:setFTNamePos(self.ui.m_numLabel, self.m_baseConfig)
    self.ui.m_numLabel:setString(getLang('350039', ':'..self.ui.m_numLabel:getString())) --350039=已选择{0}
    return true
end

function FTSelectInPros:initData()
    self.m_data = {}
    for i = 1, self.m_nums do
        local titleData = {title = true, group = i, dialog = getLang('52145777', i)}-- 52145777=请选择第{0}条属性内容
        table.insert(self.m_data, titleData)
        for k,v in ipairs(self.effectList) do
            if self.opens[i] == 1 then
                local contentData = {data = v, group = i}
                table.insert(self.m_data, contentData)
            end
            if self.selects[i] and self.selects[i][1] == v.random.id then
                -- 标题选中
                titleData.data = v
            end
        end
    end
end

function FTSelectInPros:updateView()
    self:initData()
    Utils.reloadData(self.m_tableView)
end

function FTSelectInPros:cellSizeForTable( tab, idx )
	return 560, 90
end

function FTSelectInPros:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if not cell then
		local FTListCell = Drequire('game.formationTrain.common.FTSelectInProsCell')
		cell = FTListCell:create()
	end
	local info = self.m_data[idx+1]
	cell:refreshCell(info, idx, self.selects, self.opens)
	return cell
end

function FTSelectInPros:numberOfCellsInTableView( tab, idx )
	return #self.m_data
end

function FTSelectInPros:onTouchMoved(x, y)
    
end

function FTSelectInPros:onTouchBegan(x, y)
	self.startPoint = ccp(x, y)
	return true
end

function FTSelectInPros:onTouchEnded(x, y)
	if ccpDistance(self.startPoint, ccp(x, y)) > 30 then return end

	if not isTouchInside(self.ui.m_clickArea, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTSelectInPros:onOkButtonClick()
    if self:getSelectNum()<self.m_nums then
        --
        return
    end
    local rewardIds = {self.m_basicId}
    for i,v in ipairs(self.selects) do
        table.insert(rewardIds, v[1])
    end
    rewardIds = table.concat(rewardIds, ';')
	ToolController:call("useTool", tonumber(self.m_itemId), 1, true, false, rewardIds)
end

function FTSelectInPros:doClose()
    self:call('closeSelf')
end

function FTSelectInPros:getSelectNum()
    local num = 0
    for k,v in pairs(self.selects) do
        num = num+1
    end
    return num
end

function FTSelectInPros:onSelect()
    -- 选择
    self.ui.m_okButton:setEnabled(self:getSelectNum()>=self.m_nums)
    self:updateView()
end

function FTSelectInPros:onEnter()
    gNotifierCenter:listen(Events.FTSelectInProsOpen, self.updateView, self)
    gNotifierCenter:listen(Events.FTSelectInProsSelect, self.onSelect, self)
    registerScriptObserver(self, self.doClose, MSG_REFREASH_TOOL_DATA)
end

function FTSelectInPros:onExit()
    gNotifierCenter:ignoreScope(self)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end

return FTSelectInPros
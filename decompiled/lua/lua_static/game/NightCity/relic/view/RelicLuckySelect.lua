-- @Author: yanwei
-- @Date: 2022-03-15 18:37:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-15 18:37:32
-- 抽奖积分宝箱选择
local RelicLuckySelect = class('RelicLuckySelect', PopupBaseView)
local RelicLuckySelectCell = class('RelicLuckySelectCell', cc.TableViewCell)
local RelicProsCell = class('RelicProsCell', cc.Node)
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local Utils = Drequire('game.formationTrain.utils.Utils')

function RelicLuckySelect:create()
    local view = RelicLuckySelect.new()
    utils.getExtendClass( "Template_ui" ):create(view,"RelicLuckySelect.ccbi",1,nil,true,
        {'onClickButton'})
    if view:initView() then
        return view
    end
end

function RelicLuckySelect:initView()
    registerTouchHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()
    self.m_maxScore = self.configModel:getDataConfigByKey('k5') -- 最大分数
    self.m_luckInfo = self.relicModel:getRelicLuckInfo()
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    self.m_relicIdx = 1
    self:updateView()
    self.ui.m_labelTitle:setString(getLang('52376387'))--52376387=请选择1个心怡的珍宝
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang('52376388'))
    self.ui.m_btn:setEnabled(tonumber(self.m_luckInfo.luckNum)>=tonumber(self.m_maxScore))
    return true
end

function RelicLuckySelect:updateView()
    self.m_dataList = self.relicModel:getLuckySelectList()
    self.m_tableView:reloadData()

    self:refreshPros()
end

function RelicLuckySelect:refreshPros()
    -- 刷新属性
    self.ui.m_nodePros:removeAllChildren()
    local info = self.m_dataList[self.m_relicIdx]
    local height = 0
    local space = 4
    -- title
    local cell = RelicProsCell:create({dialog = info.baseConfig.name, value = '', font = 20})
    self.ui.m_nodePros:addChild(cell)
    cell:setPositionY(height)
    height = height - cell:getSelfContent().height - space*2
    -- effect
    local levelConfig = info.levelConfig
    local effects = self.relicModel:dealEffect(levelConfig.effectId, levelConfig.value)
    for i,v in ipairs(effects) do
        local cfg = v.cfg
        local value = DataController.LuaEffectController:getEffectFormatStr(cfg.effect, v.value)
        cell = RelicProsCell:create({dialog = cfg.desc, value = value})
        self.ui.m_nodePros:addChild(cell)
        cell:setPositionY(height)
        height = height - cell:getSelfContent().height - space
    end
end

function RelicLuckySelect:cellSizeForTable(tab, idx)
    -- body
    return 120, 120
end

function RelicLuckySelect:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = RelicLuckySelectCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx, self.m_relicIdx)

    return cell
end

function RelicLuckySelect:numberOfCellsInTableView(tab)
    return #self.m_dataList
end

function RelicLuckySelect:tableCellTouched(tab, cell)
    cell:onClickCell()
end

function RelicLuckySelect:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_touchNode, x, y) then
        return false
    end
    return true
end

function RelicLuckySelect:onTouchMoved(x, y)
end

function RelicLuckySelect:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_touchNode, x, y) then
        self:onClickClose()
    end
end

function RelicLuckySelect:onClickCell(relicIdx)
    -- 点击cell
    self.m_relicIdx = relicIdx
    self:updateView()
end

function RelicLuckySelect:onClickButton()
    -- 确定
    if self.m_relicIdx<1 then
        LuaController:flyHint("", "", getLang('350038'))-- 350038=未选择
        return
    end
    local cmdManager = self.control:getCmdManager()
    local info = self.m_dataList[self.m_relicIdx]
    cmdManager:reqExchangeRelic(info.relicId)
    self:onClickClose()
end

function RelicLuckySelect:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function RelicLuckySelect:onEnter()
    gNotifierCenter:listen(Events.RelicScoreSelect, self.onClickCell, self)
end

function RelicLuckySelect:onExit()
    gNotifierCenter:ignore(Events.RelicScoreSelect, self.onClickCell, self)
end



--------------DungeonSoldierCell-------------

function RelicLuckySelectCell:create()
    local cell = RelicLuckySelectCell.new()
    CCBLoadFile('RelicLuckySelectCell', cell)
    cell:initCell()
    return cell
end

function RelicLuckySelectCell:initCell()
    self.control = RelicController:getInstance()
    self.configModel = self.control:getConfigModel()
end


function RelicLuckySelectCell:refreshCell(info, idx, selectId)
    -- body
    self.m_info = info
    self.m_selectId = selectId
    self.m_idx = idx
    self.m_nodeSel:setVisible(self.m_idx+1  == selectId)
    local relicId = info.relicId
    if relicId then
        local baseConfig = self.configModel:getRelicById(relicId)
        --未获得
        RelicBase:setRelicBaseUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon
        }, baseConfig)
    end
end

function RelicLuckySelectCell:onClickCell()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    gNotifierCenter:trigger(Events.RelicScoreSelect, self.m_idx+1)
end

----------RelicProsCell----------
function RelicProsCell:create(params)
    local cell = RelicProsCell.new()
    cell:initCell(params)
    return cell
end

function RelicProsCell:initCell(params)
    local lbl = cc.Label:create()
    lbl:setAnchorPoint(cc.p(0, 1))
    lbl:setDimensions(500, 0)
    local font = params.font or 18
    lbl:setSystemFontSize(font)
    local dialog = getLang(params.dialog)
    if params.value then
        dialog = dialog..params.value
    end
    lbl:setString(dialog)
    self:addChild(lbl)
    self.m_lbl = lbl
end

function RelicProsCell:getSelfContent()
    return self.m_lbl:getContentSize()
end

return RelicLuckySelect
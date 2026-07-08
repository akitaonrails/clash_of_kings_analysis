-- @Author: yanwei
-- @Date: 2022-03-18 12:08:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-18 12:08:51
-- 更换圣器
local RelicUseChange = class('RelicUseChange', PopupBaseView)
local RelicUseChangeItem = class('RelicUseChangeItem', cc.Node)
local RelicProsCell = class('RelicProsCell', cc.Node)
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local Utils = Drequire('game.formationTrain.utils.Utils')

function RelicUseChange:create(bInfo, index)
    local view = RelicUseChange.new()
    utils.getExtendClass( "Template_ui" ):create(view,"RelicUseChange.ccbi",1,nil,true,
        {'onClickClose', 'onClickPut', 'onClickGo'})
    if view:initView(bInfo, index) then
        return view
    end
end

function RelicUseChange:initView(bInfo, index)
    registerTouchHandler(self)
    self.m_bInfo = bInfo --建筑信息
    self.m_index = index --解锁下标
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()
    self.m_relicId = nil --选择的圣器
    self.m_tv = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
    self.m_sv = Utils.createScrollView(self.ui.m_nodeList2)
    self:updateView()
    self.ui.m_titleLabel:setString(getLang('52376407')) --52376407=选择放入珍宝
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPut, getLang('52376408')) --52376408=放入
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang('52376409')) --52376409=前往升星
    return true
end

function RelicUseChange:updateView()
    self.m_dataList = self.relicModel:getUseRelicList(self.m_bInfo.relics)
    Utils.reloadData(self.m_tv.m_tableView)
    self:updatePros()
    --button
    local sel = not not self.m_relicId
    self.ui.m_btnPut:setEnabled(sel)
    self.ui.m_btnGo:setEnabled(sel)
end

function RelicUseChange:updatePros()
    -- 属性
    self.m_sv:getContainer():removeAllChildren()
    if string.isNilOrEmpty(self.m_relicId) then
        return
    end
    local relicObj = self.relicModel:getRelicById(self.m_relicId)
    local root = cc.Node:create()
    local height = 0
    local space = 4
    --name
    local cell = RelicProsCell:create({dialog = relicObj.baseConfig.name, value = '', font = 22})
    root:addChild(cell)
    cell:setPositionY(height)
    height = height - cell:getSelfContent().height - space*3
    -- star 52376399=当前等级：
    cell = RelicProsCell:create({dialog = '52376399', value = '', font = 22})
    root:addChild(cell)
    cell:setPositionY(height)
    local starNode = cc.Node:create()
    starNode:setScale(0.6)
    RelicBase:setRelicStar({node = starNode, align = 'left'}, relicObj.level)
    cell:addStar(starNode)
    height = height - cell:getSelfContent().height - space*3
    -- title 52376400=属性
    cell = RelicProsCell:create({dialog = '52376400', value = '', font = 22})
    root:addChild(cell)
    cell:setPositionY(height)
    height = height - cell:getSelfContent().height - space*3

    -- effect
    local levelConfig = self.configModel:getRelicLevelByIdLevel(relicObj.relicId, relicObj.level)
    local effects = self.relicModel:dealEffect(levelConfig.effectId, levelConfig.value)
    for i,v in ipairs(effects) do
        local cfg = v.cfg
        local value = DataController.LuaEffectController:getEffectFormatStr(cfg.effect, v.value)
        cell = RelicProsCell:create({dialog = cfg.desc, value = value, color = cc.c3b(86,250,59)})
        root:addChild(cell)
        cell:setPositionY(height)
        height = height - cell:getSelfContent().height - space
    end
    self.m_sv:addChild(root)
    root:setPositionY(-height)
    local viewSize = self.m_sv:getViewSize()
    local contentSize = cc.size(viewSize.width, -height)
    self.m_sv:setContentSize(contentSize)
    Utils.reloadScrollView(self.m_sv)
end

function RelicUseChange:gridAtIndex(tab, idx)
    if idx >= #self.m_dataList then
		return nil
	end
    local dataIdx = idx+1
    local cell = tab:dequeueGrid()
	if not cell then
		cell = RelicUseChangeItem:create()
	end
	cell:refreshItem(self.m_dataList[dataIdx], idx, self.m_relicId);
	return cell
end

function RelicUseChange:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_dataList / 4)
end

function RelicUseChange:numberOfGridsInCell(tab)
    return 4
end

function RelicUseChange:gridSizeForTable(tab, idx)
    return 125, 120
end

function RelicUseChange:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function RelicUseChange:onClickPut()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 放入
    if string.isNilOrEmpty(self.m_relicId) then
        return
    end
    local function put()
        local cmdManage = self.control:getCmdManager()
        cmdManage:reqConsecrate(self.m_bInfo.buildingId, self.m_index-1, self.m_relicId)
        self:onClickClose()
    end
    local relicObj = self.relicModel:getRelicById(self.m_relicId)
    if not string.isNilOrEmpty(relicObj.buildingId) then
        --111693=替换
        local dialog = YesNoDialog:call("show", getLang("111693"), cc.CallFunc:create(put))
    else
        put()
    end
end

function RelicUseChange:onClickGo()
    -- 去升星
    if string.isNilOrEmpty(self.m_relicId) then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.relic.view.RelicDetailView'):create(self.m_relicId)
    PopupViewController:addPopupView(view)
    view:updateBottom({state = 'upStar'})
end

function RelicUseChange:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function RelicUseChange:onTouchMoved(x, y)
	
end

function RelicUseChange:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function RelicUseChange:onSelItem(relicId)
    self.m_relicId = relicId
    self:updateView()
end

function RelicUseChange:onChangeRelic()
    -- 圣器改变
    self:updateView()
end

function RelicUseChange:onEnter()
    gNotifierCenter:listen(Events.RelicSelUseChangeItem, self.onSelItem, self)
    gNotifierCenter:listen(Events.RelicChangeRelic, self.onChangeRelic, self)
end

function RelicUseChange:onExit()
    gNotifierCenter:ignoreScope(self)
end

--------------RelicItem-----------
function RelicUseChangeItem:create()
    local view = RelicUseChangeItem.new()
    CCBLoadFile('RelicUseChangeItem', view)
    view:initView()
    return view
end

function RelicUseChangeItem:initView()
    self.m_btnRelic:setSwallowsTouches(false)
end

function RelicUseChangeItem:refreshItem(info, idx, selectId)
    -- body
    self.m_info = info
    self.m_relicId = info.relicId
    local relicObj = info
    RelicBase:setRelicUI({
        color = self.m_sprColor,
        icon = self.m_sprIcon,
        star = {node = self.m_nodeStar}
    }, relicObj)
    self.m_nodeSel:setVisible(selectId == self.m_relicId)
    self.m_nodeWear:setVisible(not string.isNilOrEmpty(relicObj.buildingId))
end

function RelicUseChangeItem:onClickRelic()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    gNotifierCenter:trigger(Events.RelicSelUseChangeItem, self.m_relicId)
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
    lbl:setDimensions(400, 0)
    local font = params.font or 20
    lbl:setSystemFontSize(font)
    local dialog = getLang(params.dialog)
    if params.value then
        dialog = dialog..params.value
    end
    if params.color then
        lbl:setColor(params.color)
    end
    lbl:setString(dialog)
    self:addChild(lbl)
    self.m_lbl = lbl
end

function RelicProsCell:addStar(node)
    self:addChild(node)
    local lbl = cc.Label:create()
    lbl:setString(self.m_lbl:getString())
    lbl:setSystemFontSize(self.m_lbl:getSystemFontSize())
    local size = lbl:getContentSize()
    node:setPosition(cc.p(size.width, -size.height/2))
end

function RelicProsCell:getSelfContent()
    return self.m_lbl:getContentSize()
end


return RelicUseChange
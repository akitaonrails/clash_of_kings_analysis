-- @Author: yanwei
-- @Date: 2022-03-08 16:43:01
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-08 16:43:01
-- 圣器套装详情
local RelicSuitDetailView = class('RelicSuitDetailView', PopupBaseView)
local RelicSuitItem = class('RelicSuitItem', cc.Node)
local RelicSuitProItem = class('RelicSuitProItem', cc.Node)
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local Utils = Drequire('game.formationTrain.utils.Utils')

function RelicSuitDetailView:create(suitInfo)
    local view = RelicSuitDetailView.new()
    Drequire("game.NightCity.relic.view.RelicSuitDetailView_ui"):create(view, 1)
    if view:initView(suitInfo) then
        return view
    end
end

function RelicSuitDetailView:initView(suitInfo)
    -- body
    registerTouchHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.m_suitInfo = suitInfo

    self.m_items = {}
    local width = 500
    local cellWidth = 125
    local space = (width-cellWidth*4)/3
    local startX = cellWidth/2
    local relics = self.m_suitInfo.relics
    for i = 1, #relics do
        local item = RelicSuitItem:create()
        self.ui.m_nodeItems:addChild(item)
        item:setPosition(cc.p(startX, 45))
        startX = startX+cellWidth+space
        table.insert(self.m_items, item)
    end
    self.m_sv = Utils.createScrollView(self.ui.m_nodeList)
    self:updateView()
    return true
end

function RelicSuitDetailView:updateView()
    local name = self.m_suitInfo.name
    self.ui.m_titleLabel:setString(getLang(name))
    local relics = self.m_suitInfo.relics
    for i = 1, #relics do
        local item = self.m_items[i]
        local data = relics[i]
        item:setVisible(not not data)
        if data then
            item:refreshItem(data, i)
        end
    end
    -- pros
    self:updatePros()
end

function RelicSuitDetailView:updatePros()
    -- 属性
    self.m_sv:getContainer():removeAllChildren()
    local root = cc.Node:create()
    local height = 0
    local space = 4
    -- title 52376397=所有珍宝达到指定星级时获得以下属性
    local cell = RelicSuitProItem:create({title = '52376397'})
    root:addChild(cell)
    height = height - cell:getContentSize().height
    cell:setPositionY(height)
    height = height -space
    -- effect
    local suits = self.m_suitInfo.suits
    local level = self.m_suitInfo.level
    local sameBuilding = self.m_suitInfo.sameBuilding
    for i,v in ipairs(suits) do
        local params = {cfg = v, level = level, sameBuilding = sameBuilding}
        cell = RelicSuitProItem:create(params)
        root:addChild(cell)
        height = height - cell:getContentSize().height
        cell:setPositionY(height)
        height = height - space
    end
    self.m_sv:addChild(root)
    root:setPositionY(-height)
    local viewSize = self.m_sv:getViewSize()
    local contentSize = cc.size(viewSize.width, -height)
    self.m_sv:setContentSize(contentSize)
    Utils.reloadScrollView(self.m_sv)
end

function RelicSuitDetailView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function RelicSuitDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function RelicSuitDetailView:onTouchMoved(x, y)
	
end

function RelicSuitDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

-----------RelicSuitItem---------
function RelicSuitItem:create()
    local view = RelicSuitItem.new()
    CCBLoadFile('RelicSuitItem', view)
    view:initView()
    return view
end

function RelicSuitItem:initView()
    -- body
    self.m_nodeObj:setScale(0.9)
end

function RelicSuitItem:refreshItem(info, idx)
    -- body
    local baseConfig = info.baseConfig
    local relicObj = info.relicObj
    self.m_nodeStar:setVisible(not not relicObj)
    self.m_mask:setVisible(not relicObj)
    if relicObj then
        --未获得
        RelicBase:setRelicUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
            star = {node = self.m_nodeStar}
        }, relicObj)
    else
        RelicBase:setRelicBaseUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon
        }, baseConfig)
    end
end

------------RelicSuitProItem---------
function RelicSuitProItem:create(params)
    local item = RelicSuitProItem.new()
    CCBLoadFile('RelicSuitProItem', item)
    item:initView(params)
    return item
end

function RelicSuitProItem:initView(params)
    -- body
    self.control = RelicController:getInstance()
    self.relicModel =  self.control:getRelicModel()
    local title = params.title
    self.m_nodeTitle:setVisible(not not title)
    self.m_nodePro:setVisible(not title)
    if title then
        self.m_lblTitle:setString(getLang(title))
    else
        local cfg = params.cfg
        local level = tonumber(params.level)
        local sameBuilding = params.sameBuilding
        local effects = self.relicModel:dealEffect(cfg.effectId, cfg.value)
        local effectInfo = effects[1]
        local relicLevel = tonumber(cfg.relicLevel)
        RelicBase:setRelicStar({node = self.m_nodeStar, align = 'left'}, relicLevel)
        self.m_lblDes:setString(getLang(effectInfo.cfg.desc))
        local value = DataController.LuaEffectController:getEffectFormatStr(effectInfo.cfg.effect, effectInfo.value)
        self.m_lblValue:setString(value)
        local active = level>=relicLevel and sameBuilding
        -- 52376395=已激活
        -- 52376396=未激活
        local activeDialog = '52376396'
        local color = cc.c3b(255,42,42)
        local desColor = cc.c3b(147,147,147)
        if active then
            activeDialog = '52376395'
            color = cc.c3b(86,250,59)
            desColor = cc.c3b(86,250,59)
        end
        self.m_lblActive:setString(getLang(activeDialog))
        self.m_lblActive:setColor(color)
        self.m_lblDes:setColor(desColor)
        self.m_lblValue:setColor(desColor)
    end
end


return RelicSuitDetailView
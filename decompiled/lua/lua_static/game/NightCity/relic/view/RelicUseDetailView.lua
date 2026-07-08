-- @Author: yanwei
-- @Date: 2022-03-14 16:44:58
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-14 16:44:58
--圣器供奉详情
local RelicUseDetailView = class('RelicUseDetailView', PopupBaseView)
local RelicUseProItem = class('RelicUseProItem', cc.Node)
local RelicUseProTitle = class('RelicUseProTitle', cc.Node)
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local Utils = Drequire('game.formationTrain.utils.Utils')

function RelicUseDetailView:create(buildingInfo)
    local view = RelicUseDetailView.new()
    Drequire("game.NightCity.relic.view.RelicUseDetailView_ui"):create(view, 1)
    if view:initView(buildingInfo) then
        return view
    end
end

function RelicUseDetailView:initView(buildingInfo)
    -- body
    registerTouchHandler(self)
    self.m_buildingInfo = buildingInfo
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()

    self.m_sv = Utils.createScrollView(self.ui.m_nodeList)
    self:updateView()
    return true
end

function RelicUseDetailView:updateView()
    -- pros
    self:updatePros()
end

function RelicUseDetailView:updatePros()
    -- 属性
    self.m_sv:getContainer():removeAllChildren()
    local root = cc.Node:create()
    local height = 0
    height = self:updateBuild(root, height)
    height = self:updateRelic(root, height)
    height = self:updateSuit(root, height)
    self.m_sv:addChild(root)
    root:setPositionY(-height)
    local viewSize = self.m_sv:getViewSize()
    local contentSize = cc.size(viewSize.width, -height)
    self.m_sv:setContentSize(contentSize)
    Utils.reloadScrollView(self.m_sv)
end

function RelicUseDetailView:updateBuild(node, height)
    -- 建筑属性
    local space = 4
    -- title 151449=建筑
    local cell = RelicUseProTitle:create({title = getLang('151449')})
    node:addChild(cell)
    height = height - cell:getContentSize().height
    cell:setPositionY(height)
    height = height - space
    local relicNums = self.m_buildingInfo.relicNum
    local effects = self.m_buildingInfo.effect
    local values = self.m_buildingInfo.value
    local activeNum = self.m_buildingInfo.activeNum
    for i = 1, #effects do
        local relicNum = tonumber(relicNums[i])
        local effect = effects[i]
        local value = values[i]
        local effectCfg = self.configModel:getRelicEffectById(effect)
        -- title
        local params = {title = relicNum..getLang('52376378'), tcolor = cc.c3b(77,127,219)}--52376378=珍宝
        cell = RelicUseProItem:create(params)
        node:addChild(cell)
        height = height - cell:getContentSize().height
        cell:setPositionY(height)
        height = height - space
        --content
        params = {tpe = 'build', cfg = effectCfg, value = value, active = activeNum>=relicNum}
        cell = RelicUseProItem:create(params)
        node:addChild(cell)
        height = height - cell:getContentSize().height
        cell:setPositionY(height)
        height = height - space
    end

    return height
end

function RelicUseDetailView:updateRelic(node, height)
    -- 圣器属性
    local space = 4
    -- title 52376378=珍宝
    local cell = RelicUseProTitle:create({title = getLang('52376378')})
    node:addChild(cell)
    height = height - cell:getContentSize().height
    cell:setPositionY(height)
    height = height - space
    local relics = self.m_buildingInfo.relics
    if #relics<=0 then
        local params = {title = getLang('2000446')}--2000446=暂无
        cell = RelicUseProItem:create(params)
        node:addChild(cell)
        height = height - cell:getContentSize().height
        cell:setPositionY(height)
        height = height - space
    else
        for i,id in ipairs(relics) do
            local relicObj = self.relicModel:getRelicById(id)
            local baseConfig = relicObj.baseConfig
            local levelCfg = self.configModel:getRelicLevelByIdLevel(id, relicObj.level)
            local effects = self.relicModel:dealEffect(levelCfg.effectId, levelCfg.value)
             -- title
             local params = {title = getLang(baseConfig.name), tcolor = cc.c3b(77,127,219)}
             cell = RelicUseProItem:create(params)
             node:addChild(cell)
             height = height - cell:getContentSize().height
             cell:setPositionY(height)
             height = height - space
            for j,info in ipairs(effects) do
                local value = info.value
                local effectCfg = info.cfg
                --content
                params = {tpe = 'relic', cfg = effectCfg, value = value}
                cell = RelicUseProItem:create(params)
                node:addChild(cell)
                height = height - cell:getContentSize().height
                cell:setPositionY(height)
                height = height - space
            end
        end
    end
    
    return height
end

function RelicUseDetailView:updateSuit(node, height)
    -- 套装属性
    local space = 4
    -- title 52376390=珍宝套装
    local cell = RelicUseProTitle:create({title = getLang('52376390')})
    node:addChild(cell)
    height = height - cell:getContentSize().height
    cell:setPositionY(height)
    height = height - space

    local relics = self.m_buildingInfo.relics
    local suitList = self.relicModel:getRelicSuitListByIds(relics)
    if #suitList<=0 then
        local params = {title = getLang('2000446')}--2000446=暂无
        cell = RelicUseProItem:create(params)
        node:addChild(cell)
        height = height - cell:getContentSize().height
        cell:setPositionY(height)
        height = height - space
    else
        for i, suit in ipairs(suitList) do
             -- title
             local params = {title = getLang(suit.name), tcolor = cc.c3b(77,127,219)}
             cell = RelicUseProItem:create(params)
             node:addChild(cell)
             height = height - cell:getContentSize().height
             cell:setPositionY(height)
             height = height - space

             local effectMap = suit.effectMap
            for eftId,value in pairs(effectMap) do
                local effectCfg = self.configModel:getRelicEffectById(eftId)
                --content
                params = {tpe = 'suit', cfg = effectCfg, value = value}
                cell = RelicUseProItem:create(params)
                node:addChild(cell)
                height = height - cell:getContentSize().height
                cell:setPositionY(height)
                height = height - space
            end
        end
    end
    return height
end

function RelicUseDetailView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function RelicUseDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function RelicUseDetailView:onTouchMoved(x, y)
	
end

function RelicUseDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

------------RelicUseProTitle---------
function RelicUseProTitle:create(params)
    local item = RelicUseProTitle.new()
    CCBLoadFile('RelicUseProTitle', item)
    item:initView(params)
    return item
end

function RelicUseProTitle:initView(params)
    local title = params.title
    self.m_lblTitle:setString(title)
end

------------RelicUseProItem---------
function RelicUseProItem:create(params)
    local item = RelicUseProItem.new()
    CCBLoadFile('RelicUseProItem', item)
    item:initView(params)
    return item
end

function RelicUseProItem:initView(params)
    -- body
    self.control = RelicController:getInstance()
    self.relicModel =  self.control:getRelicModel()
    local title = params.title
    self.m_nodeTitle:setVisible(not not title)
    self.m_nodePro:setVisible(not title)
    if title then
        self.m_lblTitle:setString(title)
        local color = params.tcolor
        if color then
            self.m_lblTitle:setColor(color)
        end
    else
        local cfg = params.cfg
        self.m_lblDes:setString(getLang(cfg.desc))
        local value = DataController.LuaEffectController:getEffectFormatStr(cfg.effect, params.value)
        self.m_lblValue:setString(value)
        if params.tpe == 'build' then
            local active = params.active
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
        elseif params.tpe == 'relic' or params.tpe == 'suit' then
            local desColor = cc.c3b(86,250,59)
            self.m_lblDes:setColor(desColor)
            self.m_lblValue:setColor(desColor)
        end

    end
end

return RelicUseDetailView
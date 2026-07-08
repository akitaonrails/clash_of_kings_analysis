-- @Author: yanwei
-- @Date: 2022-03-01 11:51:36
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-01 11:51:36
-- 圣器详情
local RelicDetailView = class('RelicDetailView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local RelicProsCell = class('RelicProsCell', cc.Node)

local StateBtn = {
    upStar = 'upStar', -- 升星
    change = 'change', -- 替换
}

function RelicDetailView:create(relicId, active)
    local view = RelicDetailView.new()
    Drequire("game.NightCity.relic.view.RelicDetailView_ui"):create(view, 1)
    if view:initView(relicId, active) then
        return view
    end
end

function RelicDetailView:initView(relicId, active)
    registerTouchHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()
    self.m_relicId = relicId
    self.m_active = active -- 是否激活
    self.m_sv = Utils.createScrollView(self.ui.m_nodeList)
    self.ui.m_lblStar:setString(getLang('52376399'))--52376399=当前等级：
    self.ui.m_lblUpDesc:setString(getLang('52376518')) --52376518=珍宝供奉在建筑上才能生效相关属性
    self:updateView()
    self.m_change = false
    return true
end

function RelicDetailView:updateView()
    self.m_relicObj = self.relicModel:getRelicById(self.m_relicId)
    self.m_baseConfig = self.configModel:getRelicById(self.m_relicId)
    
    if self.m_active == nil then
        self.m_active = not not self.m_relicObj -- 是否激活
    end
    if not self.m_active then
        self.m_relicObj = nil
    end
    if not self.m_relicObj then
        -- default
        self.m_relicObj = {
            relicId = self.m_relicId,
            baseConfig = self.m_baseConfig,
            level = '1'
        }
    end
    self.m_levelConfig = self.configModel:getRelicLevelByIdLevel(self.m_relicObj.relicId, self.m_relicObj.level)
    -- base
    RelicBase:setRelicUI({
        color = self.ui.m_sprColor,
        icon = self.ui.m_sprIcon,
        name = self.ui.m_name,
        star = {node=self.ui.m_nodeStar, align='left'}
    }, self.m_relicObj)
    self.ui.m_nodeStar:setPositionX(self.ui.m_lblStar:getPositionX()+self.ui.m_lblStar:getContentSize().width)

    self:updatePros()
    -- bottom
    self.ui.m_nodeItemInfo:setVisible(false)
    self.ui.m_nodUp:setVisible(false)
    if self.m_bottomParams then
        self:updateBottom(self.m_bottomParams)
    end
end

function RelicDetailView:updatePros()
    -- 属性
    self.m_sv:getContainer():removeAllChildren()
    local root = cc.Node:create()
    local height = 0
    local space = 4
    -- title --5600027=当前属性
    local cell = RelicProsCell:create({dialog = '5600027', value = '', font = 25})
    root:addChild(cell)
    cell:setPositionY(height)
    height = height - cell:getSelfContent().height - space
    -- effect
    local effects = self.relicModel:dealEffect(self.m_levelConfig.effectId, self.m_levelConfig.value)
    local maxLevelCfg = self.configModel:getRelicLevelMaxById(self.m_relicId)
    local maxeffects = self.relicModel:dealEffect(maxLevelCfg.effectId, maxLevelCfg.value)
    for i,v in ipairs(effects) do
        local cfg = v.cfg
        local value = DataController.LuaEffectController:getEffectFormatStr(cfg.effect, v.value)
        local params = {dialog = cfg.desc, value = value, color = cc.c3b(147,147,147)}
        if self.m_active then
            local maxValue = DataController.LuaEffectController:getEffectFormatStr(maxeffects[i].cfg.effect, maxeffects[i].value)
            params.maxValue = maxValue
            params.color = cc.c3b(86, 229, 120)
        end
        cell = RelicProsCell:create(params)
        root:addChild(cell)
        cell:setPositionY(height)
        height = height - cell:getSelfContent().height - space
    end
    -- nextEffect
    height = height-space*3
    local nowLevel = tonumber(self.m_relicObj.level)
    local maxLevel = tonumber(maxLevelCfg.level)
    if self.m_active and nowLevel<maxLevel then
        --5600028=下一等级属性
        cell = RelicProsCell:create({dialog = '5600028', value = '', font = 25})
        root:addChild(cell)
        cell:setPositionY(height)
        height = height - cell:getSelfContent().height - space
        -- effect
        local levelCfg = self.configModel:getRelicLevelByIdLevel(self.m_relicObj.relicId, nowLevel+1)
        effects = self.relicModel:dealEffect(levelCfg.effectId, levelCfg.value)
        for i,v in ipairs(effects) do
            local cfg = v.cfg
            local value = DataController.LuaEffectController:getEffectFormatStr(cfg.effect, v.value)
            local params = {dialog = cfg.desc, value = value, color = cc.c3b(147,147,147)}
            cell = RelicProsCell:create(params)
            root:addChild(cell)
            cell:setPositionY(height)
            height = height - cell:getSelfContent().height - space
        end
    end
    self.m_sv:addChild(root)
    root:setPositionY(-height)
    local viewSize = self.m_sv:getViewSize()
    local contentSize = cc.size(viewSize.width, -height)
    self.m_sv:setContentSize(contentSize)
    Utils.reloadScrollView(self.m_sv)
end

function RelicDetailView:updateBottom(params)
    -- 底部按钮功能
    self.m_bottomParams = params
    local state = params.state
    if state == StateBtn.upStar then
        -- bottom
        self.ui.m_nodeItemInfo:setVisible(self.m_active)
        self.ui.m_nodUp:setVisible(self.m_active)
        if self.m_active then
            local itemNum = self.m_levelConfig.itemNum
            itemNum = string.split(itemNum, ';')
            if itemNum[2] == '0' then
                -- 满级
                self.ui.m_nodeItemInfo:setVisible(false)
                self.ui.m_nodUp:setVisible(false)
            else
                self:refreshItem(itemNum)
            end
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang('52376402'))--52376402=升星
    elseif state == StateBtn.change then
        self.ui.m_nodeItemInfo:setVisible(false)
        self.ui.m_nodUp:setVisible(true)
        self.ui.m_btn2:setVisible(true)
        self.ui.m_btn1:setPositionX(-120)
        self.ui.m_btn2:setPositionX(120)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang('111693'))--111693=替换
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang('119003'))--119003=卸下
    end
end

function RelicDetailView:refreshItem(itemNum)
    -- 道具
    local itemId = itemNum[1]
    self.m_itemId = itemId
    local _count, itemInfo = Utils.getItemNum(itemId)
    local now_count = tonumber(itemNum[2])
    self.ui.m_lblLeft:setString(_count..'/'..now_count)
    self.m_canUpStar = true
    local color = cc.WHITE
    if now_count>_count then
        color = cc.RED
        self.m_canUpStar = false
    end
    self.ui.m_lblLeft:setColor(color)
    self.ui.m_nodeIcon:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui.m_nodeIcon, cc.size(46, 46))
    self.ui.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
end

function RelicDetailView:onClickGet()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function RelicDetailView:onClickButton()
    -- 按钮
    local state = self.m_bottomParams.state
    if state == StateBtn.upStar then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        -- 检查道具
        if not self.m_canUpStar then
            LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
            return
        end
        local cmd = self.control:getCmdManager()
        cmd:reqUpLevelRelic(self.m_relicObj.relicId)
    elseif state == StateBtn.change then
        if self.m_bottomParams.callback1 then
            self.m_bottomParams.callback1()
        end
        self:onClickClose()
    end
end

function RelicDetailView:onClickButton2()
    local state = self.m_bottomParams.state
    if state == StateBtn.change then
        if self.m_bottomParams.callback2 then
            self.m_bottomParams.callback2()
        end
        self:onClickClose()
    end
end

function RelicDetailView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function RelicDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function RelicDetailView:onTouchMoved(x, y)
	
end

function RelicDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function RelicDetailView:onUpLevelRelic(tbl)
    self:updateView()
    self.m_change = true
end

function RelicDetailView:onEnter()
    -- registerScriptObserver(self,self.refreshItem, MSG_TOOL_CHANGE)
    gNotifierCenter:listen(Events.RelicOnUpLevelRelic, self.onUpLevelRelic, self)
end

function RelicDetailView:onExit()
    -- unregisterScriptObserver(self,MSG_TOOL_CHANGE)
    gNotifierCenter:ignoreScope(self)
    if self.m_change then
        gNotifierCenter:trigger(Events.RelicChangeRelic)
    end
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
    local font = params.font or 20
    lbl:setSystemFontSize(font)
    local dialog = getLang(params.dialog)
    if params.value then
        dialog = dialog..params.value
    end
    if params.maxValue then
        dialog = dialog..'(max'..params.maxValue..')'
    end
    if params.color then
        lbl:setColor(params.color)
    end
    lbl:setString(dialog)
    self:addChild(lbl)
    self.m_lbl = lbl
end

function RelicProsCell:getSelfContent()
    return self.m_lbl:getContentSize()
end

return RelicDetailView
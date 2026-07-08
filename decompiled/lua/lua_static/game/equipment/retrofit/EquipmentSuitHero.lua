-- @Author: yanwei
-- @Date: 2022-01-20 17:44:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-20 17:44:11
-- 英雄装备套装列表
local Utils = Drequire('game.formationTrain.utils.Utils')
local EquipmentSuitHero = class('EquipmentSuitHero', PopupBaseView)
local EquipmentSuitHeroCell = Drequire('game.equipment.retrofit.EquipmentSuitHeroCell')

function EquipmentSuitHero:create(heroId)
    local view = EquipmentSuitHero.new()
    Drequire("game.equipment.retrofit.EquipmentSuitHero_ui"):create(view, 0)
    if view:initView(heroId) then
        return view
    end
end

function EquipmentSuitHero:initView(heroId)
    registerTouchHandler(self)
    self.m_heroId = heroId
    self.m_scrollView = Utils.createScrollView(self.ui.m_listNode)
    self.ui.m_titleLabel:setString(getLang("190001"))
	self.ui.m_desLabel:setString(getLang("190002"))

    self:updateView()
    return true
end

function EquipmentSuitHero:updateView()
    local function createTitle(dialog)
        -- 标题
        local cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(dialog)
        cell:setCellColor(cc.c3b(184,172,132))
        cell:setEffectFontSize(20)
        return cell
    end
    local function createContent(dialog)
        -- 内容
        local cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(dialog)
        cell:setCellColor(cc.c3b(184,172,132))
        return cell
    end
    local root = cc.Node:create()
    local cellHeight = 30
    local height = -cellHeight/2-10
    -- suits
    local cell = createTitle(getLang('9711843'))-- 9711843=套装属性
    root:addChild(cell)
    cell:setPositionY(height)
    height = height-cellHeight-10
    self.m_suits = EquipmentController:getSuitsByHeroId(self.m_heroId)
    for i, suitAttr in ipairs(self.m_suits) do
        local buffInfo = suitAttr.buffInfo
        local active = suitAttr.active
        local suitId = suitAttr.suitId
        local suitInfo = EquipmentController:call('getSuitInfoById', suitId)
        local suitIcon = suitInfo:call('getSuitIcon')
        local dialog = {getLang('190002'),'(', buffInfo:call('getNeedEquipCnt'),'):',getLang(buffInfo:call('getShowDia'))}
        table.insert(dialog, buffInfo:call('getBuffStr'))
        dialog = table.concat(dialog, '')
        local colors = EquipmentController:getSuitColorVec3(suitInfo, active)
        cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(dialog, suitIcon)
        cell:setCellColor(colors[1])
        root:addChild(cell)
        cell:setPositionY(height)
        height = height-cellHeight
    end
    if #self.m_suits<=0 then
        cell = createContent(getLang('103735')) --103735=空
        root:addChild(cell)
        cell:setPositionY(height)
        height = height-cellHeight
    end
    -- strength
    local openStreng = isFunOpenByKey("suit_streng_effect");
    if openStreng then
        height = height-30
        local resonances, title = EquipmentController:getResonanceByHeroId(nil, self.m_heroId)
        title = title or ''
        cell = createTitle(getLang('221221')..title)-- 221221=强化加成
        root:addChild(cell)
        cell:setPositionY(height)
        height = height-cellHeight-10
        for i,v in ipairs(resonances) do
            local info = v.resonInfo
            local colors = v.colors
            local des = v.des
            local value = v.value
            cell = EquipmentSuitHeroCell:create()
            cell:refreshCell(des..value)
            cell:setCellColor(colors[1])
            root:addChild(cell)
            cell:setPositionY(height)
            height = height-cellHeight
        end
        if #resonances<=0 then
            cell = createContent(getLang('103735')) --103735=空
            root:addChild(cell)
            cell:setPositionY(height)
            height = height-cellHeight
        end
    end

    self.m_scrollView:addChild(root)
    local viewSize = self.m_scrollView:getViewSize()
    root:setPosition(cc.p(viewSize.width/2, -height))
    local contentSize = cc.size(viewSize.width, -height)
    self.m_scrollView:setContentSize(contentSize)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
end

function EquipmentSuitHero:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y)then
		self.m_touchPoint = ccp(x, y)
		return true
	else
		return false
	end
end

function EquipmentSuitHero:onTouchMoved(x, y)
end

function EquipmentSuitHero:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		self:call("closeSelf")
	end
end

function EquipmentSuitHero:onCloseButtonClick()
	self:call("closeSelf")
end

return EquipmentSuitHero, EquipmentSuitHeroCell
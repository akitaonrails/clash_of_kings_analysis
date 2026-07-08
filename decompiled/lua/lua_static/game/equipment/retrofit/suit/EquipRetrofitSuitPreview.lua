-- @Author: yanwei
-- @Date: 2022-02-11 15:12:24
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-11 15:12:24
-- 套装预览
local EquipRetrofitSuitPreview = class('EquipRetrofitSuitPreview', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function EquipRetrofitSuitPreview:create(from_suitId, to_suitId)
    local view = EquipRetrofitSuitPreview.new()
    Drequire("game.equipment.retrofit.suit.EquipRetrofitSuitPreview_ui"):create(view, 0)
    if view:initView(from_suitId, to_suitId) then
        return view
    end
end

function EquipRetrofitSuitPreview:initView(from_suitId, to_suitId)
    -- body
    registerTouchHandler(self)
    if from_suitId then
        self.m_fromSuitId = tonumber(from_suitId)
    end
    if to_suitId then
        self.m_toSuitId = tonumber(to_suitId)
    end
    self.m_scrollView = Utils.createScrollView(self.ui.m_listNode)
    self.ui.m_titleLabel:setString(getLang("52376335"))--52376335=变更预览
    self:updateView()
    return true
end

function EquipRetrofitSuitPreview:updateView()
    local root = cc.Node:create()
    local cellHeight = 30
    local height = -cellHeight/2-10
    local EquipmentSuitHeroCell = Drequire('game.equipment.retrofit.EquipmentSuitHeroCell')
    local function createTitle(dialog)
        -- 标题
        local cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(dialog)
        cell:setCellColor(cc.c3b(184,172,132))
        cell:setEffectFontSize(20)
        return cell
    end
    
    local function createSuitContent(suitId)
        -- 一个套装
        if string.isNilOrEmpty(suitId) then
            return
        end
        local suitInfo = EquipmentController:call('getSuitInfoById', suitId)
        local suitBuffInfos = suitInfo:getProperty('m_suitBuffInfos')
        local cell = createTitle(getLang(suitInfo:call('getSuitName')))
        root:addChild(cell)
        cell:setPositionY(height)
        height = height-cellHeight-10
        for i,buffInfo in ipairs(suitBuffInfos) do
            local suitIcon = suitInfo:call('getSuitIcon')
            local dialog = {getLang('190002'),'(', buffInfo:call('getNeedEquipCnt'),'):',getLang(buffInfo:call('getShowDia'))}
            table.insert(dialog, buffInfo:call('getBuffStr'))
            dialog = table.concat(dialog, '')
            local colors = EquipmentController:getSuitColorVec3(suitInfo, true)
            cell = EquipmentSuitHeroCell:create()
            cell:refreshCell(dialog, suitIcon)
            cell:setCellColor(colors[1])
            root:addChild(cell)
            cell:setPositionY(height)
            height = height-cellHeight
        end
    end

    createSuitContent(self.m_fromSuitId)
    if not string.isNilOrEmpty(self.m_fromSuitId) then
        height = height-35
        local spr = CCLoadSprite:createSprite('arrow.png')
        spr:setRotation(90)
        root:addChild(spr)
        spr:setPositionY(height)
        height = height-55
    end
    createSuitContent(self.m_toSuitId)

    self.m_scrollView:addChild(root)
    local viewSize = self.m_scrollView:getViewSize()
    root:setPosition(cc.p(viewSize.width/2, -height))
    local contentSize = cc.size(viewSize.width, -height)
    self.m_scrollView:setContentSize(contentSize)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
end

function EquipRetrofitSuitPreview:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y)then
		self.m_touchPoint = ccp(x, y)
		return true
	else
		return false
	end
end

function EquipRetrofitSuitPreview:onTouchMoved(x, y)
end

function EquipRetrofitSuitPreview:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		self:call("closeSelf")
	end
end

function EquipRetrofitSuitPreview:onCloseButtonClick()
	self:call("closeSelf")
end


return EquipRetrofitSuitPreview
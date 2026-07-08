-- @Author: yanwei
-- @Date: 2022-12-26 14:57:44
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-26 14:57:44
-- 特殊改造继承规则
local EquipForgeExtendRule = class('EquipForgeExtendRule', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local EquipForgeExtendCell = class('EquipForgeExtendCell', cc.Node)

function EquipForgeExtendRule:create(forgeCfg)
    local view = EquipForgeExtendRule.new()
    CCBLoadFile('EquipForgeExtendRule', view)
    if view:initView(forgeCfg) then
        return view
    end
end

function EquipForgeExtendRule:initView(forgeCfg)
    if not self:init(true, 0) then
        return false
    end
    self.m_forgeCfg = forgeCfg
    self.control = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
    registerTouchHandler(self)

    self.m_inherit_suit_id = forgeCfg.inherit_suit_id
    self.m_ban_suit = forgeCfg.ban_suit
    self.m_isInherit = not string.isNilOrEmpty(self.m_inherit_suit_id)
    self.m_isBan = not string.isNilOrEmpty(self.m_ban_suit)
    if (not self.m_isInherit) and (not self.m_isBan) then
        return false
    end
    --adapt
    if self.m_isInherit and not self.m_isBan then
        self.m_nodeBan:setVisible(false)
        local size = self.m_sprBg1:getContentSize()
        self.m_sprBg1:setContentSize(cc.size(size.width, 600))
        size = self.m_listNode1:getContentSize()
        self.m_listNode1:setContentSize(cc.size(size.width, 590))
    elseif self.m_isBan and not self.m_isInherit then
        self.m_nodeInherit:setVisible(false)
        self.m_nodeBan:setPositionY(119)
        local size = self.m_sprBg2:getContentSize()
        self.m_sprBg2:setContentSize(cc.size(size.width, 600))
        size = self.m_listNode2:getContentSize()
        self.m_listNode2:setContentSize(cc.size(size.width, 590))
    end
    if self.m_isInherit then
        self.m_sv1 = Utils.createScrollView(self.m_listNode1)
    end
    if self.m_isBan then
        self.m_sv2 = Utils.createScrollView(self.m_listNode2)
    end

    self:updateView()

    self.m_titleLabel:setString(getLang('672192'))--672192=继承规则
    self.m_desLabel1:setString(getLang('672193'))--672193=可继承的套件
    self.m_desLabel2:setString(getLang('672194'))--672194=不可继承的套件
    return true
end

function EquipForgeExtendRule:updateView()
    local function createTitle(dialog, color)
        -- 标题
        local cell = EquipForgeExtendCell:create()
        cell:refreshCell(dialog)
        cell:setCellColor(color or cc.c3b(184,172,132))
        cell:setEffectFontSize(20)
        return cell
    end
    local function createCell(dialog, suitIcon, color)
        -- 内容
        local cell = EquipForgeExtendCell:create()
        cell:refreshCell(dialog, suitIcon)
        cell:setCellColor(color or cc.c3b(184,172,132))
        return cell
    end
    local function getContent(info)
        -- 获取内容
        local dialog = nil
        if info.para then
            local value = info.value -- 几件装备
            local para = info.para --作用号
            local num = info.num --作用号值
            local show = info.show --dialog

            para = string.split(para, '|')[1]
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para))
            local effectNum = format1 .. string.format("%.2f", tostring(tonumber(num))) .. format2
            
            dialog = {getLang('190002'),'(', value,'):',getLang(show), effectNum}
        else
            local value = info.value -- 几件装备
            local show = info.show --dialog
            dialog = {getLang('190002'),'(', value,'):',getLang(show)}
        end
        dialog = table.concat(dialog, '')
        return dialog
    end
    if self.m_isInherit then
        local root = cc.Node:create()
        local cellHeight = 30
        local height = -10
        local suitIds = string.split(self.m_inherit_suit_id, ';')
        for i,v in ipairs(suitIds) do
            local suitInfo = EquipmentController:getSuitDataById(v)
            -- title
            height = height-cellHeight/2
            local cell = createTitle(getLang(suitInfo.group_name))
            root:addChild(cell)
            cell:setPositionY(height)
            height = height-cellHeight-10
            --content
            local contents = self.control:parseSuitProsData(suitInfo)
            for j,info in ipairs(contents) do
                local dialog = getContent(info)
                local color = EquipmentController:getEquipShowColor(tonumber(info.equipColor))
                cell = createCell(dialog, suitInfo.icon, color)
                root:addChild(cell)
                cell:setPositionY(height)
                height = height-cellHeight
            end
        end
        self.m_sv1:addChild(root)
        local viewSize = self.m_sv1:getViewSize()
        root:setPosition(cc.p(viewSize.width/2, -height))
        local contentSize = cc.size(viewSize.width, -height)
        self.m_sv1:setContentSize(contentSize)
        self.m_sv1:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
    end
    if self.m_isBan then
        local root = cc.Node:create()
        local cellHeight = 30
        local height = -cellHeight/2-10
        local suitIds = string.split(self.m_ban_suit, ';')
        for i,v in ipairs(suitIds) do
            local suitInfo = EquipmentController:getSuitDataById(v)
            -- title
            local cell = createTitle(getLang(suitInfo.group_name))
            root:addChild(cell)
            cell:setPositionY(height)
            height = height-cellHeight-10
            --content
            local contents = self.control:parseSuitProsData(suitInfo)
            for j,info in ipairs(contents) do
                local dialog = getContent(info)
                local color = cc.c3b(126, 116, 104)
                cell = createCell(dialog, suitInfo.icon, color)
                root:addChild(cell)
                cell:setPositionY(height)
                height = height-cellHeight
            end
        end
        self.m_sv2:addChild(root)
        local viewSize = self.m_sv2:getViewSize()
        root:setPosition(cc.p(viewSize.width/2, -height))
        local contentSize = cc.size(viewSize.width, -height)
        self.m_sv2:setContentSize(contentSize)
        self.m_sv2:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
    end

end

function EquipForgeExtendRule:onTouchBegan(x, y)
	if not isTouchInside(self.m_touchNode, x, y)then
		self.m_touchPoint = ccp(x, y)
		return true
	else
		return false
	end
end

function EquipForgeExtendRule:onTouchMoved(x, y)
end

function EquipForgeExtendRule:onTouchEnded(x, y)
	if not isTouchInside(self.m_touchNode, x, y) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		self:call("closeSelf")
	end
end

function EquipForgeExtendRule:onCloseButtonClick()
	self:call("closeSelf")
end

----------EquipForgeExtendCell---------
function EquipForgeExtendCell:create()
    local cell = EquipForgeExtendCell.new()
    cell:initView()
    return cell
end

function EquipForgeExtendCell:initView()
    -- icon
    self.m_icon = CCLoadSprite:createSprite('suit_1.png')
    self.m_icon:setScale(0.25)
    self:addChild(self.m_icon)
    self.m_icon:setVisible(false)
    -- lbl1
    self.m_lblEffect = cc.Label:create()
    self.m_lblEffect:setSystemFontSize(18)
    self:addChild(self.m_lblEffect)
end

function EquipForgeExtendCell:refreshCell(desc, suitIcon)
    --刷新
    self.m_lblEffect:setString(desc)
    if suitIcon then
        self.m_icon:setVisible(true)
        self.m_icon:setSpriteFrame(CCLoadSprite:loadResource(suitIcon..'.png'))
        self.m_icon:setPositionX(-self.m_lblEffect:getContentSize().width/2-20)
    end
end

function EquipForgeExtendCell:setCellColor(color)
    self.m_lblEffect:setColor(color)
end

function EquipForgeExtendCell:setEffectFontSize(size)
    self.m_lblEffect:setSystemFontSize(size)
end

return EquipForgeExtendRule
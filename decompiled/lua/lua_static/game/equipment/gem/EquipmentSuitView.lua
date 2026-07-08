local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')
local EquipmentSuitHeroCell = Drequire('game.equipment.retrofit.EquipmentSuitHeroNewCell')

local EquipmentSuitView = class("EquipmentSuitView", PopupBaseView)

function EquipmentSuitView:create(heroId) 
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGemUI_face")
    local view = EquipmentSuitView.new()
    Drequire("game.equipment.gem.EquipmentSuitView_ui"):create(view, 1)
    if view:initView(heroId) == false then
        return nil
    end
    return view
end

function EquipmentSuitView:initView(heroId)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnLeft, getLang("190002"))   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRight, getLang("52660708"))   
    -- if not CCCommonUtilsForLua:isFunOpenByKey("gem_suit") then
    --     self.ui.m_btnLeft:setVisible(false)
    --     self.ui.m_btnRight:setVisible(false)
    --     self.ui.m_infoList1:setPositionY(383)
    --     local size = self.ui.m_infoList1:getContentSize()
    --     size.height = 810
    --     self.ui.m_infoList1:setContentSize(size)
    -- end
    self:onClickLeft()
    self:initSuitHero(heroId)
    return true
end

function EquipmentSuitView:initSuitHero(heroId)
    self.m_heroId = heroId
    self.m_scrollView = Utils.createScrollView(self.ui.m_infoList1)
    local function createTitle(dialog)
        -- 标题
        local cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(1, dialog)
        cell:setCellColor(cc.c3b(255, 255, 255))
        cell:setEffectFontSize(20)
        return cell
    end
    local function createContent(dialog, isTitle, isNot)
        -- 内容
        local cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(2, dialog)
        if isTitle then
            -- if not isNot then
            --     cell:setCellColor(cc.c3b(246, 232, 154))
            -- else
            --     cell:setCellColor(cc.c3b(255, 255, 255))
            -- end
            cell:setCellColor(cc.c3b(255, 255, 255))
        else
            if isNot then
                cell:setCellColor(cc.c3b(89, 89, 89))
            else
                cell:setCellColor(cc.c3b(246, 232, 154))
            end
        end
        return cell
    end
    local root = cc.Node:create()
    local cellHeight = 50
    local height = -cellHeight
    -- suits
    local cell = createTitle(getLang('9711843'))-- 9711843=套装属性
    root:addChild(cell)
    cell:setPositionY(height)
    cellHeight = 40
    height = height-cellHeight
    local count = 0
    self.m_suits = EquipmentController:getSuitsByHeroId(self.m_heroId)
    for i, suitAttr in ipairs(self.m_suits) do
        local buffInfo = suitAttr.buffInfo
        local active = suitAttr.active
        local suitId = suitAttr.suitId
        local suitInfo = EquipmentController:call('getSuitInfoById', suitId)
        local suitIcon = suitInfo:call('getSuitIcon')
        local dialog = {getLang('190002'),'(', buffInfo:call('getNeedEquipCnt'),'):',getLang(buffInfo:call('getShowDia'))}
        -- table.insert(dialog, buffInfo:call('getBuffStr'))
        dialog = table.concat(dialog, '')
        local colors = cc.c3b(89, 89, 89)
        if active then
            colors = cc.c3b(182, 158, 119)
        end
        cell = EquipmentSuitHeroCell:create()
        cell:refreshCell(3, dialog, buffInfo:call('getBuffStr'), suitIcon)
        cell:setCellColor(colors)
        root:addChild(cell)
        cell:setPositionY(height)
        cell:setCountIndex(count)
        height = height-cellHeight
        count = count + 1
    end
    if #self.m_suits<=0 then
        cell = createContent(getLang('103735'), false, true) --103735=空
        root:addChild(cell)
        cell:setPositionY(height)
        cell:setCountIndex(count)
        height = height-cellHeight
        count = count + 1
    end
    -- strength
    local openStreng = isFunOpenByKey("suit_streng_effect");
    if openStreng then
        height = height - 10
        local resonances, title = EquipmentController:getResonanceByHeroIdNew(nil, self.m_heroId)
        title = title or ''
        cell = createTitle(getLang('221221'))-- 221221=强化加成
        root:addChild(cell)
        cell:setPositionY(height)
        cell:setCountIndex(count)
        height = height-cellHeight
        count = count + 1
        for i,v in ipairs(resonances) do
            local info = v.resonInfo
            local colors = v.colors
            local des = v.des
            local value = v.value
            local value_array = string.split(value,"+")
            cell = EquipmentSuitHeroCell:create()
            cell:refreshCell(3, des..value_array[1], "+"..value_array[2])
            cell:setCellColor(colors)
            root:addChild(cell)
            cell:setPositionY(height)
            cell:setCountIndex(count)
            height = height-cellHeight
            count = count + 1
        end
        if #resonances<=0 then
            cell = createContent(getLang('103735'), false, true) --103735=空
            root:addChild(cell)
            cell:setPositionY(height)
            cell:setCountIndex(count)
            height = height-cellHeight
            count = count + 1
        end
    end

    self.m_scrollView:addChild(root)
    local viewSize = self.m_scrollView:getViewSize()
    root:setPosition(cc.p(0, -height))
    local contentSize = cc.size(viewSize.width, -height)
    self.m_scrollView:setContentSize(contentSize)
    local img = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_text.png")
    img:setOpacity(90)
    local size2 = cc.size(contentSize.width, contentSize.height - 50 - cellHeight)
	img:setContentSize(size2)
    img:setPositionY(cellHeight)
	self.m_scrollView:addChild(img, -1)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
end

function EquipmentSuitView:initGemSuit()
    if self.m_tableView then
        return
    end

    local suitData = EquipmentGemController:getGemSuitDataByHero(self.m_heroId)
    self.m_listData = EquipmentGemController:getGemSuitUIData(suitData)

    local func1 = function (tab, idx)
        idx = idx + 1
        if idx > #self.m_listData then
            return 535, 50
        end
        local data = self.m_listData[idx]
        local height = 50
        height = height + (#data - 1) * 40
        return 535, height
    end

    local func2 = function (tab, idx)
        idx = idx + 1
        if idx > #self.m_listData then
            return nil
        end

        local data = self.m_listData[idx]

        local cell = tab:dequeueCell()
        if cell ~= nil then
            cell:refreshNode(data, idx)
        else
            cell = Drequire("game.equipment.gem.EquipmentGemBonusViewNode"):create()
            cell:refreshNode(data, idx)
        end

        return cell
    end

    local func3 = function (tab, idx)
        return #self.m_listData
    end

    self.m_tableView = cc.TableView:create(self.ui.m_infoList2:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(func1, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(func2, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(func3, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_infoList2:addChild(self.m_tableView)  
    self.m_tableView:reloadData()
end

function EquipmentSuitView:onClickCloseBtn()
    self:closeSelf()
end

function EquipmentSuitView:onClickLeft()
    self.ui.m_btnLeft:setEnabled(false)
    self.ui.m_btnRight:setEnabled(true)
    self.ui.m_infoList1:setVisible(true)
    self.ui.m_infoList2:setVisible(false)
end

function EquipmentSuitView:onClickRight()
    self:initGemSuit()
    self.ui.m_btnLeft:setEnabled(true)
    self.ui.m_btnRight:setEnabled(false)
    self.ui.m_infoList1:setVisible(false)
    self.ui.m_infoList2:setVisible(true)
end

return EquipmentSuitView
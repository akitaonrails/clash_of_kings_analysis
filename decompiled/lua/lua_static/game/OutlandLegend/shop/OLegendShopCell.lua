local OLegendShopCell = class("OLegendShopCell",
    function()
        return cc.Layer:create()
    end
)
OLegendShopCell.__index = OLegendShopCell
local OLegendShopConditionCell = require("game.OutlandLegend.shop.OLegendShopConditionCell")
local OLegendBattleEffectCell = require("game.OutlandLegend.battle.OLegendBattleEffectCell")
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendShopCell:create(data)
    local ret = OLegendShopCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendShopCell.ccbi",0,nil,true,{"onBugClick"})
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendShopCell:initView(data)
    return true
end

function OLegendShopCell:refreshCell(data, idx)
    self.data = data
    self.data.idx = idx
    self.idx = idx
    self.m_exchangeId = data.exchangeId
    
    local model = OLegendItemController:getInstance():getItemModle()
    self.model = model
    local itemId = data.target
    self:refreshItemNode(itemId,self.ui.m_iconNode)   

    local tool = model:getItemById(itemId)
	local count = 0
    if tool then
        count = tonumber(tool.info.count)
    end
    -- 最大持有
    local reachMaxBuyNum = data.reachMaxBuyNum
    local countStr = count
    if atoi(data.maxOwned)>0 then
        countStr = string.format('%d/%d',count,atoi(data.maxOwned))
	end
    self.ui.m_lblOwn:setString(getLang('52903010', countStr))
    -- 限购
    local reachLimitNum = data.reachLimitNum
    self.ui.m_lblLimit:setVisible(atoi(data.quota)>0)
    if atoi(data.quota)>0 then
        self.ui.m_lblLimit:setString(getLang('52903751', atoi(data.quota)))
	end
    local buyBtnName = (reachMaxBuyNum or reachLimitNum) and getLang("52903579") or getLang("111908") -- 52903579=已达购买上限
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, buyBtnName)
    self.ui.m_buyBtn:setEnabled(data.canBuy)

    local config = model:getItemConfig(data.target)
    self.ui.m_nameLab:setString(getLang(config.name))
    local text = getLang(config.desc)
    self.ui.m_desLab:setString(text)
    local viewSize = self.ui.m_desLab:getContentSize()
    local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(viewSize.width,0))
    local isOverlen = desLabel:getContentSize().height > viewSize.height
    if isOverlen then
        local descMar = self.ui.m_desLabMar:getChildByTag(1)
        if not descMar then
            descMar = cc.Marquee:createFull("", {x=0, y=0, width=viewSize.width, height=viewSize.height}, 18, 10, cc.MARQUEE_STYLE_UP, cc.c3b(212,212,212), cc.VERTICAL_TEXT_ALIGNMENT_TOP, "Helvetica")
            descMar:setTag(1)
            self.ui.m_desLabMar:addChild(descMar)
        end
        descMar:setString(text)
    end
    self.ui.m_desLab:setVisible(not isOverlen)
    self.ui.m_desLabMar:setVisible(isOverlen)
    self:refreshEffect()

    local conditionData = data.conditionData
    local consumeData = data.consumeData
    self:refreshScrollView(self.ui.m_listNode1, conditionData, 1)
    self:refreshScrollView(self.ui.m_listNode2, consumeData, 2)
    self.ui.m_subTitle1:setString(getLang('52903594'))
    self.ui.m_subTitle2:setString(getLang('52903595'))

    self.ui.m_infoNode:setPositionY(data.vHeight)
    local titleHeight = 32
    local costOffsetY = 0
    if #consumeData > 0 then
        costOffsetY = #consumeData*50
        self.ui.m_costBg:setContentSize(cc.size(565, costOffsetY))
        costOffsetY = costOffsetY + titleHeight
    end
    costOffsetY = costOffsetY + 20
    self.ui.m_costNode:setPositionY(costOffsetY)
    self.ui.m_costNode:setVisible(#consumeData > 0)

    local conditionOffsetY = 0
    if #conditionData > 0 then
        conditionOffsetY = #conditionData*50
        self.ui.m_conditionBg:setContentSize(cc.size(565, conditionOffsetY))
        conditionOffsetY = conditionOffsetY + titleHeight
    end
    self.ui.m_conditionNode:setVisible(#conditionData > 0)
    local conditionY = costOffsetY+conditionOffsetY
    self.ui.m_conditionNode:setPositionY(conditionY)
    
    self.ui.m_cellBG:setContentSize(cc.size(595, data.vHeight))
    self.ui.m_rootNode:setContentSize(cc.size(640, data.vHeight))
end

function OLegendShopCell:refreshItemNode(itemId, baseNode)
    -- 物品框
    local itemkuang = baseNode:getChildByTag(1)
    if not itemkuang then
        itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
        itemkuang:setTag(1)
        baseNode:addChild(itemkuang)
        CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 105, true)
    end
    -- 物品node
    baseNode:removeChildByTag(2)
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setTag(2)
    local itemData = {itemId = itemId, type = 47, num=0}
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 90, nil, nil, nil, true)
end

function OLegendShopCell:refreshEffect()
    local isEquip = self.data.isEquip == true
    local size = isEquip and cc.size(565,250) or cc.size(565,150)
    self.ui.m_itemBg:setContentSize(size)
    local descPosY = isEquip and -190 or -90
    self.ui.m_desLab:setPositionY(descPosY)
    self.ui.m_desLabMar:setPositionY(descPosY)
    local btnPosY = isEquip and -213 or -113
    self.ui.m_buyBtn:setPositionY(btnPosY)

    self.ui.m_listNode:setVisible(isEquip) 
    if not isEquip then
        return
    end
   
    local tbl = OLegendItemController:getInstance():getEffectList(self.data.target)
    for idx = 1, 4 do
        self.ui["m_pNodeEffect"..idx]:removeAllChildren()

        if tbl[idx] then
            local effectNode = OLegendBattleEffectCell:create(tbl[idx])
            effectNode:setPosition(ccp(-60,-66))
            self.ui["m_pNodeEffect"..idx]:addChild(effectNode)
        end
    end
end

function OLegendShopCell:refreshScrollView(listNode,data, showType)
    local height = #data * 50
    local viewSize = CCSize(565, height)
    listNode:removeAllChildren()
    listNode:setContentSize(viewSize)

    local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	listNode:addChild(scrollView)
    scrollView:setContentSize(viewSize)
    
    local height = 0
    for index=#data,1,-1 do
        local t = {value = data[index], showType = showType}
        local node = OLegendShopConditionCell:create(t)
        node:refreshCell(t,index)
        scrollView:addChild(node)
        node:setPosition(cc.p(0, height))
        height = height + 50
    end
    scrollView:setTouchEnabled(false)
end

function OLegendShopCell:onBugClick()
    local cmd = OLegendItemController:getInstance():getItemCmd()
	local view = Drequire("game.OutlandLegend.shop.OlegendShopUseView"):create(self.data)
    PopupViewController:addPopupView(view) 
end

return OLegendShopCell

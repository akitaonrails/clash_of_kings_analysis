local ItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeAdvanceView = class('HeroBadgeAdvanceView', PopupBaseView, ItemBase)

local UpState = {
    StateLevel = 1,
    StateStar = 2,
    StateMax = 3,
}

function HeroBadgeAdvanceView:create()
    local view = HeroBadgeAdvanceView.new()
    Drequire("game.hero.badge.HeroBadgeAdvanceView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function HeroBadgeAdvanceView:initView()
    self.ui.m_btnAdvance:setEnabled(false)

    local winSize = cc.Director:sharedDirector():getIFWinSize()
    if winSize.height <= 1139 then
        self.ui.m_backLine:setPositionY(self.ui.m_backLine:getPositionY() + 80)
        self.ui.m_lbSmallTitle2:setPositionY(self.ui.m_lbSmallTitle2:getPositionY() + 80)
        self.ui.m_itemParent:setPositionY(self.ui.m_itemParent:getPositionY() - 100)
    end
    return true
end

function HeroBadgeAdvanceView:onClickSelect()
    local view = Drequire('game.hero.badge.HeroBadgeAdvanceSelectView'):create(self)
    PopupViewController:addPopupInView(view)
end

function HeroBadgeAdvanceView:onClickAdvance()
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqAdvance(self.m_currentItem.uuid)
end

function HeroBadgeAdvanceView:initPros(array, config, rewardCfg, nextState)
    self.ui.m_btnSelect:setVisible(false)
    self.ui.m_btnAdvance:setEnabled(true)

    self.m_dataArray = array
    self.control = HeroBadgeController:getInstance()
    for i,v in ipairs(array) do
        self.ui["m_nodeBadge" .. i]:setVisible(true)
        self:setNormalPros({
            icon = self.ui["m_badgeIcon" .. i],
            name = self.ui["m_badgeName" .. i],
            level = self.ui["m_badgeLevel" .. i],
            color = self.ui["m_badgeColor" .. i],
            star = self.ui["m_badgeStar" .. i],
            colorEffect = self.ui["m_colorEffect" .. i],
        }, v);
    
        local children = self.ui["m_badgeStar" .. i]:getChildren()
        local pos = self.ui["m_starPos" .. i]:getChildren()
        for i,v in ipairs(children) do
            if pos[i] then
                v:setPosition(cc.p(pos[i]:getPosition()))
                v:setScale(0.5)
            end
        end
    end
    self.m_currentItem = array[1]
    self.m_badgeObj = array[2]

    -- 属性
    local params = {pos = 0, space = 34, bg = true, showAdvance = self.m_currentItem}
    local prosNode, height, prosData = self:createBadgePros(self.m_badgeObj, params)
    self.ui.m_badgePros:removeAllChildren()
    self.ui.m_badgePros:addChild(prosNode)

    -- self:setUpgradeItems(config, rewardCfg)
    -- self:setUpgradeStreng(config)
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqAdvanceItems(self.m_currentItem.uuid)
    self.ui.m_btnAdvance:setEnabled(false)

    self.ui.m_bgStarNor:setVisible(nextState == UpState.StateLevel)
    self.ui.m_bgStarMax:setVisible(nextState ~= UpState.StateLevel)
    if self.ui.m_bgStarMax:isVisible() then
        self.ui.m_badgeLevel1:setPositionY(-9)
    end
end

function HeroBadgeAdvanceView:setUpgradeItems(config, rewardCfg)
    local itemList = {}
    local temp = {}
    table.insert(temp, config.upgrade_id)
    table.insert(temp, rewardCfg[1])
    table.insert(itemList, temp)
    if config.cleanse_id then
        temp = {}
        table.insert(temp, config.cleanse_id)
        table.insert(temp, rewardCfg[2])
        table.insert(itemList, temp)
    end

    for i = 1, 2 do
        if itemList[i] then
            local itemInfo = itemList[i]
            local _itemData = {
                type = 0,
                itemId = itemInfo[1],
                num = tostring(itemInfo[2]),
            }
            self.ui["m_lbItem"..i]:setString(CC_CMDITOA(tonumber(itemInfo[2])))
            LibaoCommonFunc.createDataItemTouchNode({
                itemData = _itemData,
                iconNode = self.ui["m_itemNode" .. i],
                iconSize = 94,
                numLabel = nil,
                beTouch = true,   --默认可以触摸
                })
        else
            self.ui.m_itemNode1:setPositionX(0)
            self.ui.m_itemNodeBg1:setPositionX(0)
            self.ui["m_itemNode" .. i]:setVisible(false)
            self.ui["m_itemNodeBg" .. i]:setVisible(false)
        end
    end
end

function HeroBadgeAdvanceView:setUpgradeStreng(config)
    local itemList = string.split(config.strengNum, ";" )
    if itemList[1] == "nil" then
        return
    end
    self.m_itemIds = {}
    for i=1,2 do
        local items = string.split(itemList[i], "|" )
        local itemId = items[1]
        self.m_itemIds[i] = itemId
        self.ui["m_nodeStreng"..i]:setVisible(items[2]~=nil)
        if items[2] then
            self.ui["m_nodeIcon"..i]:removeAllChildren()
            CCCommonUtilsForLua:createGoodsIcon(itemId,  self.ui["m_nodeIcon"..i], cc.size(50, 50))
            self.ui["m_nodeIcon"..i]:removeChildByTag(GOODS_BG_TAG)
            if #itemList > 1 then
                local direct = i == 1 and -1 or 1
                self.ui["m_nodeStreng"..i]:setPositionX(direct * 150 + 300)
            end
        else
            return
        end
        local userCount = getToolCount(itemId)
        self.ui["m_itemSum"..i]:setString(CC_ITOA_K(userCount)..'/')
        self.ui["m_itemNum"..i]:setString(CC_CMDITOA(tonumber(items[2])))
        local color = tonumber(items[2]) > userCount and  cc.c3b(255,0,0) or cc.c3b(255,255,255)
        self.ui["m_itemSum"..i]:setColor(color)
    end
end

function HeroBadgeAdvanceView:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnAdvance, self.onAdvance, self)
    gNotifierCenter:listen(Events.HeroBadgeOnAdvanceItems, self.onAdvanceItems, self)
end

function HeroBadgeAdvanceView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function HeroBadgeAdvanceView:onAdvance(tbl)
    PopupViewController:call("goBackPopupView")
    local view = Drequire('game.hero.badge.HeroBadgeAdvanceReward'):create(tbl.newHeroBadge)
    PopupViewController:addPopupView(view)
end

function HeroBadgeAdvanceView:onAdvanceItems(tbl)
    local config = {
        strengNum = "",
    }
    local rewardCfg = {}
    if tbl.costArray then
        for index, value in ipairs(tbl.costArray) do
            if index > 1 then
                config.strengNum = config.strengNum .. ";"
            end
            config.strengNum = config.strengNum .. value.itemId .. "|" .. value.itemCount
        end
    end
    if tbl.rewardArray then
        local temp = {"upgrade_id", "cleanse_id"}
        for index, value in ipairs(temp) do
            if tbl.rewardArray[index] then
                config[value] = tbl.rewardArray[index].itemId
                table.insert(rewardCfg, atoi(tbl.rewardArray[index].itemCount))
            end
        end
    end
    self:setUpgradeItems(config, rewardCfg)
    self:setUpgradeStreng(config)
    self.ui.m_btnAdvance:setEnabled(true)
end

function HeroBadgeAdvanceView:onClickGet1()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemIds[1])
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

function HeroBadgeAdvanceView:onClickGet2()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemIds[2])
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

return HeroBadgeAdvanceView
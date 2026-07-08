local Utils = Drequire('game.formationTrain.utils.Utils')

local TradeCaravanAttackResultView = class("TradeCaravanAttackResultView", PopupBaseView)

function TradeCaravanAttackResultView:create(data) 
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face3")
    local view = TradeCaravanAttackResultView.new()
    Drequire("game.TradeCaravan.TradeCaravanAttackResultView_ui"):create(view, 1)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function TradeCaravanAttackResultView:initView(data)
    self.m_data = data
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    if data.success == "1" then
        self.ui.m_nodeWin:setVisible(true)

        self.m_rewardData = {}
        self.m_flyRewardData = {}
        for index, value in ipairs(data.rewards) do
            if value.itemId then
                local temp = {
                    type = "7",
                    value = value,
                }
                local newItem = clone(temp)
                newItem.value.count = value.rewardAdd
                table.insert(self.m_rewardData, newItem)
                table.insert(self.m_flyRewardData, temp)
            else
                local newItem = clone(value)
                newItem.value.count = value.value.rewardAdd
                table.insert(self.m_rewardData, newItem)
                table.insert(self.m_flyRewardData, value)
            end
        end
        self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeGrid, owner = self})
        self.m_gridView:reloadData()
    else
        self.ui.m_nodeLose:setVisible(true)
    end

    local spine = self.m_ctrl:createAnimation("sk_trade_result.atlas", "sk_trade_result.json")
    if spine then
        self.m_spine = spine
        if data.success == "1" then
            self.ui.m_nodeSpine1:addChild(spine)
            self.m_spine:setAnimation(0, "ani1_victory", true)
            -- self.ui.m_spResult1:setVisible(false)
        else
            self.ui.m_nodeSpine2:addChild(spine)
            self.m_spine:setAnimation(0, "ani2_defeat", true)
            -- self.ui.m_spResult2:setVisible(false)
        end
    end

    return true
end

function TradeCaravanAttackResultView:onEnter()
    if self.m_flyRewardData then
        createTableFlyReward(self.m_flyRewardData)
    end
end

function TradeCaravanAttackResultView:onExit()
    
end

function TradeCaravanAttackResultView:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.m_rewardData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = self:createItemNode(self.m_rewardData[dataIdx])
    else
        self:refreshItemNode(cell, self.m_rewardData[dataIdx])
	end
	return cell
end

function TradeCaravanAttackResultView:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData / 5)
end

function TradeCaravanAttackResultView:numberOfGridsInCell(tab)
	return 5
end

local iconCellWidth = 84
function TradeCaravanAttackResultView:gridSizeForTable(tab, idx)
	return iconCellWidth, iconCellWidth + 5
end

function TradeCaravanAttackResultView:createItemNode(reward)
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
    baseNode:setScale(0.84)
    return baseNode
end

function TradeCaravanAttackResultView:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    if iconNode == nil or numLabel == nil then
        return
    end
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
end

function TradeCaravanAttackResultView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function TradeCaravanAttackResultView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function TradeCaravanAttackResultView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function TradeCaravanAttackResultView:onClickDetil(  )
    if self.m_data.battleReport then
        local uid = self.m_data.battleReport.attMailUid
        -- self:call("closeSelf")
        -- PopupViewController:call("removeAllPopupView")
        self.m_ctrl:saveMailId(uid, self.m_data.configId)
        local mailInfo = MailController:call("getMailInfoByMailUid", uid)
        if mailInfo then
            self:call("closeSelf")
            MailController:call("showMailPopupFromAnroid", mailInfo, 1)
        else
            self.m_ctrl:requestMail(uid)
            self:call("closeSelf")
        end
        -- PopupViewController:call("removeLastPopupView")
    end
end

return TradeCaravanAttackResultView
local DiamondDiscountCell = class("DiamondDiscountCell",
    function()
        return cc.Layer:create()
    end
)
DiamondDiscountCell.__index = DiamondDiscountCell

local item_state_not_selected = 0
local item_state_selected = 1
local MSG_DiamondDiscountCell_Touched = "MSG_DiamondDiscountCell_Touched"

function DiamondDiscountCell:create(idx)
    self.DiamondDiscountController = require("game.activity.DiamonDiscount.DiamondDiscountController").getInstance()
    local ret = DiamondDiscountCell.new()
    Drequire("game.activity.DiamonDiscount.DiamondDiscountCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)
    return ret
end

function DiamondDiscountCell:refreshCell(info , idx)
	-- dump(info,"DiamondDiscountCell:refreshCell+++2"..type(info),10)
    self.info = info
    if self.DiamondDiscountController.isNeedShowAnimation then 
        self:showAni()
    end
    for k=1, #info do 
        local rewardNode = self.ui["m_rewardNode"..k]
        rewardNode:setVisible(true)
        local picNode = self.ui["m_itemNode"..k]
        picNode:removeAllChildren() 
        local itemNumLabel = self.ui["m_itemNumLabel"..k]
        local labelDiamond = self.ui["m_labelDiamond"..k]
        labelDiamond:setString(info[k].price)
        self:updateSeletedStaus(k, self.DiamondDiscountController:isItemSelected(info[k].id) and item_state_selected or item_state_not_selected)
        local itemData = { type = 0, itemId = info[k].goods_id, num=info[k].num }
        LibaoCommonFunc.createItemInfoShow(itemData, picNode, 90, nil, itemNumLabel, nil, true)
    end
    for k=#info+1, 4 do 
        local rewardNode = self.ui["m_rewardNode"..k]
        rewardNode:setVisible(false)
    end
end

function DiamondDiscountCell:showAni(  )
    if not self.info then 
        return 
    end
    for k=1, #self.info do 
        local rewardNode = self.ui["m_rewardNode"..k]
        rewardNode:setScale(1.3)
        rewardNode:stopAllActions()
        rewardNode:runAction(cc.Sequence:create(--cc.DelayTime:create(0.0),
            cc.ScaleTo:create(0.3, 1.5, 1.3), cc.ScaleTo:create(0.1, 1.04, 1.3),
            cc.ScaleTo:create(0.1, 0.0, 1.3), cc.ScaleTo:create(0.15, 1.43, 1.3), cc.ScaleTo:create(0.15, 1.3, 1.3) ))
    end
end

function DiamondDiscountCell:isTouchInsideNode(x, y)
    for k=1, 4 do 
        local touchnode = self.ui["m_sprBg"..k]
        local rewardNode = self.ui["m_rewardNode"..k]
        if rewardNode and rewardNode:isVisible() then 
            if touchnode and touchInside(touchnode, x,y) then 
                return true, k 
            end
        end
    end
    return false,nil
end

function DiamondDiscountCell:onTouchBegan(x, y)
    self.touchMoved = true
    local isTouched,nodeIndex = self:isTouchInsideNode(x,y)
    self.touchBeginNode = nil
    if isTouched then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self.touchBeginNodeIndex = nodeIndex
        return true
    end
    return false
end

function DiamondDiscountCell:onTouchMoved(x, y)
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchMoved = true
    end
end

function DiamondDiscountCell:onTouchEnded(x, y)
    if not self.touchMoved and self.touchBeginNodeIndex then
        local isTouched,nodeIndex = self:isTouchInsideNode(x,y)
        if isTouched and nodeIndex == self.touchBeginNodeIndex then 
            local itemIndex = self.info[nodeIndex].id
            local curStatus = self.DiamondDiscountController:getItemSelected(itemIndex)
            local isReachMax = self.DiamondDiscountController:isSelectedReachedMax()
            if isReachMax and curStatus == item_state_not_selected then 
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200706", tostring(self.DiamondDiscountController.maxBuyCountOneTime)))
                return 
            end
            local newStatus = self.DiamondDiscountController:setItemSelected(itemIndex, self.info[nodeIndex])
            self:updateSeletedStaus(nodeIndex, newStatus)
            CCSafeNotificationCenter:postNotification(MSG_DiamondDiscountCell_Touched)
        end
    end
end

function DiamondDiscountCell:updateSeletedStaus(nodeIndex, curStatus)
    -- MyPrint("DiamondDiscountCell:updateSeletedStaus+++", nodeIndex, curStatus )
    local sprHuxiguang = self.ui["m_sprHuxiguang"..nodeIndex]
    local sprKuang = self.ui["m_sprKuang"..nodeIndex]
    local nodeJiaoBiao = self.ui["m_nodeJiaoBiao"..nodeIndex]
    local labelDiscount = self.ui["m_lableJiaoBiao"..nodeIndex]
    local isSelected = curStatus == item_state_selected
    local totalDiscount = self.DiamondDiscountController:getTotalDiamondCost()
    sprHuxiguang:setVisible(isSelected)
    nodeJiaoBiao:setVisible(isSelected)
    sprKuang:setVisible(not isSelected)
    labelDiscount:setString("-"..(100-totalDiscount).."%")
    self:updateBuyDiamond(nodeIndex, isSelected)
end

function DiamondDiscountCell:updateBuyDiamond(nodeIndex,bIsSelected)
    local labelDiamond = self.ui["m_labelDiamond"..nodeIndex]
    if not labelDiamond then 
        return
    end
    if bIsSelected then 
        local totalDiscount = self.DiamondDiscountController:getTotalDiamondCost()
        local discount = totalDiscount/100.0
        local price  = tonumber(self.info[nodeIndex].price)
        local nowPrice = (price*discount)
        labelDiamond:setString((nowPrice))
    else
        labelDiamond:setString(self.info[nodeIndex].price)
    end
end

function DiamondDiscountCell:addParticle(nodeIndex,bAdd)
    local parNode = self.ui["m_parNode"..nodeIndex]
    if not parNode then 
        return 
    end
    parNode:removeAllChildren()
    if bAdd then 
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
        local tblParticles = {"zssd_Glow_2.plist","zssd_Glow_1.plist"}
        for k,vp in pairs(tblParticles) do 
            local particle = ParticleController:call("createParticleForLua", rootPath..vp)
            if particle then 
                parNode:addChild(particle)
            end
        end
    end
end

function DiamondDiscountCell:onMsgDiamondCellTouched()
    local totalDiscount = self.DiamondDiscountController:getTotalDiamondCost()
    for k = 1, #self.info do 
        local nodeJiaoBiao = self.ui["m_nodeJiaoBiao"..k]
        local labelDiscount = self.ui["m_lableJiaoBiao"..k]
        if nodeJiaoBiao and nodeJiaoBiao:isVisible() then
            local totalDiscount = self.DiamondDiscountController:getTotalDiamondCost()
            labelDiscount:setString("-"..(100-totalDiscount).."%")
            self:updateBuyDiamond(k, true)
            self:addParticle(k, true)
        end
    end
end

function DiamondDiscountCell:onEnter()
    registerScriptObserver(self, self.onMsgDiamondCellTouched, MSG_DiamondDiscountCell_Touched)
end

function DiamondDiscountCell:onExit()
    unregisterScriptObserver(self, MSG_DiamondDiscountCell_Touched)
end


return DiamondDiscountCell
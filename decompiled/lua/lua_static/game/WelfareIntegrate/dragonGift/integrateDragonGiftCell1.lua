local integrateDragonGiftCell = class("integrateDragonGiftCell",
    function()
        return cc.Layer:create()
    end
)
integrateDragonGiftCell.__index = integrateDragonGiftCell
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function integrateDragonGiftCell:create(idx)
    -- cclog("use integrateDragonGiftCell1")
    local ret = integrateDragonGiftCell.new()
    Drequire("game.WelfareIntegrate.dragonGift.integrateDragonGiftCell1_ui"):create(ret)
    ret:initOffset()
    return ret
end

function integrateDragonGiftCell:refreshCell(info , idx)

    local urIns = UserRewardController
    self.m_isBlueCell = info.exchangeId == urIns:getExchangeIds()[2]
    local claimNoPayFlag = urIns:isClaimGiftNoPurchaseOpen(self.m_isBlueCell)

    self.info = info
    local rwdData = info.rewards
    local rewardNum = #rwdData
    self.m_rewardNumInt = math.floor((rewardNum -1)/lineNums)
    
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end

    local rwdData1 = info.rewards1
    local rewardNum1 = rwdData1 and #rwdData1 or 0
    if rewardNum1 > 0 and claimNoPayFlag then
        offset = offset + math.floor((rewardNum1 -1)/lineNums) * iconCellWidth
    end

    local deff_offy = 150
    local bg_offset = offset
    
    if claimNoPayFlag then
        bg_offset = bg_offset + deff_offy
        self.ui.m_bg1:setPositionY(5 - deff_offy)
    end
    self.ui.cell_root:setPositionY(claimNoPayFlag and 150 or 0)

    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + bg_offset))
    
    self.ui.m_pLabelDay:setPositionY(self.namePosY + offset)

    -- 奖励物品
    if self.ui.m_iconNode1 then
        self.ui.m_iconNode1:removeAllChildren()
    end

    self:setPart2(claimNoPayFlag)

    self:makeRewards(rwdData,self.ui.m_iconNode,offset,true,claimNoPayFlag)
    if rwdData1 and claimNoPayFlag then
        self:makeRewards(rwdData1,self.ui.m_iconNode1,offset,false,claimNoPayFlag)
    end

    local day = 9401204 + info.myDay
    self.ui.m_pLabelDay:setString(getLang(tostring(day)))

    -- special get
    self:refreshButtonSp(info,urIns:isActOpen(self.m_isBlueCell))

    -- normal get
    self:refreshButton(info,claimNoPayFlag)
end

function integrateDragonGiftCell:_offsetNode( tn,offy )
    local splitLineOriY = tn.m_originY
    if not splitLineOriY then
        splitLineOriY = tn:getPositionY()
        tn.m_originY = splitLineOriY
    end

    tn:setPositionY(splitLineOriY + offy)
end

function integrateDragonGiftCell:setSplitLineOffY( offy )
    self:_offsetNode(self.ui.m_splitLine,offy)
end

function integrateDragonGiftCell:setIconNode1OffY( offy )
    self:_offsetNode(self.ui.m_iconNode1,offy)
end

function integrateDragonGiftCell:setNormalBtnffY( offy )
    self:_offsetNode(self.ui.m_normalBtnNode,offy)
end

function integrateDragonGiftCell:setSpecilBtnffY( offy )
    self:_offsetNode(self.ui.m_getButtonSp,offy)
end

function integrateDragonGiftCell:refreshButtonSp( info,actOpen )
    local btn = self.ui.m_getButtonSp
    btn:setVisible(actOpen)
    btn:setEnabled(false)

    if not actOpen then
        return
    end

    self.ui.m_lblSuper:setString(getLang("9800006"))

    btn.m_needPay = nil
    local buyKey = self.m_isBlueCell and "isBuy1" or "isBuy"
    if not info[buyKey] then
        btn.m_needPay = true
        btn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("9700325")) --激活
        return
    end
    
    self:_refreshButton(info,btn,true)
end

function integrateDragonGiftCell:refreshButton( info,claimNoPayFlag )
    self.ui.m_getButton:setEnabled(false)

    if claimNoPayFlag then
        self:_refreshButton(info,self.ui.m_getButton,false,true)
        return
    end

    -- if self.m_isBlueCell and not self.info.isBuy1 then
    --     self.ui.m_getButton:setEnabled(false)
    --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, "what to show?") --领取
    --     return
    -- end
    local buyKey = self.m_isBlueCell and "isBuy1" or "isBuy"
    if not self.info[buyKey] then 
        self.ui.m_getButton:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("164234")) --领取
        return
    end

    self:_refreshButton(info,self.ui.m_getButton)
end

function integrateDragonGiftCell:_refreshButton( info,btn,isSpecil,forceGet )
    -- local isSpecil = self.m_isBlueCell
    local flagKey = isSpecil and "flag1" or "flag"
    local buyKey = self.m_isBlueCell and "isBuy1" or "isBuy"

    if info[flagKey] == 1 then
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("164236")) --已领取
    else
        if info.currentDay > info.myDay then
            CCCommonUtilsForLua:setButtonTitle(btn, getLang(self.m_isBlueCell and "164234" or "108805")) --已过期
        elseif info.currentDay < info.myDay then
            CCCommonUtilsForLua:setButtonTitle(btn, getLang(self.m_isBlueCell and "164234" or "9401347")) --时间未到
        else

            -- cclog("info[buyKey] is %s %s",info[buyKey],buyKey)
            btn:setEnabled(forceGet or info[buyKey])
            CCCommonUtilsForLua:setButtonTitle(btn, getLang("164234")) --领取
        end
    end
end

function integrateDragonGiftCell:setPart2( isEnable )
    local t_arr = {
        self.ui.m_splitLine,
        self.ui.m_iconNode1,
        self.ui.m_getButtonSp
    }

    for _,v in ipairs(t_arr) do
        v:setVisible(isEnable)
    end
end

function integrateDragonGiftCell:makeRewards( rwdData,iconNode,offset,isFirst,isActOpen )
    iconNode:removeAllChildren()
    local cellOffset = 0
    local rwdDataNum = #rwdData

    local needOffset = self.m_rewardNumInt > 0
    local part1Flag = isFirst and needOffset
    local part2Flag = (not isFirst) and needOffset
    local firstItemY,lastItemY = nil
    for i, reward in ipairs(rwdData) do
        local itemNode = self:createItemNode(reward)
        local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        iconNode:addChild(itemNode)

        if needOffset then
            if i == 1 then
                firstItemY = iconNode:convertToWorldSpace(cc.p(x,y - iconCellWidth/2))
                firstItemY = self.ui.cell_root:convertToNodeSpace(firstItemY).y
            elseif i == rwdDataNum then
                lastItemY = iconNode:convertToWorldSpace(cc.p(x,y - iconCellWidth/2))
                lastItemY = self.ui.cell_root:convertToNodeSpace(lastItemY).y
            end
        end
    end

    if isFirst then
        self:setSplitLineOffY(0)
        self:setIconNode1OffY(0)
        self:setNormalBtnffY(0)
        self:setSpecilBtnffY(0)
    end

    if not isActOpen then
        return
    end

    if part1Flag then
        if firstItemY then
            local delta_y = firstItemY - self.ui.m_normalBtnNode.m_originY
            self:setNormalBtnffY(delta_y)
        end

        if lastItemY then
            local delta_y = lastItemY - self.ui.m_splitLine.m_originY - 25
            self:setSplitLineOffY(delta_y)
        end
    end

    if part2Flag then
        local delta_y = - self.m_rewardNumInt * iconCellWidth
        self:setIconNode1OffY(delta_y)

        if lastItemY then
            local delta_y = firstItemY - self.ui.m_getButtonSp.m_originY - 70
            self:setSpecilBtnffY(delta_y)
        end
    end
end

function integrateDragonGiftCell:createItemNode(reward)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    LibaoCommonFunc.createRewardItemTouchNode({
        reward = reward,
        iconNode = iconNode,
        iconSize = iconCellWidth - 10,
        numLabel = numLabel,
        -- beTouch = true,   默认可以触摸
        touchParentNode = self.info.parent,
        })

    return baseNode
end

function integrateDragonGiftCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    -- self.bg2Size = self.ui.m_bg2:getContentSize()
    self.namePosY = self.ui.m_pLabelDay:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function integrateDragonGiftCell:onGetButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_getButton:setEnabled(false)
    self.info.dataController:getReward(self.info.exchangeId,false)
end


function integrateDragonGiftCell:onSpGetButtonClick( sender,event )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if sender.m_needPay then
        local parentIns = self.info.parentIns
        if parentIns then
            parentIns:tryShowGuidOnBuyBtn()
        end
        
        -- LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
    else
        self.ui.m_getButtonSp:setEnabled(false)
        self.info.dataController:getReward(self.info.exchangeId,true)
    end
end

return integrateDragonGiftCell
-- @Author:fenghaibin 
-- @Date: 2020-08-18
-- @Description: 超级福利礼包Cell
local LibaoGroupShowView = require("game.LiBao.LibaoGroupShowView")
local SuperBenefitsCell = class("SuperBenefitsCell", cc.TableViewCell)
local iconCellWidth = 70
local cellOffset = 10
function SuperBenefitsCell:create()
    local cell = SuperBenefitsCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"SuperBenefitsCell.ccbi",0,nil,true,{"onClickBuyBtn"})
    if cell:initCell() then
    	return cell
    end
end

function SuperBenefitsCell:initCell()
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_newPriceLabel ,hideNodeName = "m_newPriceLabel",parent = self.ui})
    self.itemNodeSize = self.ui.m_itemNode:getContentSize()
    return true
end

function SuperBenefitsCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function SuperBenefitsCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function SuperBenefitsCell:refreshCell( itemData, idx )
    if table.isNilOrEmpty(itemData) then
        return
    end
    self.exchangeData = itemData
    self.ui.m_labelName:setString(getLang(itemData.name))
    self.ui.m_desLabel:setString(getLang(itemData.m_slogan))
    self.ui.m_optionNode:setVisible(false)
    --bg
    local xmlData = CCCommonUtilsForLua:getGroupByKey("super_benefits_bg")
    if not table.isNilOrEmpty(xmlData) then
        local findItem = table.find(xmlData, function(cur)
            return cur.exchange_id == itemData.id
        end)
        if not table.isNilOrEmpty(findItem) then
            local pic = findItem.pic
            local sf = utils.getSafeSpriteFrame( pic, 'SuperBenefits_LibaoBg1.png' )
            self.ui.m_BgSpr:setSpriteFrame(sf)
        end
    end

    -- 奖励物品
    self.ui.m_itemNode:removeAllChildren()
    if itemData.canBuy ~= false then
        local p_arr = string.splitNSep( itemData.item, "|;" )
        local rewardData = {}
        for k,v in ipairs(p_arr) do
            table.insert(rewardData,{
                type = atoi(v[3]),
                itemId = tostring(v[1]),
                num = tostring(v[2]),
            })
        end

        if not table.isNilOrEmpty(itemData.options) then
            local key = LibaoCommonFunc.getGroupIndexById(itemData.id)
            local optionStr = itemData.options[key]
            local opt_arr = string.splitNSep( optionStr, "|;" )
            for k,v in ipairs(opt_arr) do
                table.insert(rewardData,{
                    type = atoi(v[3]),
                    itemId = tostring(v[1]),
                    num = tostring(v[2]),
                })
            end
            self.ui.m_optionNode:removeAllChildren()
            local _node = self:createType100(itemData)
            self.ui.m_optionNode:addChild(_node)
            self.ui.m_optionNode:setVisible(true)
        end
        self:createLibaoItems(rewardData)
    end
    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
  --  CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, newPrice)
    self.ui.m_newPriceLabel:setString(newPrice)
    if self.payButton then 
        local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
        self.payButton:setString(bullionPrice)
    end 

    -- 显示折扣比率
    local percent = atoi(itemData.percent)
	local offNum = 100 - percent / 100
	self.ui.m_percentLabel:setString(string.format("%d", offNum).."% off")
end

function SuperBenefitsCell:createLibaoItems(rewardData)
    local rewardNum = #rewardData
    local viewSize = self.ui.m_itemNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    local c_w = rewardNum * (iconCellWidth + cellOffset)
    viewSize.width = math.min(self.itemNodeSize.width,c_w)
    scrollView:setViewSize(viewSize)
    scrollView:setContentSize(cc.size(c_w,viewSize.height))
    for i, reward in pairs(rewardData) do
        local itemNode = self:createItemNode(reward)
        local x = cellOffset + iconCellWidth * 0.5 + (i-1) * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5
        itemNode:setPosition(cc.p(x, y))
        scrollView:addChild(itemNode)
    end
    self.ui.m_itemNode:setContentSize( viewSize )
    self.ui.m_itemNode:addChild(scrollView)
end

function SuperBenefitsCell:createType100(itemData)
    local baseNode = cc.Node:create()
    -- 更多组合按钮
    local groupMoreBtn = LibaoGroupShowView.createGetMoreGroupBtn(0)
    baseNode:addChild(groupMoreBtn)
    groupMoreBtn:setEnabled(true)
    groupMoreBtn:addHandleOfControlEvent(function(eventName,sender)
        local path = "game.LiBao.LibaoGroupMoreListView"
        local groupMoreView = Drequire(path):create(itemData)
        PopupViewController:addPopupView(groupMoreView)
    end, CCControlEventTouchUpInside)
    CCCommonUtilsForLua:call("setButtonTitle", groupMoreBtn, getLang("9450001"))
    return baseNode
end

function SuperBenefitsCell:createItemNode(reward)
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

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 12, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth-10, nil, numLabel, nil, true)

    return baseNode
end

-- 更新礼包显示时间
function SuperBenefitsCell:updateLibaoTime()
    local lastTime = self:getLibaoLeftTime()
    self.ui.m_timeLabel:setString(format_time(lastTime))
end

function SuperBenefitsCell:update()
    if self.exchangeData and self.exchangeData.id ~= - 1 then
        self:updateLibaoTime()
    end
end

function SuperBenefitsCell:getLibaoEndTimeStamp(  )
    return self.exchangeData["end"]
end

function SuperBenefitsCell:getLibaoLeftTime(  )
    local curTime = self.exchangeData.serverTimeFlag and utils.timeNow(  ) or getWorldTime()
    local lastTime = 0
    local te = self:getLibaoEndTimeStamp()
    if self.exchangeData.time > 0 and not self.m_redirectGetEndTimeFlag then
        local gapTime = te - curTime
        local count = math.floor(gapTime/(self.exchangeData.time*3600))
        lastTime = te - self.exchangeData.time*3600*count - curTime
    else
        lastTime = te - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end
    return lastTime
end

function SuperBenefitsCell:onClickBuyBtn()
	local pkgId = self.exchangeData.id
	LiBaoController.getInstance():callPayment(pkgId)
end

return SuperBenefitsCell
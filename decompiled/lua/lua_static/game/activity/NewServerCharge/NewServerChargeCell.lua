local NewServerChargeCell = class("NewServerChargeCell", cc.TableViewCell)

function NewServerChargeCell:create()
    local cell = NewServerChargeCell.new()
    utils.getExtendClass("Template_ui"):create(cell, "NewServerChargeCell.ccbi", 0, nil,true,
    {'onClickBuy'})
    -- cell.ui.m_btnBuy:setSwallowsTouches(false)
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = cell.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = cell.ui,fontSize = 36})
    return cell
end

function NewServerChargeCell:ctor()
    self.mgr = require("game.activity.NewServerCharge.NewServerChargeMgr").getInstance()
end

function NewServerChargeCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_lblTitle1:setString(getLang("351396", info.num))
    
    if info.hasBuy == "2" then
       -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang("351398"))
        self.ui.m_pLabelPrice:setString(getLang("351398"))
        if self.payButton then 
            self.payButton:setString(getLang("351398"),false )
        end 
    else
        local itemData = LiBaoController.getInstance():getGoldExchangeItemById(info.giftId)
        if not itemData then
            Dprint("gift not found", info.giftId)
            return
        end
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        local btnStr = info.hasBuy == '0' and getLang('351397') or newPrice
       -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnStr)
        self.ui.m_pLabelPrice:setString(btnStr)
        if self.payButton then
            local  bullionPrice = math.ceil(tonumber( itemData.dollar or 0))
            local btnStr = info.hasBuy == '0' and getLang('351397') or bullionPrice
            self.payButton:setString(btnStr,  not (info.hasBuy == '0') )
        end 
    end

    self.ui.m_btnBuy:setEnabled(info.hasBuy == '1')

    local configData = self.mgr:getGiftConfig(info.giftId)
    local path = string.format("%s.png", configData.image)
    local sf = CCLoadSprite:call("loadResource", path)
    if sf then
        self.ui.m_sp:setSpriteFrame(sf)
    end

    local rwdData = {}
    local startPosx = 0
    local itemTbl = string.splitNSep(info.hotItem, ';,')
    for _,v in ipairs(itemTbl) do
        local firstItem_cp = utils.getExtendClass( 'itemComponent' ):create(nil, '1', v[1])
        local iconName = firstItem_cp:getIcon()
        table.insert(rwdData, { 
            ["icon"] = iconName,
            ["num"] = v[2],
        })
    end
    self.ui.m_nodeNew:removeAllChildren()
    for idx, data in ipairs(rwdData) do
        if math.mod(idx, 4) == 0 then
            startPosx = 10
        end
        local twidth = 80
        local numLabel = cc.Label:createWithSystemFont(data.num , "Helvetica", 18, cc.size(0.0,0))
        numLabel:setColor(cc.c3b(255, 228, 0))
        numLabel:setAnchorPoint(ccp(0, 0.5))
        local pos_y = idx > 3 and -30 or 5
        numLabel:setPosition(-twidth-startPosx+2, pos_y)
        self.ui.m_nodeNew:addChild(numLabel)
        startPosx = startPosx + twidth
        local icon = CCLoadSprite:createSprite(data.icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        icon:setAnchorPoint(ccp(1, 0.5))
        icon:setPosition(-startPosx, pos_y)
        self.ui.m_nodeNew:addChild(icon)
        startPosx = startPosx + 55
    end
end

function NewServerChargeCell:onClickBuy()
    -- self.ui.m_btnBuy:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.info.giftId)
end 

return NewServerChargeCell
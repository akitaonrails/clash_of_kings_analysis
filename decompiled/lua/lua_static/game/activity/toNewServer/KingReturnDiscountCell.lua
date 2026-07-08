
local KingReturnDiscountCell = class("KingReturnDiscountCell",
    function()
        return cc.Layer:create()
    end
)
KingReturnDiscountCell.__index = KingReturnDiscountCell
function KingReturnDiscountCell:create (idx)
    local ret = KingReturnDiscountCell.new()
    Drequire("game.activity.toNewServer.KingReturnDiscountCell_ui"):create(ret)
    return ret
end

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function KingReturnDiscountCell:refreshCell (itemData, idx)
    -- dump(itemData,"KingReturnDiscountCell:refreshCell+++",10)
    self.itemData = itemData
    self.ui.m_labelBought:setString(getLang("169108"))
    self.ui.m_labelBought:setVisible(false)
    self.ui.m_labelBuyLimit:setString(getLang("9200216"))
    if itemData.name ~= nil then 
        self.ui.m_labelName:setString(getLang(itemData.name))
    else
        self.ui.m_labelName:setString(getLang(itemData.titleDialog))
    end
    self.ui.m_labelName:setColor(cc.c3b(175, 146, 93))
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_parNode:removeAllChildren()
    self.ui.m_labelDescription:setVisible(false)

    local spr = nil
    local icon = CCLoadSprite:call("getSF", itemData.iconImage)
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite", itemData.iconImage)
    else
        dump(itemData.iconImage, "error:KingReturnDiscountCell icon is not found+++")
        spr = CCLoadSprite:call("createSprite", "bigSell_kai.png")
    end

    if spr then 
        spr:setScale(0.8)
        self.ui.m_iconNode:addChild(spr)
    end

    if itemData.particles then 
        for k,v in pairs(itemData.particles) do
            if k == "bottom" then 
                for kb, vb in pairs(v) do
                    local particle = ParticleController:call("createParticle", vb) --箱子背景粒子特效
                    if particle then
                        self.ui.m_parNode:addChild(particle)
                    end
                end
            elseif k == "top" then
                for kt, vt in pairs(v) do
                    local particle = ParticleController:call("createParticle", vt) --箱子上的星星粒子特效
                    if particle then
                        self.ui.m_iconNode:addChild(particle)
                    end
                end
            end
        end
    end

    -- 支付价格
    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, newPrice)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCheck, getLang("115018"))
    if itemData.canBuy ~= nil and itemData.canBuy == false then
        self.ui.m_buyButton:setVisible(false)
        self.ui.m_btnCheck:setVisible(true)
    else
        self.ui.m_buyButton:setVisible(true)
        self.ui.m_btnCheck:setVisible(false)
    end

    -- 中间的描述信息
    self.ui.m_labelDescription:setColor(cc.c3b(143,132,114))
    self.ui.m_labelDescription:setString(LibaoCommonFunc.getItemLangDes(itemData))
    if itemData.canBuy ~= nil and itemData.canBuy == false then
        self.ui.m_labelBought:setVisible(true)
        self.ui.m_labelDescription:setVisible(false)
    else
        self.ui.m_labelBought:setVisible(false)
        self.ui.m_labelDescription:setVisible(true)
    end
end


function KingReturnDiscountCell:onEnter()
    -- dump("KingReturnDiscountCell:onEnter+++")
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function KingReturnDiscountCell:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function KingReturnDiscountCell:payFinished()
    -- dump(self.currentPayId, "KingReturnDiscountCell:payFinished+++ "..self.itemData.id)
    if self.currentPayId then
        self.currentPayId = nil
        self.itemData.canBuy=false
        self:refreshCell(self.itemData, nil) 
    end
end

function KingReturnDiscountCell:onTouchBegan(x, y)
    -- dump(" KingReturnDiscountCell:onTouchBegan ~~~~~ ")
    self.touchType = nil
    if touchInside(self.ui.m_pNodeTouchArea, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchType = 1
        return true
    end
    return false
end

function KingReturnDiscountCell:onTouchMoved(x, y)
    -- dump(" KingReturnDiscountCell:onTouchMoved ~~~~~ ")
    if self.touchType == 1 and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchType = nil
    end
end

function KingReturnDiscountCell:onTouchEnded(x, y)
    -- dump(" KingReturnDiscountCell:onTouchEnded ~~~~~ ")
    if self.itemData and self.itemData.canBuy ~= nil and self.itemData.canBuy == false then
        return
    end
    if self.touchType == 1 then
        if touchInside(self.ui.m_pNodeTouchArea, x, y) == true then
            local view = Drequire("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView"):create(self.itemData.item)
            PopupViewController:addPopupView(view)
        end
        self.touchType = nil
    end
end

function KingReturnDiscountCell:onBuyButtonClick()
    self.currentPayId = self.itemData.id
    dump(self.currentPayId,"KingReturnDiscountCell:onBuyButtonClick+++")
    LiBaoController.getInstance():callPayment(self.itemData.id)
end

--在邮件列表中查看具体购买信息
function KingReturnDiscountCell:onCheckButtonClick()
    UIComponent:call("onMailClick", nil)
end

return KingReturnDiscountCell



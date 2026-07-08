--新兵起航 礼包界面



local LibaoViewSupper = Drequire("game.LiBao.LibaoCommonView_V1")
local NewArmyLibaoGroupBuyView = class('NewArmyLibaoGroupBuyView',LibaoViewSupper)

function NewArmyLibaoGroupBuyView:create( param,uiIns,libaoList,lot_data )
  
    return self:pre_create(param,uiIns,libaoList,lot_data)
end



function NewArmyLibaoGroupBuyView:initDownNodeInfo()
  
   -- self.m_titleSpr:setVisible(false)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_GoldAdCommonCellDown.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("LibaoCommonView loadccb Lua_GoldAdCommonCell error")
        return false
    end
     

    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = nodeccb,hideNodeName = "m_pNodeBPayRoot",parent = self,fontSize = 36})

    if  self.payButton then 
        self.m_down_nodeccb = self.payButton
        self.payButton:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
        self:addChild(self.payButton)
    else 
        self.m_down_nodeccb = nodeccb
        self.m_down_nodeccb:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
        self:addChild(nodeccb)
    end 

    -- self:addChild(nodeccb)
    -- self.m_down_nodeccb = nodeccb
   -- nodeccb:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
    local downHeight = self.m_nodeBuy:getContentSize().height

    if self.showType == 2 then
        -- 瀑布流方式，增加查看更多按钮
        local baseNode = cc.Node:create()
        self.m_nodeBuy:addChild(baseNode)
        baseNode:setPosition(cc.p(320, 130))

        local pic = CCLoadSprite:call("createSprite", "Activities_frame05.png")
        baseNode:addChild(pic)
        local txt = cc.Label:create()
        txt:setString(getLang("115331"))
        txt:setSystemFontSize(22)
        baseNode:addChild(txt)
        local menuItem = cc.ControlButton:create()
        menuItem:setPreferredSize(cc.size(150, 35))
        menuItem:setEnabled(true)
        menuItem:addHandleOfControlEvent(function(eventName,sender)
            self:onTouchMoreBtn()
        end, CCControlEventTouchUpInside)
        baseNode:addChild(menuItem)

        downHeight = downHeight + 56
    end
    local adHeight = self.m_param.adSize.height or 570
    local listHeight = self.viewSize.height + self.m_infolistNode:getPositionY() - adHeight - downHeight
    self.m_infolistNode:setContentSize(cc.size(self.viewSize.width, listHeight))
    self:addTableViewBg()
    self:applyMidLocalization()
    local img = CCLoadSprite:call("createScale9Sprite", "Hospital_an.png")
    img:setContentSize(cc.size(self.viewSize.width, listHeight))
    img:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))
    self.m_infolistNode:addChild(img, -1)

    if self.showType ~= 2 then
        local touchLayer = cc.Layer:create()
        self.m_infolistNode:addChild(touchLayer, -1)
        touchLayer:setContentSize(cc.size(self.viewSize.width, listHeight))
        touchLayer:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))

        local function onTouch(eventType, x, y)  
            if eventType == "began" then  
                -- 只为了吞消息，避免上下滑动时还左右滑动。。
                return self:onTouchBegan(x, y)
            end
        end
        touchLayer:setTouchEnabled(true)
        touchLayer:registerScriptTouchHandler(onTouch)
        touchLayer:setSwallowsTouches(true)
    end
end


return NewArmyLibaoGroupBuyView
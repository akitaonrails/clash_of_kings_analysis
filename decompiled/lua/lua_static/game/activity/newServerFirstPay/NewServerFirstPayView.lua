local NewServerFirstPayView = class("NewServerFirstPayView",function() 
    return PopupBaseView:create()
end)

function NewServerFirstPayView:create()
    local view = NewServerFirstPayView.new()
    
   

    CCLoadSprite:call("loadDynamicResourceByName", "newServerFirstPay")
    CCLoadSprite:call("doResourceByCommonIndex", 666, true)

    --local viewSize = GlobalDataCtr.setViewCokPaymentLayerSize(getWinSize(),66)
    utils.getExtendClass( "Template_ui" ):create(view,"NewServerFirstPayView.ccbi",0,nil,true,{"onPayBtnClick", "onClickPreview"})

    GlobalDataCtr.setViewCokPayment(true,{
        offestY = 75,
        rootNode = view.ui.m_baseNode
    })
    
    GlobalDataCtr.setViewCokPaymentLayerOffestY( view.ui.m_baseNode, -75)
    if view:initView() then
        return view
    end
end

function NewServerFirstPayView:initView(index, firstPopUp)

    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodeBuyInfo ,hideNodeName = "m_pNodeBuyInfo",parent = self.ui})
    self.m_newServerFirstPayId = "767807"
    -- self.m_newServerFirstPayId = "765752"
    local goldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    self.itemData = goldExchangeList[self.m_newServerFirstPayId]
    dump(self.itemData, "NewServerFirstPayView itemData is:")

    self.ui.m_pLabelDes:setString(getLang(self.itemData.m_slogan))
    if self.itemData == nil then
        return false
    end
    registerTouchHandler(self)
    self:setTitleName(getLang("9460038"))
    self:initLibaoData()
    self.m_heroId = "53594"
    if self.m_heroId then
        self.ui.m_pHeroNode:setVisible(true)
        local bgPic = CCCommonUtilsForLua:getPropById(tostring(self.m_heroId), "pic") .. ".png"
        local cf = CCLoadSprite:call("getSF",bgPic)
        if cf ~= nil then
            self.ui.m_pHeroIcon:setSpriteFrame(cf)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_pHeroIcon, 60, true)
        end

        self.ui.m_pPreViewLbl:setString(getLang("132146")) --132146=预览
    end

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_nodeBuy:setPositionY(self.ui.m_nodeBuy:getPositionY() + Cocos_iPhoneXBottomSpace)
    end
    return true
end

function NewServerFirstPayView:initLibaoData( )
    local itemData = self.itemData
    if itemData.popup_image ~= "envelope_gift" then
        self.ui.m_desLabel:setVisible(true)
        self.ui.m_desLabel:setString(getLang("101237"))
    else
        self.ui.m_desLabel:setVisible(false)
    end
    self.ui.m_getGoldNumText:setString(itemData.gold_doller)

    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    self.ui.m_newDownPriceLabel:setString(newPrice)

    local oldPrice = LuaController:call("getDollarString", itemData.oldprice, "")
    self.ui.m_oldDownPriceLabel:setString(oldPrice)
    if  self.payButton then 
        self.payButton:setString( math.ceil(tonumber(itemData.dollar or 0)))
    end 
    local width_1 = self.ui.m_newDownPriceLabel:getContentSize().width
    local width_2 = self.ui.m_oldDownPriceLabel:getContentSize().width
    local width_max = 140
    local width_max_2 = 140
    if width_1 > width_max or width_2 > width_max then
        self.ui.m_oldDownPriceLabel:setScale(width_max_2/width_2)
        self.ui.m_newDownPriceLabel:setScale(width_max/width_1)
    end

    local size = self.ui.m_oldPriceSign:getContentSize()
    local lblSize = self.ui.m_oldDownPriceLabel:getContentSize()
    lblSize.width = lblSize.width * self.ui.m_newDownPriceLabel:getScale()
    self.ui.m_oldPriceSign:setScaleX(lblSize.width/size.width)
     
    self.ui.m_labelBaseNode:setLocalZOrder(120)
    local animaObj1 = utils.createSpine( 'face_newServerFirstPay', 'animation')
	if animaObj1 then
		self.ui.m_bgNode:removeAllChildren()
      --  animaObj1:setScale(0.9)
		self.ui.m_bgNode:addChild(animaObj1)
       -- self.ui.m_bgNode:setPosition(cc.p(320, 639))
	end
    
    for index=  1,3 do 
        local animaObj1 = utils.createSpine( 'face_newServerFirstPay'..index, 'animation')
        if animaObj1 then
         --  animaObj1:setScale(0.9)
            self.ui.m_bgNode:addChild(animaObj1)
           -- self.ui.m_bgNode:setPosition(cc.p(320, 639))
        end
    end 

    local iconNodeList = {}
    local posList = {}
    local numList = {}
    for i = 1, 7 do
        iconNodeList[i] = self.ui["m_node"..i]
        iconNodeList[i]:setLocalZOrder(99)
        posList[i] = cc.p(iconNodeList[i]:getPosition())
        -- 数量背景

        -- local ball = utils.createSpine( 'face_newServerFirstPay_ball', 'animation')
        -- if ball then
        --     self.ui.m_labelBaseNode:addChild(ball)
        --     ball:setPosition(cc.p(posList[i].x, posList[i].y))
        -- end
        
        local itembg = CCLoadSprite:call("createScale9Sprite", "Common666_wupin_BG.png")

        if i== 1 then 
            itembg:setContentSize(cc.size(100, 100))
        else 
            itembg:setContentSize(cc.size(88, 88))
        end
     
        itembg:setLocalZOrder(0)
        itembg:setPosition(cc.p(posList[i].x, posList[i].y -2))
        self.ui.itemBGNode:addChild(itembg)

        local bg = CCLoadSprite:call("createScale9Sprite", "Common666_xinxiBG_03.png")
    
        bg:setLocalZOrder(120)
        if i== 1 then 
            bg:setPosition(cc.p(posList[i].x, posList[i].y - 35))
            bg:setContentSize(cc.size(100, 24))
        else 

            bg:setPosition(cc.p(posList[i].x, posList[i].y - 28))
            bg:setContentSize(cc.size(80, 24))
        end 
        self.ui.m_labelBaseNode:addChild(bg)
    end

    -- 数量label
    for i = 1, 7 do
        local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        numLabel:setColor(cc.c3b(254, 255, 217))
        numLabel:setAnchorPoint(cc.p(1, 0.5))
        numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
        if i== 1 then 
            numLabel:setPosition(cc.p(posList[i].x +43, posList[i].y - 36))
        else 
            numLabel:setPosition(cc.p(posList[i].x +39, posList[i].y - 28))
        end 
      
      
        numLabel:setLocalZOrder(121)
       
        
        self.ui.m_labelBaseNode:addChild(numLabel)
        numList[i] = numLabel
    end

    local itemList = string.splitNSep( itemData.item, "|;" )
    local _iconNode = iconNodeList[1]
    local itemInfo = itemList[1]
    if itemInfo then 
        
        local _itemData = {
            type = 0,
            itemId = itemInfo[1],
            num = tostring(itemInfo[2]),
        }
        numList[1]:setString(CC_CMDITOA(tonumber(itemInfo[2])))
        LibaoCommonFunc.createDataItemTouchNode({
            itemData = _itemData,
            iconNode = _iconNode,
            iconSize = 94,
            numLabel = nil,
            beTouch = true,   --默认可以触摸
            })

            
      --  _iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    end

    local equipmentList = string.splitNSep( itemData.equipment, "|;" )
    for i = 2, 7 do
        local _iconNode = iconNodeList[i]
        local equipInfo = equipmentList[i - 1]
        if equipInfo then
        
            local _itemData = {
                type = 1,
                itemId = equipInfo[1],
                num = tostring(equipInfo[2]),
            }
            numList[i]:setString(CC_CMDITOA(tonumber(equipInfo[2])))

            LibaoCommonFunc.createDataItemTouchNode({
                itemData = _itemData,
                iconNode = _iconNode,
                iconSize = 78,
                numLabel = nil,
                beTouch = true,   --默认可以触摸
                })
           -- _iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
        end
    end
end

-- 更新礼包显示时间
function NewServerFirstPayView:updateLibaoTime()
    local lastTime = nil
    local curTime = self.itemData.serverTimeFlag and utils.timeNow(  ) or getWorldTime()
    local lastTime = 0
    local te = self.itemData["end"]
    if self.itemData.time > 0 and not self.m_redirectGetEndTimeFlag then
        local gapTime = te - curTime
        local count = math.floor(gapTime/(self.itemData.time*3600))
        lastTime = te - self.itemData.time*3600*count - curTime
    else
        lastTime = te - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end

    self.ui.m_timeLabel:setString(format_time(lastTime))
end

function NewServerFirstPayView:update()
    if self.itemData.id ~= - 1 then
        self:updateLibaoTime()
    end
end

function NewServerFirstPayView:onPayFinished( ref )
    self.ui.m_onPayBtn:setEnabled(true)
    local itemId = ref:getCString()
    if itemId ~= self.m_newServerFirstPayId then
        return
    end
    self:call("closeSelf")
end

function NewServerFirstPayView:onPayBtnClick()
    dump("NewServerFirstPayView:onPayBtnClick ~~~~~")
    self.ui.m_onPayBtn:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.itemData.id, 10)
end

function NewServerFirstPayView:onEnter()
    -- for i= 1, 100 do
    --     self:getScheduler():unscheduleScriptEntry(i)
    -- end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    dump(self.m_entryId, "NewServerFirstPayView onEnter self. m_entryId is: ")
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
end

function NewServerFirstPayView:onExit()
    dump("NewServerFirstPayView onExit ")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    self.m_entryId = nil
    GlobalDataCtr.setViewCokPayment(false)
end

function NewServerFirstPayView:onClickPreview()
    local lua_path = "game.hero.NewUI_v2.HeroMainView"
    local datalist =
    {
        [1] = self.m_heroId
    }
    local view = Drequire(lua_path):create(self.m_heroId, datalist, true, true)
    PopupViewController:call("removeLevel4PopupView")
    PopupViewController:addPopupInView(view)
end

return NewServerFirstPayView

--圣诞特惠 礼包cell
local ChristmasSale2021GiftCell = class("ChristmasSale2021GiftCell", function()
    return CCTableViewCell:new() 
end)
function ChristmasSale2021GiftCell:initCell()
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()

    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})

end
function ChristmasSale2021GiftCell:create()
    local view = ChristmasSale2021GiftCell.new()
    Drequire("game.activity.ChristmasSale2021.ChristmasSale2021GiftCell_ui"):create(view, 0)
    view:initCell()
    return view
end


function ChristmasSale2021GiftCell:refreshCell( info ,idx)
    self.index = tonumber(info.index)
    self.gradeIndex =  info.gradeIndex
    self.order = idx + 1
    self.rewardId = info.giftId
    local bgName = self.ctrl:getGiftBg(info.giftId)
    local sf = CCLoadSprite:call("getSF", bgName..".png")
    self.ui.m_sprBG:setSpriteFrame(sf)
    --礼包信息
    self.ui.m_btnGet:setVisible(info.type == "1")
    self.ui.m_nodeGift:setVisible(info.type == "2")
    --是否免费
    local btnText = ""
    local descTxt = ""
    local receiveTimes = tonumber(info.receiveTimes)
    local limitTimes = tonumber(info.limitTimes or -1)
    local isCanReward = limitTimes == -1 or receiveTimes < limitTimes
    local isUnLock =  self.ctrl.totalPoints >= tonumber(info.unlockPoints)
    self.ui.m_nodeItem:removeAllChildren()
    if info.type == "1" then
       self.ui.m_lbDi:setVisible(true)
       descTxt = getLang("9461769",info.unlockPoints)
        --按钮
        btnText = isCanReward == true and  "101313" or "101312"
        self.ui.m_btnGet:setEnabled( isUnLock and isCanReward ) 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang(btnText))
        self:createFreeItem()
    else
        local giftData = LiBaoController.getInstance():getGoldExchangeItemById(info.giftId)
        self.giftData = giftData
        if table.isNilOrEmpty(giftData) then
         --  CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang("169108"))
           self.ui.m_pLabelPrice:setString(getLang("169108"))
           if  self.payButton then 
            self.payButton:setString(getLang('169108'),false)
          end 

           self.ui.m_btnBuy:setEnabled(false)
           self.ui.m_lbDi:setVisible(false)
           self.ui.m_nodeExtra:setVisible(false)
           return
        end
        self:createGiftItem(giftData)
        descTxt = getLang(giftData.name)
        --按钮
        local price =  LuaController:call("getDollarString", giftData.dollar, giftData.product_id)
        --CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, price) 
        if  self.payButton then 
            local  bullionPrice = math.ceil(tonumber(giftData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 

        self.ui.m_pLabelPrice:setString(price)
        self.ui.m_btnBuy:setEnabled(isUnLock  and isCanReward)
        --限购次数
        self.ui.m_lbLimit:setVisible( limitTimes > 0)
      
        self.ui.m_lbLimit:setString(getLang("9461725",limitTimes))
        
        -- 特殊道具
       self.ui.m_nodeExtra:setVisible(info.extraItem ~= nil)
       self.ui.m_lbExtra:setString("x"..info.extraItem.itemNum)
       self.ui.m_extraItem:removeAllChildren()
       local itemData = {type = 0,itemId = info.extraItem.itemId}
       LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_extraItem, 38, nil, nil, nil, true)
       self.ui.m_extraItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    end
    self.ui.m_lbDesc:setString(descTxt)
end

function ChristmasSale2021GiftCell:createFreeItem(ref)
    if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
		
        local rewardData = arrayToLuaTable(reward)
        if not table.isNilOrEmpty(rewardData) then
           self:createItem(rewardData,"1")
        end
    end
    
end
function ChristmasSale2021GiftCell:createGiftItem(giftData)
    if  table.isNilOrEmpty(giftData) then return end
    local tempData = string.splitNSep( giftData.item, "|;" )
    local itemData = {}
    for k,v in ipairs(tempData) do
        local data = {
            type = v[3] or "7",
            value = {
                id = v[1],
                num = v[2] or "1"
            }
        }
        table.insert(itemData,data)
    end
    self:createItem(itemData,"2")
end

function ChristmasSale2021GiftCell:createItem(data,type)
    local row = 2
    local size =90
    local column = math.ceil( #data/row )
    local width = column * size
    local height = row*size
    for i,v in ipairs(data) do
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(v)
        item:setAnchorPoint(ccp(0.5, 0.5))
        item:setScale(1.1)
        self.ui.m_nodeItem:addChild(item)
       
        local y =  - math.floor((i-1) / column)  * size
        local x =  (math.floor((i-1) % column) + 1) * size
        item:setPosition(ccp(x,y))
    end
    local nodeY = type == "1" and 205 or 225
    self.ui.m_nodeItem:setPosition(ccp(580-width,nodeY))

end

function ChristmasSale2021GiftCell:onEnter()
    registerScriptObserver(self, self.createFreeItem, "MSG_GET_REWARD_DETAIL_BACK")
end

function ChristmasSale2021GiftCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function ChristmasSale2021GiftCell:onClickBtnBuy()
    self.ui.m_btnBuy:setEnabled(false)
    if not table.isNilOrEmpty(self.giftData) then
        LiBaoController.getInstance():callPayment(self.giftData.id)
    end
    
end
function ChristmasSale2021GiftCell:onClickBtnGet()
    self.ui.m_btnGet:setEnabled(false)
    self.ctrl:reqFreeReward(self.gradeIndex,self.index,self.order)
end


return ChristmasSale2021GiftCell

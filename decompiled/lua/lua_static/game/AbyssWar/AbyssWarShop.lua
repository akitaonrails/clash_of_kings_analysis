
--兑换商店

local BaseShop = Drequire('game.activity.SmashGoldCoins.SmashGoldCoinsShop')
local AbyssWarShop = class('AbyssWarShop', BaseShop)


function AbyssWarShop:ctor(mallId)
    utils.getExtendClass( "Template_ui" ):create(self,"AbyssWarShop.ccbi",0,nil,true,
    {"onCloseButtonClick","onGoMainView"})
	self:initView(mallId)
    self:registerTouchFuncs()
end

function AbyssWarShop:initView(mallId)
    local res = BaseShop.initView(self, mallId)
    self.ui.m_titleTxt:setString(getLang('52793110'))--351402=兑换商店
    
      --self.ctl = require("game.activity.luckycat.LuckyCatController").getInstance()
    
    -- if self.entry then
    --   unscheduleLuaScriptFunc(self.entry)
    --   self.entry = nil
    -- end
    -- self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    -- self:updateTime()
    self.rushtime = 0
    local nowTime = getTimeStamp()
    if AbyssWarController:getInstance().activityEndTime then 
        self.rushtime =  tonumber(AbyssWarController:getInstance().activityEndTime)/1000 - nowTime
    end 
    

    if self.rushtime  and self.rushtime > 0 then
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
        self:updateTime()
    end


    return res
end



function AbyssWarShop:onTouchBegan(x, y)
  
    return true
end

function AbyssWarShop:onTouchMoved(x, y)
end

function AbyssWarShop:onTouchEnded(x, y)
   
end


function AbyssWarShop:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_abyss_war_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function AbyssWarShop:onExit()
    unregisterScriptObserver(self, "on_abyss_war_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)

     if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
     end
end

function AbyssWarShop:updateTime()
  --182078=剩余时间:{0}
  if self.rushtime >= 0 then
        self.ui.m_pLabelTime:setString(getLang("133106", CC_SECTOA(self.rushtime)))
        self.rushtime = self.rushtime - 1
  else
        if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
        end
  end
end

function AbyssWarShop:onCloseButtonClick()
    self:closeSelf()
end

function AbyssWarShop:onGoMainView()
      self:closeSelf()
end 

function AbyssWarShop:getRewardItemId()
    -- 道具Id
    return "36013921"
end

function AbyssWarShop:resetTicketIcon()
    local rewardItemId = self:getRewardItemId()
    self.ui.m_rewardItemSpr:setVisible(false)
    
    
    local itemData = {itemId = rewardItemId, type = 0}
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pNodeItem, 48, nil, nil, nil, true)
	self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

   
end

function AbyssWarShop:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
    -- sort
    table.sort(shopTbl, function (a,b)
        -- 买完的排到最后
        local a_canBuyNum = a:getAllCanBuyNum()
        local a_canBuy = a_canBuyNum>0
        local a_hasBuyNum = a:getHasBuyNum()
        local a_max = a_canBuy and a_hasBuyNum>=a_canBuyNum
        local b_canBuyNum = b:getAllCanBuyNum()
        local b_canBuy = b_canBuyNum>0
        local b_hasBuyNum = b:getHasBuyNum()
        local b_max = b_canBuy and b_hasBuyNum>=b_canBuyNum
        if (a_max or b_max) and not (a_max and b_max) then
            if a_max then
                return false
            end
            return true
        end
        if a.m_info.order == b.m_info.order then
            return tonumber(a.m_info.targetId) < tonumber(b.m_info.targetId)
        else
            return a.m_info.order < b.m_info.order
        end
    end)
    self:refreshView(shopTbl)
end

function AbyssWarShop:onCleanup()
    
end

function AbyssWarShop:updateView()
    self:resetTicketNum()
     gNotifierCenter:trigger("AbyssWarShopCell_update",self.totalNum)
end



function AbyssWarShop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.AbyssWar.AbyssWarShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx,self.totalNum)
    return cell
end

function AbyssWarShop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 3) or 3
end

function AbyssWarShop:numberOfGridsInCell()
    return 3
end

function AbyssWarShop:gridSizeForTable()
    return 208, 260
end

function AbyssWarShop:resetTicketNum()
    local rewardItemId = self:getRewardItemId()
    local currComp1 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,rewardItemId)
    self.totalNum = currComp1:getNum()
    self.ui.m_rewardICoinNum:setString(self.totalNum)
end

return AbyssWarShop

--兑换商店

local BaseShop = Drequire('game.activity.SmashGoldCoins.SmashGoldCoinsShop')
local LuckyCatShop = class('LuckyCatShop', BaseShop)


function LuckyCatShop:ctor(mallId)
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyCatShop.ccbi",0,nil,true,
    {"onCloseButtonClick","onGoMainView"})
	self:initView(mallId)
    self:registerTouchFuncs()
end

function LuckyCatShop:initView(mallId)
    local res = BaseShop.initView(self, mallId)
    self.ui.m_titleTxt:setString(getLang('351402'))--351402=兑换商店
    
      self.ctl = require("game.activity.luckycat.LuckyCatController").getInstance()
    
    
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    self:updateTime()
    return res
end



function LuckyCatShop:onTouchBegan(x, y)
  
    return true
end

function LuckyCatShop:onTouchMoved(x, y)
end

function LuckyCatShop:onTouchEnded(x, y)
   
end


function LuckyCatShop:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_smash_goldcoins_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function LuckyCatShop:onExit()
    unregisterScriptObserver(self, "on_smash_goldcoins_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)

     if self.entry then
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
  end
end

function LuckyCatShop:updateTime()
  --182078=剩余时间:{0}
  if self.ctl.activityEndTime >= 0 then
    self.ui.m_pLabelTime:setString(getLang("182078", CC_SECTOA(self.ctl.activityEndTime)))
    self.ctl.activityEndTime = self.ctl.activityEndTime - 1
  else
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
  end
end

function LuckyCatShop:onCloseButtonClick()
    self:closeSelf()
end

function LuckyCatShop:onGoMainView()
      self:closeSelf()
end 

function LuckyCatShop:getRewardItemId()
    -- 道具Id
    return "36012195"
end

function LuckyCatShop:getDataBack( )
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

function LuckyCatShop:onCleanup()
    
end

function LuckyCatShop:updateView()
    self:resetTicketNum()
     gNotifierCenter:trigger("LuckyCatShopCell_update",self.totalNum)
end



function LuckyCatShop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.luckycat.LuckyCatShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx,self.totalNum)
    return cell
end

function LuckyCatShop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 3) or 3
end

function LuckyCatShop:numberOfGridsInCell()
    return 3
end

function LuckyCatShop:gridSizeForTable()
    return 208, 260
end

function LuckyCatShop:resetTicketNum()
    local rewardItemId = self:getRewardItemId()
    local currComp1 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,rewardItemId)
    self.totalNum = currComp1:getNum()
    self.ui.m_rewardICoinNum:setString(self.totalNum)
end

return LuckyCatShop
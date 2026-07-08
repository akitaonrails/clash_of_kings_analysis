
--兑换商店

local BaseShop = Drequire('game.activity.SmashGoldCoins.SmashGoldCoinsShop')
local Anniversary12Shop = class('Anniversary12Shop', BaseShop)

--- 是否当前满足兑换条件（有足够货币且未买满）。不做红点、不做单格提醒。
function Anniversary12Shop.isShopItemExchangeable(shopData)
    if not shopData then
        return false
    end
    local canBuyNum = shopData:getAllCanBuyNum()
    local hasBuyNum = shopData:getHasBuyNum()
    if canBuyNum > 0 and hasBuyNum >= canBuyNum then
        return false
    end
    local price = tonumber(shopData:getItemSellPrice())
    local rewardItemId = shopData:getCurrencyId()
    if not rewardItemId then
        return false
    end
    local currComp1 = utils.getExtendClass("currencyComponent"):create(nil, "3", rewardItemId)
    local count = currComp1:getNum()
    return count >= price
end

function Anniversary12Shop:ctor(mallId,activityId)
    utils.getExtendClass( "Template_ui" ):create(self,"Anniversary12Shop.ccbi",0,nil,true,
    {"onCloseButtonClick","onGoMainView","onBtnRedAll","onClickTip"})
	self:initView(mallId,activityId)
    self:registerTouchFuncs()
end



function Anniversary12Shop:getShowExchangeableOnly()
    -- 未存过本地时默认勾选「仅可兑换」
    return cc.UserDefault:getInstance():getBoolForKey(self.ctl:getExchangeableFilterUserKey(), true)
end

function Anniversary12Shop:setShowExchangeableOnly(flag)
    cc.UserDefault:getInstance():setBoolForKey(self.ctl:getExchangeableFilterUserKey(), flag and true or false)
end

function Anniversary12Shop:refreshExchangeableFilterUI()
    if self.ui and self.ui.m_selectedIcon then
        self.ui.m_selectedIcon:setVisible(self:getShowExchangeableOnly())
    end
end

function Anniversary12Shop:applyExchangeableFilter()
    if not self.m_rawShopData then
        self.m_data = nil
        return
    end
    -- if self:getShowExchangeableOnly() then
    --     self.m_data = {}
    --     for _, item in ipairs(self.m_rawShopData) do
    --         --if Anniversary12Shop.isShopItemExchangeable(item) then
    --             table.insert(self.m_data, item)
    --         --end
    --     end
    -- else
        self.m_data = self.m_rawShopData
    --end
end

function Anniversary12Shop:toggleExchangeableFilter()
    self:setShowExchangeableOnly(not self:getShowExchangeableOnly())
    self:refreshExchangeableFilterUI()
    self:applyExchangeableFilter()
    if self.m_tableView then
        local offset = self.m_tableView:getContentOffset()
        self.m_tableView:reloadData()
        if self.m_hadInit then
            self.m_tableView:setContentOffset(offset)
        else
            self.m_hadInit = true
        end
    end
end

function Anniversary12Shop:initView(mallId,activityId)
    self.m_mallId = mallId
    self.m_activityId = activityId
    self.ctl = Drequire("game.anniversary12.Anniversary12Controller").getInstance()
    local res = BaseShop.initView(self, mallId)
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", activityId, "name")  
    self.ui.m_titleTxt:setString(getLang(name))--351402=兑换商店

    self.ui.m_redDotDes:setString(getLang('52512710'))
    self.ui.m_pLabelTTF7:setString(getLang("52661112"))
      --self.ctl = require("game.activity.luckycat.LuckyCatController").getInstance()
    
    -- if self.entry then
    --   unscheduleLuaScriptFunc(self.entry)
    --   self.entry = nil
    -- end
    -- self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    -- self:updateTime()
    self.rushtime = 0
    local nowTime = getTimeStamp()
    if self.ctl:getActEndTime() then 
        self.rushtime =  tonumber(self.ctl:getActEndTime()) - nowTime
    end 
    

    if self.rushtime  and self.rushtime > 0 then
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
        self:updateTime()
    end

    self.ui.m_timeNode:setContentSize(cc.size(self.ui.m_timeIcon:getContentSize().width*0.7 + self.ui.m_pLabelTTF7:getContentSize().width + self.ui.m_pLabelTime:getContentSize().width))
    self.ui.m_pLabelTTF7:setPositionX(0)
    self.ui.m_timeIcon:setPositionX(self.ui.m_pLabelTTF7:getContentSize().width + 10)
    self.ui.m_pLabelTime:setPositionX(self.ui.m_pLabelTTF7:getContentSize().width + 2  + self.ui.m_timeIcon:getContentSize().width*0.7 )
    self:refreshExchangeableFilterUI()

    return res
end



function Anniversary12Shop:onTouchBegan(x, y)
    self.m_touchExchangeableFilter = self.ui.m_touchNode and touchInside(self.ui.m_touchNode, x, y)
    return true
end

function Anniversary12Shop:onTouchMoved(x, y)
end

function Anniversary12Shop:onTouchEnded(x, y)
    if self.m_touchExchangeableFilter and self.ui.m_touchNode and touchInside(self.ui.m_touchNode, x, y) then
        self:toggleExchangeableFilter()
    end
    self.m_touchExchangeableFilter = nil
end


function Anniversary12Shop:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_abyss_war_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem("148")
end

function Anniversary12Shop:onExit()
    unregisterScriptObserver(self, "on_abyss_war_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)

     if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
     end
end

function Anniversary12Shop:updateTime()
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

function Anniversary12Shop:onBtnRedAll(pSender)
    if pSender and utils.delayClickBtn(pSender, 0.5) then
        return
    end
    self:toggleExchangeableFilter()
end

function Anniversary12Shop:refreshView(data)
    if data == nil then
        return
    end
    self.m_rawShopData = data
    self:applyExchangeableFilter()
    self:syncMainEntryRedDot()
    if not self.m_tableView then
        return
    end
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.m_tableView:setContentOffset(offset)
    end
end

--- 新兵种主界面 tab 红点：任意商品可兑换时提示（数据与商城页同步）
function Anniversary12Shop:syncMainEntryRedDot()
    local list = self.m_rawShopData
    if table.isNilOrEmpty(list) and self.shopCtl then
        list = self.shopCtl:getShopItemInfo()
    end
    if table.isNilOrEmpty(list) then
        return
    end
   
    if self.ctl.syncShopListForMainRed then
        self.ctl:syncShopListForMainRed(list)
    end
end
function Anniversary12Shop:onCloseButtonClick()
    self:closeSelf()
end

function Anniversary12Shop:onGoMainView()
    self:closeSelf()
     local params = {}
    params.firstViewKey = "57777"
    local path = "game.anniversary11.Anniversary11NewArmyMainView"
    PopupViewController:call("removeAllPopupView")
    local view = Drequire(path):create(params)
    PopupViewController:addPopupInView(view)
end 

function Anniversary12Shop:getRewardItemId()
    -- 道具Id
    return "36014052"
end

function Anniversary12Shop:resetTicketIcon()
    local rewardItemId = self:getRewardItemId()
    self.ui.m_rewardItemSpr:setVisible(false)
    
    
    local itemData = {itemId = rewardItemId, type = 0}
	--LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pNodeItem, 48, nil, nil, nil, true)
	--self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

   
end

function Anniversary12Shop:getDataBack( )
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

function Anniversary12Shop:onCleanup()
    
end

function Anniversary12Shop:updateView()
    self:resetTicketNum()
    if self:getShowExchangeableOnly() and self.m_rawShopData and self.m_tableView then
        self:applyExchangeableFilter()
        self.m_tableView:reloadData()
    end
     gNotifierCenter:trigger("Anniversary12ShopCell_update",self.totalNum)
    
    self:syncMainEntryRedDot()
end



function Anniversary12Shop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.anniversary12.Anniversary12ShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx,self.totalNum)
    return cell
end

function Anniversary12Shop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 3) or 3
end

function Anniversary12Shop:numberOfGridsInCell()
    return 3
end

function Anniversary12Shop:gridSizeForTable()
    return 208, 260
end

function Anniversary12Shop:resetTicketNum()
    local rewardItemId = self:getRewardItemId()
    local currComp1 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,rewardItemId)
    self.totalNum = currComp1:getNum()
    self.ui.m_rewardICoinNum:setString(self.totalNum)
end

function Anniversary12Shop:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57776", "desc")  )
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return Anniversary12Shop
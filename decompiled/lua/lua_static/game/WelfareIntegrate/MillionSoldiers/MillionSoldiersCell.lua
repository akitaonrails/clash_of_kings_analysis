--百万雄兵cell

local MillionSoldiersCell = class("MillionSoldiersCell", function()
    return CCTableViewCell:new() 
end)

function MillionSoldiersCell:create(size,ctr)
    local view = MillionSoldiersCell.new()
    view.ctr = ctr
    Drequire("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersCell_ui"):create(view, 0,size)
    return view
end

function MillionSoldiersCell:refreshCell(info, idx)
  
	self.info = info

    local param = info.param and unpack(info.param) or ""
    self.ui.m_lbDesc:setString(getLang(info.desc,param))
    --按钮文字
    local str = getLang("101313") -- 领取
    
    if info.isReward then
        -- body
        str = getLang("101312") -- 已领取
        if info.isBuy ~= nil then
            local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
            local goldItem = GoldExchangeList[info.exchangeId] 
            local price =  goldItem ~= nil and LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id) or ""     
            str = info.isBuy ==  true and getLang("681403") or price
        end
    end
    self.ui.m_btnDesc:setString(str)
    if info.type == 1 then  
        self.ui.m_buyButton:setVisible(info.isReward ~= nil)
        self.ui.m_btnDesc:setVisible(info.isReward ~= nil)
        self.ui.m_buyButton:setEnabled(info.isReward ==  false or info.isBuy ==  false)
    else
        -- body
        self.ui.m_buyButton:setEnabled(info.state == 0)
    end

    self.ui.m_ItemNode:removeAllChildren()
  
    local rwd = GlobalData:call("getCachedRewardData", info.rewardId)
    local temp = arrayToLuaTable(rwd)   
    local len = #temp
    if len == 0 then return end
    local rwdData = {}
    for index = 1, len - 1 do
        -- body
       table.insert(rwdData,temp[index])
    end
  
    self.ui.m_lbPro:setVisible(info.type == 2)
  
    self.ui.m_nodeSpecial:setVisible(info.type == 1)
    if info.type == 1 then
        self.ui.m_iconNode:removeAllChildren()
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(temp[len])
        item:setAnchorPoint(ccp(0.5, 0.5))
        item:setScale(1.2)
        self.ui.m_iconNode:addChild(item)
        self:createItem(rwdData, self.ui.m_ItemNode)
    else
        -- body
        self:createItem(temp, self.ui.m_ItemNode)
        self.ui.m_lbPro:setString(info.now.."/"..info.need)
        local color = info.now < info.need and cc.c3b(255, 0, 0) or cc.c3b(255, 255, 255)
    
        self.ui.m_lbPro:setColor(color)
    end
   
end

function MillionSoldiersCell:createItem(rwdData,parent)
    if next(rwdData) == nil then return end
    local LINE = 4
    for index, value in ipairs(rwdData) do
        -- body
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(value)
        item:setAnchorPoint(ccp(0, 0.5))
        item:setScale(1.2)
        parent:addChild(item)
        local size = item:getContentSize() 
        local x = (index - 1) % LINE * size.width 
        local y = 0 - math.floor((index - 1) / LINE) * size.height 
        item:setPosition(cc.p(x,y))
    end
    
end
function MillionSoldiersCell:onBuyButtonClick()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < self.ctr.rewardMinLevel then
        LuaController:flyHint("", "", getLang("E100177"))
    end
    self.ui.m_buyButton:setEnabled(false)
    if self.info.type == 1 and self.info.isReward == true and self.info.isBuy ==  false then
        LiBaoController.getInstance():callPayment(self.info.exchangeId) 
        return
    end
    self.ctr:reqGetReward( self.ctr.actId,self.info.type,self.info.id)
end

function MillionSoldiersCell:onEnter()
   
end
function MillionSoldiersCell:onExit()
    
end

return MillionSoldiersCell
--[[ 
    装备宝石：精炼单元格
    @author: Awen
    @date: 2021-03-18
 ]]
local EquipmentGemRefineMallCell = class("EquipmentGemRefineMallCell", cc.TableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRefineMallCell:create(data)
    local ret = EquipmentGemRefineMallCell.new()
    if CCCommonUtilsForLua:isFunOpenByKey("gem_decompose_new") then
        Drequire("game.equipment.gem.EquipmentGemRefineMallNewCell_ui"):create(ret)
    else
        Drequire("game.equipment.gem.EquipmentGemRefineMallCell_ui"):create(ret)
    end
    ret:initView(data)
    return ret
end

function EquipmentGemRefineMallCell:initView(data)
    self:setData(data)
end

-- buyStatus : 0可以购买1不可购买
-- buyCount : 今日已购买次数（如果是限时道具，刷新出来的时候，会把这个参数置0）
-- buyTimes : 购买上限（0为不限）
-- currId : 货币id
-- currType : 货币类型
-- itemId : 商品id
-- itemType : 商品type
-- expireTime : 手动刷新商品的过期时间，其他商品为0
-- price : 价格（需要的货币数量）
-- refresh : 商品刷新类型（1不刷新，4手动刷新）
-- refreshRate : 刷新权重（普通道具为0，限时道具是0~100间的整数）
-- targerId : 商品的购买id，购买时需要这个id
function EquipmentGemRefineMallCell:setData(data)
    self.data = data

    -- 名称
    local name = CCCommonUtilsForLua:call("getNameById", data.itemId)
    self.ui.m_labelName:setString(name)
    -- 道具图标
    local itemData = {
        type = RewardTypeConfig.R_GOODS,
        value = {id = data.itemId}
    }
    LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_nodeIcon, 70, nil, nil, nil, true)
    -- 购买次数
    local buyTimes = atoi(data.buyTimes)
    if buyTimes == 0 then
        self.ui.m_labelBuyTimes:setString("")
        self.ui.m_btn:setEnabled(true)
    else
        local buyCount = atoi(data.buyCount)
        self.ui.m_labelBuyTimes:setString(getLang("111911", buyCount, buyTimes))    --111911={0}/{1}
        self.ui.m_btn:setEnabled(buyCount < buyTimes)
    end
    -- 价格
    self.ui.m_nodePrice:removeAllChildren()
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",data.currId,"icon")
    self.iconName = string.format("%s.png", iconName)
    local iconSpr = CCLoadSprite:createSprite(self.iconName)
    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 40)
    self.ui.m_nodePrice:addChild(iconSpr)
    self.ui.m_labelPrice:setString(data.price)
    -- 是否手动刷新道具
    if atoi(data.refresh) == 4 then
        self.ui.m_sprSel:setVisible(true)
        self.ui.m_sprNew:setVisible(true)
        self.ui.m_sprOff:setVisible(false)
        self.ui.m_labelOff:setString("New")
    else
        self.ui.m_sprSel:setVisible(false)
        self.ui.m_sprNew:setVisible(false)
        self.ui.m_sprOff:setVisible(true)
        self.ui.m_labelOff:setString(string.format("%s%%", data.hot))
    end
    -- 
    if data.expireTime and data.expireTime ~= "0" then
        self.ui.m_nodeTime:setVisible(true)
        self:update()
        if self.schedule then
            self:getScheduler():unscheduleScriptEntry(self.schedule)
        end
        self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
    else
        self.ui.m_nodeTime:setVisible(false)
    end
end

function EquipmentGemRefineMallCell:update()
    local expireTime = atoi(self.data.expireTime) / 1000 - getTimeStamp()
    if expireTime >= 0 then
        self.ui.m_labelTime:setString(CC_SECTOA(expireTime))
    else
        self.ui.m_btn:setEnabled(false)
        if self.schedule then
            self:getScheduler():unscheduleScriptEntry(self.schedule)
        end
    end
end

function EquipmentGemRefineMallCell:refreshProcess()
    local buyTimes = atoi(self.data.buyTimes)
    if buyTimes == 0 then
        self.ui.m_labelBuyTimes:setString("")
        self.ui.m_btn:setEnabled(true)
    else
        local buyCount = atoi(self.data.buyCount)
        self.ui.m_labelBuyTimes:setString(getLang("111911", buyCount, buyTimes))    --111911={0}/{1}
        self.ui.m_btn:setEnabled(buyCount < buyTimes)
    end
end

function EquipmentGemRefineMallCell:onEnter()
    registerScriptObserver(self, self.refreshProcess, "EquipmentGemRefineMallCell:refreshProcess")
end

function EquipmentGemRefineMallCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineMallCell:refreshProcess")
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
    end
end

function EquipmentGemRefineMallCell:onClickBtn()
    local price = atoi(self.data.price)
    local tinfo = ToolController:call("getToolInfoForLua", 36007480)
    local money = tinfo and tinfo:call("getCNT") or 0
    local maxBuyMoney = math.max(1, math.floor(money / price))
    local realCanBuy = math.max(0, math.floor(money / price))
    local buyTimes = atoi(self.data.buyTimes)

    local params = {}
    params.itemId = self.data.itemId
    if buyTimes == 0 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxBuyMoney, buyTimes - atoi(self.data.buyCount))
    end
    params.messagePosted = "EquipmentGemRefineView:buyGoodsInMall"
    params.singlePoint = self.data.price
    params.priceType = atoi(self.data.currType)
    params.moneyIcon = self.iconName
    params.id = self.data.targetId
    params.hasNum = money

    --local view = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua"):create(params)
    local view = Drequire("game.CommonPopup.StoreBuyGemConfirmDialogForLua"):create(params)
    PopupViewController:addPopupView(view)
end

return EquipmentGemRefineMallCell
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 礼包页

local AdCellSize = cc.size(640, 570)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local LibaoGroupShowView = require("game.LiBao.LibaoGroupShowView")

local superClass = Drequire(ModifyLibaoMgrInst:getLibaoViewPath())
local itemCell = superClass.itemCellClass
local ChristmasGiftLibaoCell = class("ChristmasGiftLibaoCell", superClass, utils.getExtendClass("adaptXSBottomClass"))

function ChristmasGiftLibaoCell:create( param,uiIns,libaoList )
    local canBuyTime = atoi(param.itemData.christmas_start) / 1000
    local curTime = getTimeStamp()
    param.m_canBuy = curTime > canBuyTime
    local view = self:pre_create(param,uiIns,libaoList)
    if not param.m_canBuy then 
        self.needRefresh = true 
        self:resetChristmasUI(false)
    end
    return view
end

function ChristmasGiftLibaoCell:refresh(param)
    param = param or self.m_param
    if table.isNilOrEmpty(param) then
        return
    end
    self.m_lblAlreadyBuy:setVisible(false)
    local canBuyTime = atoi(param.itemData.christmas_start) / 1000
    local curTime = getTimeStamp()
    param.m_canBuy = curTime > canBuyTime
    superClass.refresh(self,param)
    if not param.m_canBuy then 
        self.needRefresh = true 
        self:resetChristmasUI(false)
    end
end

function ChristmasGiftLibaoCell:update()
    if table.isNilOrEmpty(self.m_param) then
        return
    end
    superClass.update(self)
    local canBuyTime = atoi(self.m_param.itemData.christmas_start) / 1000
    local curTime = getTimeStamp()
    if curTime > canBuyTime then
        if self.needRefresh then
            self.needRefresh = false
            self:resetChristmasUI(true)
            self:refresh(self.m_param)
        end
    else
        self:resetChristmasUI(false)
    end
end

function ChristmasGiftLibaoCell:resetChristmasUI(canBuy)
    self.m_costBtn:setEnabled(canBuy)
    self.m_lblAlreadyBuy:setVisible(not canBuy)
    CCCommonUtilsForLua:call("setSpriteGray", self.m_btnSprite, not canBuy)
    self.m_oldDownPriceLabel:setVisible(canBuy)
    self.m_newDownPriceLabel:setVisible(canBuy)
    self.m_oldPriceSign:setVisible(canBuy)
    self.m_arrowPic:setVisible(canBuy)
    if not canBuy then
        local canBuyTime = atoi(self.m_param.itemData.christmas_start) / 1000
        local curTime = getTimeStamp()
        local lastTime = canBuyTime - curTime
        local timeTxt = table.concat({format_time(lastTime), ' ',getLang('9461530')})
        self.m_lblAlreadyBuy:setString(timeTxt)
    end
end

return ChristmasGiftLibaoCell